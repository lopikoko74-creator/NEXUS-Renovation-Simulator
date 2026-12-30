# Android signing and updates

The Android release workflow reads these GitHub Actions repository secrets:

| Secret | Purpose |
|---|---|
| `NEXUS_ANDROID_KEYSTORE_BASE64` | Base64-encoded persistent JKS/PKCS12 keystore |
| `NEXUS_ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `NEXUS_ANDROID_KEY_ALIAS` | Signing key alias |
| `NEXUS_ANDROID_KEY_PASSWORD` | Key password |

## Create the key once
Create the release keystore on a trusted local machine with JDK `keytool`. Use the same password for the keystore and its key entry so Godot can unlock it with its Android export setting. Keep the resulting file and password in a secure password manager and offline backup. Do not upload the raw keystore to GitHub or send it in chat.

Example (run locally; choose and safely store your own passwords):
```bash
keytool -genkeypair -v -keystore nexus-renovation-release.jks -alias nexus-renovation -keyalg RSA -keysize 4096 -validity 10000
base64 -w 0 nexus-renovation-release.jks > nexus-keystore.base64
```

Add the four values above in GitHub:
Settings → Secrets and variables → Actions → New repository secret.

For Windows PowerShell, encode the file with:
```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes(".\nexus-renovation-release.jks")) | Set-Clipboard
```

## Important
- Keep the original keystore forever. Back it up in at least two secure locations.
- Never commit the keystore, Base64 file, passwords or private key.
- Do not rotate the key for normal updates. Android will reject an update signed by a different key.
- The workflow uses Godot release export only when all four secrets are present. Without them it creates a debug-signed test artifact and does not publish a tagged release. The keystore password and key-entry password should be identical for this preset.
- The public certificate fingerprint can be published later after the first real signing key is generated; it cannot be honestly precomputed.
