---
name: altstore-ipa-packager
description: Package an existing iOS device .app build into an AltStore-compatible .ipa, verify the Payload archive structure, and explain or troubleshoot the AltServer/AltStore refresh workflow. Use when the user wants to locate Debug-iphoneos products, create a Payload folder, zip an IPA, avoid simulator builds, or document sideload/refresh steps for their own iOS app.
---

# AltStore IPA Packager

Use this skill when the user wants to package their own iOS app for AltStore, or wants an agent to automate the `.app` to `.ipa` workflow.

## Workflow

1. Identify the project root and iOS project:
   - Prefer an existing `.xcodeproj` or `.xcworkspace`.
   - Use the existing scheme if obvious; otherwise run `xcodebuild -list`.
   - Do not invent project names.

2. Locate the device build product:
   - Prefer `DerivedData/Build/Products/Debug-iphoneos/*.app`.
   - Also check `.build/DerivedData/Build/Products/Debug-iphoneos/*.app` when the project keeps DerivedData inside the repo.
   - Never package `Debug-iphonesimulator/*.app` for AltStore.

3. If no device `.app` exists, tell the user to build for a real iPhone first, or build with Xcode using a device destination. Explain that a simulator build is not sufficient.

4. Package the IPA:
   - Use `scripts/package-ipa.sh` when available.
   - Create a temporary work directory.
   - Create `Payload/`.
   - Copy `YourApp.app` into `Payload/`.
   - Zip so the archive root contains `Payload/` directly.
   - Use `.ipa` as the final extension.

5. Verify before reporting success:
   - Confirm the `.ipa` file exists and is non-empty.
   - List the archive contents and confirm it includes `Payload/YourApp.app/`.
   - Confirm `Payload/YourApp.app/Info.plist` exists in the archive.

6. Explain the AltStore handoff:
   - AltServer must be running on the Mac.
   - The iPhone must be on the same Wi-Fi as the Mac or connected by USB.
   - Open or share the `.ipa` into AltStore.
   - Refresh before the 7-day expiration.

## Preferred Command Pattern

Use the bundled script:

```bash
scripts/package-ipa.sh \
  .build/DerivedData/Build/Products/Debug-iphoneos/YourApp.app \
  .build/YourApp.ipa
```

If the script is not available, use `zip` from a temp directory:

```bash
mkdir -p .build/ipa-work/Payload
cp -R path/to/YourApp.app .build/ipa-work/Payload/
cd .build/ipa-work
COPYFILE_DISABLE=1 zip -qry ../YourApp.ipa Payload
```

## Common Failure Checks

- Wrong platform: product path contains `iphonesimulator`.
- Wrong archive shape: archive root does not contain `Payload/`.
- Extra nesting: archive contains `Payload/Payload/YourApp.app`.
- No device build: user has not built or run the app on a real iPhone yet.
- Signing setup missing: Xcode Team or Bundle Identifier is invalid.
- AltStore environment missing: AltServer is closed, Wi-Fi/USB connection is unavailable, or App ID limits are exhausted.
