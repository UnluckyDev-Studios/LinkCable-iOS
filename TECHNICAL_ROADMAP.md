# Technical Roadmap – LinkCable iOS

## Bereits umgesetzt

### 0.2.0
- SwiftUI-Tab-Shell, lokale Spielebibliothek, ROM-Import
- project.yml + GitHub Actions (unsigned IPA)

### 0.3.0
- Link-Tab: eingebettete WKWebView von https://linkcable.app
- Spiel-Detailblatt in der Bibliothek

## Emulator-Recherche (Stand 2026-12-13)

### GBA / GB / GBC
| Core | Lizenz | iOS-Stand | Eignung für uns |
|------|--------|-----------|-----------------|
| **mGBA** | MPL-2.0 | Kein offizielles iOS-App-Binary; Core ist portierbar (CMake, Metal laut Dev-Docs). Wird in anderen Apps (z. B. Retropa) genutzt. | Beste technische Wahl. Core aus Source bauen + Swift-Bridge nötig. |
| VBA-M | GPL | In Delta als GBA-Core | GPL-Infektion der gesamten App; für private Nutzung ok, aber Copyleft streng. |
| Provenance Core-VisualBoyAdvance | diverse | Open Source Frontend | Schwer als isolierte Library zu übernehmen. |

### Nintendo DS
| Core | Lizenz | iOS-Stand | Eignung |
|------|--------|-----------|---------|
| **melonDS** | GPLv3 | Läuft in Delta (MelonDSDeltaCore); experimentelle Forks existieren | Performance ohne JIT auf iOS anspruchsvoll; Integration sehr aufwendig. |
| DeSmuME | GPLv2 | Alter Port nds4ios (veraltet) | Nicht empfohlen. |
| LinkCable Android | DeSmuME + eigene Patches | Nur Android `.so` | Nicht übertragbar. |

### Fazit
- **Kein fertiges „Drop-in“ XCFramework** für mGBA/melonDS, das wir ohne Mac und ohne längere CI-Arbeit einbinden können.
- Vollständige Integration bedeutet: Core als Submodule, iOS-Toolchain in Actions, Audio/Video/Input-Adapter, Save-States, Touch-Controls.
- Das ist ein **Mehrwochen-Projekt**, kein einzelner Build-Schritt.
- Bis dahin: Website im Link-Tab ist der funktionierende Multiplayer-Weg; die Bibliothek speichert ROMs für später.

## Nächste Stufen (priorisiert)

1. [x] Recherche dokumentieren
2. [ ] UX: „Spielen“-Hinweis + schneller Sprung zum Link-Tab
3. [ ] Optional: EmulatorBridge-Protokoll + Platzhalter-GBA-View (ohne Core)
4. [ ] mGBA als Git-Submodule + erster CMake-iOS-Versuch in Actions (separater Job, darf failen)
5. [ ] Swift-Bridge + Frame-Callback, wenn der Core-Build stabil ist
6. [ ] Touch-Controls, Saves, dann DS

## Grenzen (ehrlich)
- Nur iPhone + SideStore + kostenlose macOS-Minutes → Debugging von C++-Cores ist mühsam.
- LinkCable-Serverprotokoll ist nicht öffentlich; echte Kompatibilität mit dem Android-Netplay braucht Reverse Engineering oder Kooperation.
- Private Nutzung: GPL/MPL-Cores sind erlaubt, Source der eigenen Änderungen muss bei Verbreitung offengelegt werden (MPL file-based, GPL stärker).
