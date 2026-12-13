# Technical Roadmap – LinkCable iOS

## Bereits umgesetzt (0.2.0)

- SwiftUI-Tab-Shell (Bibliothek, Link, Einstellungen)
- Multi-File Document Picker für `.nds` / `.gba` / `.gbc` / `.gb`
- Lokale ROM-Kopie, kollisionssichere Dateinamen, JSON-Metadaten
- Swipe-to-Delete
- project.yml (XcodeGen) mit korrektem `Sources/`-Pfad
- GitHub Actions: unsigned IPA-Build auf macos-14

## Nächste Stufen

### 1. Stabilität & Build
- [x] Projektstruktur korrigieren
- [x] Cloud-Build-Workflow
- [ ] Ersten erfolgreichen unsigned IPA-Build verifizieren
- [ ] Signing-Workflow für SideStore dokumentieren (Apple-ID, Zertifikat)

### 2. Emulator-Kerne
- Android nutzt DeSmuME (DS) und mGBA (GBA). Die `.so`-Dateien sind unbrauchbar für iOS.
- Prüfen, ob offizielle/community iOS-Ports oder buildbare Sources existieren.
- Falls ja: arm64-Build, Swift-Bridging, Frame-/Audio-/Input-Adapter.
- Falls nein: ehrliche Alternative (z. B. WebView der Website + native Hülle) dokumentieren.
- Performance-Test auf iPhone 16 / aktuelle iOS-Version. DS ohne JIT ist kritisch.

### 3. Spielstände & UX
- Save-States und Battery-Saves
- Optional ZIP-Entpacken
- Artwork / bessere Metadaten (später)

### 4. LinkCable / Multiplayer
- Protokoll und Backend von LinkCable sind nicht öffentlich dokumentiert.
- Reverse-Engineering oder offizielle Kooperation nötig.
- Bis dahin: Link-Tab verweist auf https://linkcable.app

### 5. Grenzen (ehrlich)
- Kein Mac vorhanden → alles über Cloud-Build + SideStore.
- Kostenlose GitHub-macOS-Runner sind limitiert; große C++-Emulator-Builds können fehlschlagen oder sehr lange dauern.
- Vollständige 1:1-Nachbildung der Android-App inkl. Netplay ist ein großes Projekt, kein Wochenend-Task.

## Evidenz-Grenze
JNI-Namen aus der APK zeigen nur Einstiegspunkte. Sie beweisen weder den genauen Core-Stand, die Lizenz noch die iOS-Kompatibilität. In diesem Starter sind **keine** Emulator-Kerne enthalten.
