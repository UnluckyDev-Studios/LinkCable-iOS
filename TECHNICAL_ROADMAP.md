# Technical roadmap

## Implemented in this starter
- SwiftUI tab shell for library, Link, and settings.
- Multi-file document picker for `.nds`, `.gba`, `.gbc`, and `.gb` files.
- Local ROM file copy, collision-safe filenames, JSON library metadata, and swipe-to-delete.

## Next engineering stages
1. Inspect the Android APK and identify exact DS/GBA core projects, versions, licenses, and JNI-to-core call paths.
2. Rebuild or port each core for iOS; Android `.so` binaries cannot be linked into an iOS app.
3. Implement a Swift emulator adapter for frame/audio output, input, ROM loading, saves, save states, and core options.
4. Add archive extraction and robust game metadata/artwork after the direct ROM import is tested.
5. Reconstruct the LinkCable backend/protocol from documented app behavior and code; implement authentication, friend discovery, and transport only after the protocol is understood.
6. Test performance and JIT requirements on the target iPhone/iOS version. Do not promise full DS performance before real-device tests.
7. Add signing and SideStore installation workflow after the unsigned build is verified.

## Evidence boundary
The Android JNI export names show native entry points but do not by themselves prove the emulator core's source, license, protocol, or iOS compatibility. No emulator core is bundled in this starter.
