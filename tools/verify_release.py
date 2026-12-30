"""Checks a signed release AAB and writes the evidence as Markdown.

Usage: python tools/verify_release.py <aab> --java-home <dir> --build-tools <dir>
       --bundletool <jar> --out <report.md>
Exits 1 if any check fails.
"""
import argparse
import datetime
import glob
import json
import hashlib
import os
import re
import struct
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ANDROID = "{http://schemas.android.com/apk/res/android}"
PAGE = 0x4000
TARGET_SDK = 36
SIZE_BUDGET = 120 * 1000 * 1000
ALLOWED_PERMISSIONS = {"android.permission.VIBRATE"}
BANNED_PREFIXES = ("debug/", "tools/", "tests/", "docs/", "scripts/", ".mcp/", "addons/gut/")
BANNED_NAMES = ("debug_jump", "combat_debug", ".gutconfig.json")
REQUIRED_FILES = ("CREDITS.md", "ui/debug_hooks.gdc", "data/realms.json")
MARKER = "<!-- device run -->"


def run(*cmd):
    done = subprocess.run(cmd, capture_output=True, text=True, errors="replace")
    return done.returncode, (done.stdout + done.stderr).strip()


def tool(folder, name):
    for ext in ("", ".exe", ".bat"):
        path = os.path.join(folder, name + ext)
        if os.path.isfile(path):
            return path
    sys.exit(f"missing tool {name} in {folder}")


def expected():
    project = open(os.path.join(ROOT, "project.godot"), encoding="utf-8").read()
    presets = open(os.path.join(ROOT, "export_presets.cfg"), encoding="utf-8").read()
    release = presets[presets.index('name="Android Release"'):]
    return {
        "version": re.search(r'config/version="([^"]+)"', project).group(1),
        "code": re.search(r"version/code=(\d+)", release).group(1),
        "package": re.search(r'package/unique_name="([^"]+)"', release).group(1),
    }


def segments(data):
    """Yields (type, flags, vaddr, memsz, align) for a 64-bit little-endian ELF."""
    if data[:4] != b"\x7fELF" or data[4] != 2:
        raise ValueError("not a 64-bit ELF")
    offset = struct.unpack_from("<Q", data, 0x20)[0]
    size, count = struct.unpack_from("<HH", data, 0x36)
    for i in range(count):
        kind, flags, _, vaddr, _, _, memsz, align = struct.unpack_from(
            "<IIQQQQQQ", data, offset + i * size
        )
        yield kind, flags, vaddr, memsz, align


def relro_ok(segs):
    relro = [s for s in segs if s[0] == 0x6474E552]
    if not relro:
        return True, "no GNU_RELRO"
    end = relro[0][2] + relro[0][3]
    if end % PAGE == 0:
        return True, f"end 0x{end:x} is 16 KB aligned"
    for kind, _, vaddr, memsz, _ in segs:
        if kind == 1 and vaddr <= relro[0][2] < vaddr + memsz:
            if vaddr + memsz <= end:
                return True, f"end 0x{end:x} closes its LOAD segment"
    return False, f"writable data follows end 0x{end:x}"


