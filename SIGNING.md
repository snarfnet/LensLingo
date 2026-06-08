# LensLingo - Signing Setup Guide

## Prerequisites
- Apple Developer Account ($99/year)
- Xcode 16+ on macOS
- GitHub repository with Actions enabled

## Step 1: Get Your Team ID
1. Go to [Apple Developer Portal](https://developer.apple.com/account)
2. Copy your **Team ID** (10-character alphanumeric)

## Step 2: Create App ID & Provisioning Profile
1. Go to [Certificates, Identifiers & Profiles](https://developer.apple.com/account/resources/authkeys/list)
2. Create a new **App ID** with bundle ID: `com.lenslingo.app`
3. Enable **Camera** and **Microphone** capabilities
4. Create a **Development Provisioning Profile** for this App ID
5. Download the `.mobileprovision` file

## Step 3: Create Signing Certificate
1. In Xcode: **Preferences → Accounts → Manage Certificates**
2. Create a new **Apple Development** certificate
3. Export it as a `.p12` file (set a password)

## Step 4: Create App Store Connect API Key
1. Go to [App Store Connect](https://appstoreconnect.apple.com/access/api)
2. Create a new **API Key** with **Developer** role
3. Download the `.p8` private key file
4. Note down:
   - **Key ID** (10-character alphanumeric)
   - **Issuer ID** (UUID format)

## Step 5: Add Secrets to GitHub

Go to your GitHub repo → **Settings → Secrets and variables → Actions**

| Secret Name | Value |
|-------------|-------|
| `TEAM_ID` | Your 10-character Team ID |
| `APP_STORE_CONNECT_KEY_ID` | API Key ID |
| `APP_STORE_CONNECT_ISSUER_ID` | API Issuer ID |
| `APP_STORE_CONNECT_PRIVATE_KEY` | Base64 of the .p8 file |
| `PROVISIONING_PROFILE_BASE64` | Base64 of the .mobileprovision file |
| `CERTIFICATE_P12_BASE64` | Base64 of the .p12 file |
| `CERTIFICATE_PASSWORD` | Password you set when exporting .p12 |

### To encode files as base64 (run on Mac):

```bash
# Provisioning profile
base64 -i LensLingo.mobileprovision -o profile.txt

# Certificate
base64 -i certificate.p12 -o cert.txt

# API Key
base64 -i AuthKey_ABC123XYZ.p8 -o key.txt
```

## Step 6: Update project.yml

Edit `project.yml` and update:
```yaml
settings:
  base:
    DEVELOPMENT_TEAM: "YOUR_TEAM_ID"
```

## Step 7: Test Build
Push to GitHub and check the Actions tab. You should see:
1. ✅ Build for Simulator
2. ✅ Build for Generic Device
3. ✅ Export IPA
4. ✅ Upload Artifact

## Troubleshooting

### "No signing certificate found"
- Make sure `CERTIFICATE_P12_BASE64` is correctly encoded
- Check that `CERTIFICATE_PASSWORD` matches the export password

### "Provisioning profile doesn't include the signing certificate"
- Regenerate the provisioning profile after creating the certificate
- Re-download and re-encode the profile

### "xcodebuild: error: Unable to find destination"
- Make sure the Xcode version in the workflow matches your installed version

## Notes
- Automatic signing requires an **Active** Apple Developer membership
- CI builds use **Development** provisioning (for testing)
- For App Store distribution, change `ExportOptions.plist` method to `app-store`
