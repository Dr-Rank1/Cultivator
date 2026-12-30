# Release signing

Google Play App Signing holds the key that signs what players install. We hold only the **upload key**, which signs the bundle we send to Play. If the upload key is lost, Google can reset it, but that takes days and blocks updates meanwhile. Back it up today.

## The upload key
| Item | Value |
| --- | --- |
| Keystore | `C:\Users\Ian\tools\godot\keystores\ninefold-upload.keystore` (PKCS12) |
| Password file | `C:\Users\Ian\tools\godot\keystores\ninefold-upload.secret` |
| Alias | `ninefold-upload` |
| Key | RSA 4096, valid until 17 May 2054 |
| SHA-256 | `B6:13:90:5C:39:F4:2B:BA:EC:B8:35:DC:8C:4C:AD:D3:8E:D4:3E:9E:10:99:1B:D0:25:3D:CC:D6:59:2C:59:7C` |

The fingerprint is public and safe to share. The keystore and the password are not. Both files are readable only by the Windows user `Ian`. The keystore and the key use the same password, as Godot requires.

`scripts/new_upload_key` created this key once. It refuses to run again while either file exists.

## Back up the key
1. Open your password manager (Bitwarden, 1Password, KeePassXC, or similar) and create an entry named "Ninefold upload key".
2. Set the username to `ninefold-upload`. Open `ninefold-upload.secret` in Notepad, copy the single line into the password field, and close Notepad without saving.
3. Attach `ninefold-upload.keystore` to the same entry. If your manager has no attachments, put the keystore in a private cloud folder instead. It is useless without the password.
4. Paste the SHA-256 fingerprint above into the entry's notes.
5. Copy both files to a USB drive kept somewhere other than this PC. For better separation, write the password on paper and store it apart from the drive.
6. Clear the clipboard: press Win+V and choose Clear all, or copy some other text.
7. Test the backup. Copy the keystore from the backup to a temporary folder and run:
   ```powershell
   & "C:\Program Files\Eclipse Adoptium\jdk-17.0.20.101-hotspot\bin\keytool.exe" -list -v -keystore C:\path\to\copy.keystore
   ```
   Paste the password when asked. The SHA-256 line must match the table. Delete the temporary copy.
8. Repeat step 7 once a year.

Never put either file in the repo, in chat, in email, or in a screenshot.

## Restore on a new PC
1. Put both files back in `C:\Users\Ian\tools\godot\keystores\`, or set the environment variables below.
2. If you retype the password file, save it as plain text with only the password on one line.
3. Restrict both files to your account:
   ```powershell
   icacls C:\Users\Ian\tools\godot\keystores\ninefold-upload.* /inheritance:r /grant:r "${env:USERNAME}:(F)"
   ```
4. Run `scripts/build_release` and compare the fingerprint in `docs/RELEASE_EVIDENCE.md`.

## How builds find the key
Godot reads three environment variables:

| Variable | Value |
| --- | --- |
| `GODOT_ANDROID_KEYSTORE_RELEASE_PATH` | Path to the keystore |
| `GODOT_ANDROID_KEYSTORE_RELEASE_USER` | `ninefold-upload` |
| `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` | The password |

`scripts/build_release` uses them if they are already set. Otherwise it fills them for that one process from the files above. Nothing is written to `export_presets.cfg`, and the build log masks the password.

## First upload to Google Play
1. In Play Console, create the app and open Test and release > Testing > Internal testing.
2. Create a release. When asked about app signing, keep the default, a Google-generated app signing key.
3. Upload `build/ninefold-release.aab`. The key that signed it becomes the registered upload key.
4. Under Test and release > App integrity > Play app signing, confirm the upload certificate SHA-256 matches the table.

A build installed from Play carries Google's signature, so it cannot update a build installed locally through bundletool. Uninstall the local one first.

## CI secrets
The tag build in `.github/workflows/ci.yml` reads secrets from a GitHub environment named `release`.
1. On GitHub open Settings > Environments > New environment and name it `release`.
2. Turn on Required reviewers and add yourself. Under Deployment branches and tags, allow only tags matching `v*`.
3. Add three environment secrets:
   - `ANDROID_KEYSTORE_BASE64`: the keystore as base64. Copy it without printing it:
     `[Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\Users\Ian\tools\godot\keystores\ninefold-upload.keystore")) | Set-Clipboard`
   - `ANDROID_KEYSTORE_USER`: `ninefold-upload`
   - `ANDROID_KEYSTORE_PASSWORD`: the password.
4. Clear the clipboard.

The repository is public, so CI builds and verifies the signed bundle but does not upload it as an artifact. Upload to Play from a local build.

## If the key is lost or leaked
1. Move the old files aside and run `scripts/new_upload_key`.
2. Export the new certificate:
   `keytool -export -rfc -keystore ninefold-upload.keystore -alias ninefold-upload -file upload_certificate.pem`
3. In Play Console > App integrity > Play app signing, choose Request upload key reset and attach the `.pem` file.
4. Wait for Google's confirmation, then update this page, the CI secrets, and your backups.
