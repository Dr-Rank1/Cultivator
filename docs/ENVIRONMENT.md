# Environment

Pinned toolchain for Ninefold Ascension on this Windows 10/11 x64 machine.

## Machine

- OS: Windows 10.0.26200
- CPU: Intel Core i5-7500 (4 cores)
- RAM: 16 GB
- Repo: `C:\Users\Ian\Documents\Apps\Cultivator`
- Test phone: Oppo CPH2375, Android 13, arm64-v8a, 720x1612, USB debugging on

## Installed versions

| Tool | Version | Path |
| --- | --- | --- |
| Git | 2.55.0.windows.3 | `C:\Program Files\Git\cmd\git.exe` |
| Node.js | 24.21.0 | `C:\Program Files\nodejs\node.exe` |
| Python | 3.13.14 | `python` on PATH |
| JDK | Temurin 17.0.20.1+1 | `C:\Program Files\Eclipse Adoptium\jdk-17.0.20.101-hotspot` |
| Godot | 4.7.2.stable.official.ed1daf0bf | `C:\Users\Ian\tools\godot\4.7.2\Godot_v4.7.2-stable_win64_console.exe` |
| Export templates | 4.7.2.stable | `%APPDATA%\Godot\export_templates\4.7.2.stable` |
| Android SDK | existing user SDK | `%LOCALAPPDATA%\Android\Sdk` |
| Platform-Tools | 37.0.3 | `%LOCALAPPDATA%\Android\Sdk\platform-tools` |
| Build-Tools | 35.0.1 (also 35.0.0, 36.0.0, 37.0.0) | `%LOCALAPPDATA%\Android\Sdk\build-tools` |
| Platform | android-35 (also 36, 37.0) | `%LOCALAPPDATA%\Android\Sdk\platforms` |
| Command-line tools | 24.0.0 | `%LOCALAPPDATA%\Android\Sdk\cmdline-tools\latest` |
| CMake | 3.10.2.4988404 (also 3.22.1) | `%LOCALAPPDATA%\Android\Sdk\cmake` |
| NDK | 28.2.13676358 | `%LOCALAPPDATA%\Android\Sdk\ndk` |
| Debug keystore | created with keytool | `C:\Users\Ian\tools\godot\keystores\ninefold-debug.keystore` |

Godot 4.7 Android export docs asked for NDK r28b (`28.1.13356709`). This machine already had `28.2.13676358`. A second NDK was skipped because free disk was under 10 GB. Default APK export does not compile native code.

Godot editor settings (`%APPDATA%\Godot\editor_settings-4.7.tres`):

- Java SDK: `C:\Program Files\Eclipse Adoptium\jdk-17.0.20.101-hotspot\`
- Android SDK: `C:\Users\Ian\AppData\Local\Android\Sdk`
- Debug keystore: `C:\Users\Ian\tools\godot\keystores\ninefold-debug.keystore`

Android SDK licenses were accepted while installing packages. The current `sdkmanager` is a wrapper around Android CLI; `--licenses` reports that the old license step is no longer needed.

## Rebuild from scratch

1. Install Git, Node.js 20+, Python 3, and Temurin JDK 17.
2. Download Godot 4.7.2 standard Windows x64 from the official GitHub release and verify SHA512 `83decd58fdf67b9d657958a1ae6bf1929c20785315a81effe245874cdc57acb709bf868e00778a96984338c1b29dafdb453c6847747694621c6ecf5da2259993`. Extract to `C:\Users\Ian\tools\godot\4.7.2\`.
3. Download `Godot_v4.7.2-stable_export_templates.tpz` and verify SHA512 `ca4d71c4d7b81dfc15d1a98baa07534aa95b03fdda78a0075b06672e1648d2e5f40980c9adc28d23e1b92e732ee7bf3461997aa804af74ec2fcd7a93ccb84079`. Install Android templates into `%APPDATA%\Godot\export_templates\4.7.2.stable\`.
4. Install Android command-line tools, then:
   `android --sdk=%LOCALAPPDATA%\Android\Sdk sdk install platform-tools build-tools/35.0.1 platforms/android-35 cmake/3.10.2.4988404`
5. Create the debug keystore outside the repo:
   `keytool -genkeypair -keystore C:\Users\Ian\tools\godot\keystores\ninefold-debug.keystore -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -storepass android -keypass android -dname "CN=Android Debug,O=Android,C=US"`
6. Point Godot editor settings at the JDK, SDK, and debug keystore above.
7. From the repo: `powershell -File scripts\doctor.ps1`, then `powershell -File scripts\build_debug.ps1`, then `powershell -File scripts\install_run.ps1`.

## Release builds

| Tool | Version | Path |
| --- | --- | --- |
| Build-Tools | 36.1.0 | `D:\ninefold-build\sdk\build-tools\36.1.0`, linked into the SDK |
| Platform | android-36 | `%LOCALAPPDATA%\Android\Sdk\platforms\android-36` |
| Gradle / AGP | 8.11.1 / 8.6.1 | from the Godot template, cache in `D:\ninefold-build\gradle` |
| bundletool | 1.18.3 | `D:\ninefold-build\`, downloaded and hash-checked by `scripts/build_release` |
| Upload keystore | RSA 4096 | see `docs/SIGNING.md` |

`NINEFOLD_BUILD_CACHE` moves the cache folder. `scripts/build_release` installs the Android build template into `android/` on first use.

Do not commit keystores, SDK binaries, or Godot binaries.
