# LinkCable iOS

Native SwiftUI starter for an iPhone-focused iOS reimplementation of LinkCable.

## Current status
Version 0.2.0 includes a local game library and a document-picker importer for user-provided `.nds`, `.gba`, `.gbc`, and `.gb` files. Files are copied into the app's local Documents/ROMs folder and library metadata is stored locally. ZIP extraction, emulator playback, save states, and multiplayer are not implemented yet.

## Cloud build
Open **Actions → Build unsigned iOS app → Run workflow**. The workflow creates an unsigned IPA artifact. It must be signed for your device before installation (for example with your own SideStore signing setup).

## Important constraints
- An Android APK cannot be converted directly into an iOS app. Android native `.so` libraries are not iOS binaries.
- Emulator cores need compatible iOS builds or native ports, with licenses and attributions checked.
- Never commit ROMs, BIOS files, the source APK, signing certificates, provisioning profiles, or credentials.