def asset_path(name):
    match = re.match(r"[^/]+/assets/(.+)", name)
    return match.group(1) if match else None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("aab")
    ap.add_argument("--java-home", required=True)
    ap.add_argument("--build-tools", required=True)
    ap.add_argument("--bundletool", required=True)
    ap.add_argument("--out", required=True)
    args = ap.parse_args()
    jbin = os.path.join(args.java_home, "bin")
    java = tool(jbin, "java")

    def bundletool(*cmd):
        code, out = run(java, "-jar", args.bundletool, *cmd)
        if code != 0:
            sys.exit(f"bundletool {cmd[0]} failed:\n{out}")
        return out

    checks = []

    def check(name, ok, detail):
        checks.append((name, bool(ok), detail))
        print(f"[{'PASS' if ok else 'FAIL'}] {name}: {detail}")

    want = expected()
    bundle = f"--bundle={args.aab}"

    manifest_text = bundletool("dump", "manifest", bundle)
    manifest = ET.fromstring(manifest_text)
    sdk = manifest.find("uses-sdk")
    app = manifest.find("application")
    package = manifest.get("package")
    version = manifest.get(ANDROID + "versionName")
    code = manifest.get(ANDROID + "versionCode")
    target = sdk.get(ANDROID + "targetSdkVersion")
    minimum = sdk.get(ANDROID + "minSdkVersion")
    perms = sorted(
        e.get(ANDROID + "name") for e in manifest if e.tag.startswith("uses-permission")
    )
    check("Package id", package == want["package"], package)
    check("versionName", version == want["version"], version)
    check("versionCode", code == want["code"], code)
    check("targetSdkVersion", int(target) >= TARGET_SDK, target)
    check("Permissions", set(perms) <= ALLOWED_PERMISSIONS, ", ".join(perms) or "none")
    check("Not debuggable", app.get(ANDROID + "debuggable") != "true",
          f"debuggable={app.get(ANDROID + 'debuggable', 'false')}")
    check("Backup off", app.get(ANDROID + "allowBackup") == "false",
          f"allowBackup={app.get(ANDROID + 'allowBackup')}")

    config = bundletool("dump", "config", bundle)
    align = re.search(r"PAGE_ALIGNMENT_\w+", config)
    check("Bundle page alignment", align and align.group(0) in ("PAGE_ALIGNMENT_16K", "PAGE_ALIGNMENT_64K"),
          align.group(0) if align else "not declared")

    libs = []
    headers = []
    sdk_root = os.path.dirname(os.path.dirname(os.path.abspath(args.build_tools)))
    readelf = sorted(glob.glob(os.path.join(sdk_root, "ndk", "*", "toolchains", "llvm",
                                            "prebuilt", "*", "bin", "llvm-readelf*")))
    with zipfile.ZipFile(args.aab) as z:
        names = z.namelist()
        abis = sorted({n.split("/")[2] for n in names if re.match(r"[^/]+/lib/[^/]+/", n)})
        check("ABIs", abis == ["arm64-v8a"], ", ".join(abis))
        for n in names:
            if n.endswith(".so"):
                data = z.read(n)
                if readelf:
                    with tempfile.TemporaryDirectory() as tmp:
                        _, dump = run(readelf[-1], "-Wl", z.extract(n, tmp))
                    headers.append(n)
                    headers += ["  " + line.strip() for line in dump.splitlines()
                                if re.search(r"LOAD|RELRO|Type", line)]
                segs = list(segments(data))
                loads = [s[4] for s in segs if s[0] == 1]
                ok, why = relro_ok(segs)
                libs.append((n, loads, why))
                check(f"ELF LOAD alignment {os.path.basename(n)}", min(loads) >= PAGE,
                      ", ".join(f"2**{a.bit_length() - 1}" for a in loads))
                check(f"GNU_RELRO {os.path.basename(n)}", ok, why)
        assets = [p for p in map(asset_path, names) if p]
        leaked = [p for p in assets if p.startswith(BANNED_PREFIXES)
                  or any(b in p for b in BANNED_NAMES)]
        check("Debug and test files stripped", not leaked,
              ", ".join(leaked[:5]) or f"none in {len(assets)} asset files")
        missing = [r for r in REQUIRED_FILES if r not in assets]
        check("Required files present", not missing, ", ".join(missing) or ", ".join(REQUIRED_FILES))

    rc, verify = run(tool(jbin, "jarsigner"), "-J-Duser.language=en", "-verify", args.aab)
    signed = rc == 0 and "jar verified" in verify and "unsigned entries" not in verify
    check("Signature", signed, "jar verified." if signed else "missing, invalid, or partial signature")
    _, cert = run(tool(jbin, "keytool"), "-J-Duser.language=en", "-printcert", "-jarfile", args.aab)
    owner = re.search(r"Owner: (.+)", cert)
    sha = re.search(r"SHA256: (\S+)", cert)
    owner = owner.group(1) if owner else "unknown"
    check("Upload key, not debug key", "Android Debug" not in owner and sha, owner)

    with tempfile.TemporaryDirectory() as tmp:
        apks = os.path.join(tmp, "out.apks")
        bundletool("build-apks", bundle, f"--output={apks}")
        sizes = bundletool("get-size", "total", f"--apks={apks}")
        largest = max(int(line.split(",")[1]) for line in sizes.splitlines()[1:])
        check("Download size under 120 MB", largest < SIZE_BUDGET, f"{largest:,} bytes")
        zip_lines = []
        zip_ok = True
        count = 0
        with zipfile.ZipFile(apks) as z:
            for n in z.namelist():
                if not n.endswith(".apk"):
                    continue
                path = z.extract(n, tmp)
                rc, out = run(tool(args.build_tools, "zipalign"), "-c", "-P", "16", "-v", "4", path)
                zip_ok &= rc == 0
                count += 1
                so_lines = [f"  {line.strip()}" for line in out.splitlines() if ".so" in line]
                if so_lines or rc != 0:
                    zip_lines += [f"{n}: {out.splitlines()[-1]}", *so_lines]
        check("zipalign -c -P 16 on generated APKs", zip_ok and count, f"{count} APKs checked")
        zip_lines.append(f"All {count} generated APKs were checked.")

    digest = hashlib.sha256(open(args.aab, "rb").read()).hexdigest()
    _, commit = run("git", "-c", "safe.directory=*", "-C", ROOT, "rev-parse", "--short", "HEAD")
    _, dirty = run("git", "-c", "safe.directory=*", "-C", ROOT, "-c", "core.safecrlf=false",
                   "diff", "--name-only", "HEAD", "--", ".", ":!docs/RELEASE_EVIDENCE.md")
    passed = all(ok for _, ok, _ in checks)
    keep = ""
    if os.path.exists(args.out):
        old = open(args.out, encoding="utf-8").read()
        if MARKER in old:
            keep = old[old.index(MARKER):]

    excerpt = [line.strip() for line in manifest_text.splitlines()
               if re.search(r"<manifest|<uses-sdk|<uses-permission", line)]
    out = [
        "# Release evidence", "",
        f"Generated by `tools/verify_release.py` on {datetime.date.today().isoformat()}. "
        f"Result: **{'PASS' if passed else 'FAIL'}**.", "",
        f"- Bundle: `{os.path.basename(args.aab)}`, {os.path.getsize(args.aab):,} bytes",
        f"- SHA-256: `{digest}`",
        f"- Commit: `{commit}`{' (with uncommitted changes)' if dirty else ''}",
        f"- Version: {version} (versionCode {code})",
        f"- targetSdkVersion {target}, minSdkVersion {minimum}", "",
        "## Checks", "", "| Check | Result | Value |", "| --- | --- | --- |",
    ]
    out += [f"| {n} | {'PASS' if ok else 'FAIL'} | {d} |" for n, ok, d in checks]
    out += ["", "## Manifest", "", "`bundletool dump manifest`", "", "```xml", *excerpt, "```", "",
            "## 16 KB page size", "",
            "Checks from https://developer.android.com/guide/practices/page-sizes", "",
            "| Library | LOAD alignment | GNU_RELRO |", "| --- | --- | --- |"]
    out += [f"| `{n}` | {', '.join(hex(a) for a in loads)} | {why} |" for n, loads, why in libs]
    if headers:
        out += ["", "`llvm-readelf -Wl` (LOAD and GNU_RELRO rows)", "", "```", *headers, "```"]
    parsed = json.loads(config)
    parsed.pop("compression", None)
    out += ["", "`bundletool dump config` (compression list omitted)", "",
            "```json", json.dumps(parsed, indent=2), "```", "",
            "`zipalign -c -P 16 -v 4` on the APKs from `bundletool build-apks`", "",
            "```", *zip_lines, "```", "",
            "## Size", "", "`bundletool get-size total`", "", "```", sizes, "```", "",
            "## Signature", "", "`keytool -printcert -jarfile`", "",
            f"- Owner: {owner}", f"- SHA-256: `{sha.group(1) if sha else 'none'}`", ""]
    text = "\n".join(out) + "\n" + (keep or MARKER + "\n")
    with open(args.out, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    print(f"Wrote {args.out}")
    sys.exit(0 if passed else 1)


if __name__ == "__main__":
    main()
