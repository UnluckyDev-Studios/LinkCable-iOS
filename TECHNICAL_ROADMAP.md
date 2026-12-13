# Technical Roadmap – LinkCable iOS

## License decision (2026-12-13)

**Project license: AGPL-3.0**

Reason: keep the door open to integrate Delta / MelonDSDeltaCore / GBADeltaCore, which are AGPL. The entire application is treated as AGPL; distributed binaries require corresponding source.

## Implemented

### 0.2.0
- SwiftUI shell, local library, ROM import, XcodeGen, Actions IPA

### 0.3.x
- Link tab: WKWebView → linkcable.app
- Game detail + jump to Link tab
- AGPL-3.0 LICENSE

## Emulator path (AGPL-aligned)

### Preferred long-term stack
1. **DeltaCore** (middleware) + **MelonDSDeltaCore** (DS) – AGPL, already runs on iOS in Delta
2. **GBADeltaCore** or mGBA (MPL) for GBA – if mGBA is used, MPL file-level obligations still apply to those files

### Why not “copy Delta into the app” in one step
- MelonDSDeltaCore depends on DeltaCore APIs, skins, mappings, and a large C++/ObjC++ tree
- Build is CocoaPods + submodules + Xcode; fragile on pure CI without a Mac for debugging
- Expected effort: many weeks, not a single PR

### Phased plan under AGPL
1. [x] Declare AGPL-3.0
2. [ ] Document exact Delta submodule versions and build steps
3. [ ] Experimental Actions job: checkout MelonDSDeltaCore + DeltaCore (compile-only, may fail)
4. [ ] Minimal host that starts one .nds via MelonDSDeltaCore (no full Delta UI)
5. [ ] Wire our library “Play” button to that host
6. [ ] GBA core; saves; optional LinkCable protocol work

## Hybrid (current product)
Until native cores ship: play multiplayer via Link tab (official site); store ROMs locally in this app; use Delta separately for offline native emulation if desired.

## Constraints
- iPhone-only workflow (SideStore + GitHub Actions)
- No shipping of ROMs/BIOS
- AGPL source disclosure when distributing IPAs or network services
