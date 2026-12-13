# LinkCable iOS

Native SwiftUI-App (iPhone) als Grundlage für eine iOS-Umsetzung von [LinkCable](https://linkcable.app).

## Aktueller Stand (0.3.0)

- Dunkle native Oberfläche mit Tabs: **Spiele**, **Link**, **Einstellungen**
- Spielebibliothek mit Import von `.nds`, `.gba`, `.gbc`, `.gb`
- Dateien werden lokal in Documents/ROMs gespeichert
- Swipe-to-Delete, Spiel-Detailblatt
- **Link-Tab**: eingebettete WebView von https://linkcable.app (Räume, Freunde, Multiplayer über die Website)
- GitHub Actions Workflow für **unsigned IPA**

Noch **nicht** enthalten:

- Native DS- / GBA-Emulator-Kerne
- Spielstände / Save States
- ZIP-Import

## Cloud-Build

1. **Actions** → **Build unsigned iOS app** → **Run workflow**
2. Artifact `LinkCable-unsigned-ipa` herunterladen
3. Mit SideStore signieren und installieren

## Wichtige Hinweise

- Android-`.so`-Bibliotheken funktionieren **nicht** auf iOS.
- ROMs, BIOS, Zertifikate und die originale APK **niemals** committen.
