# LinkCable iOS

Open-source native SwiftUI app (iPhone) as a foundation for an iOS version of [LinkCable](https://linkcable.app).

**License: [AGPL-3.0](LICENSE)**

## Current status (0.3.1)

- Dark native UI with tabs: **Games**, **Link**, **Settings**
- Local game library with import of `.nds`, `.gba`, `.gbc`, `.gb`
- Files stored in the app Documents/ROMs folder
- Swipe-to-delete, game detail sheet
- **Link tab**: embedded WebView of https://linkcable.app (rooms, friends, multiplayer via the website)
- GitHub Actions workflow for **unsigned IPA** (SideStore)

Not yet included:

- Native DS / GBA emulator cores
- Save states
- ZIP import
- Native LinkCable protocol (uses website for now)

## License

This project is licensed under the **GNU Affero General Public License v3.0** (AGPL-3.0).

That choice aligns with a possible future integration of [Delta](https://github.com/rileytestut/Delta) / [MelonDSDeltaCore](https://github.com/rileytestut/MelonDSDeltaCore) (also AGPL). If those components are integrated, the whole app stays under AGPL; source must be available to anyone who receives a binary or uses the software over a network.

Third-party code keeps its own terms (e.g. mGBA is MPL-2.0, melonDS is GPLv3). See `TECHNICAL_ROADMAP.md`.

## Cloud build

1. **Actions** → **Build unsigned iOS app** → **Run workflow**
2. Download artifact `LinkCable-unsigned-ipa`
3. Sign with SideStore and install

## Project layout

```
Sources/           SwiftUI app
project.yml        XcodeGen
.github/workflows  unsigned IPA build
LICENSE            AGPL-3.0
TECHNICAL_ROADMAP.md
```

## Contributing / private use

Private use and modification are allowed under AGPL. If you distribute the app (including sideloaded IPAs) or run a modified version as a network service, you must provide the corresponding source under AGPL-3.0.

Never commit ROMs, BIOS files, signing certificates, or the original Android APK.
