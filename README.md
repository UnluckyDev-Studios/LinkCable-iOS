# LinkCable iOS

Native SwiftUI-App (iPhone) als Grundlage für eine iOS-Umsetzung von [LinkCable](https://linkcable.app).

## Aktueller Stand (0.2.0)

- Dunkle native Oberfläche mit Tabs: **Spiele**, **Link**, **Einstellungen**
- Spielebibliothek mit Import von `.nds`, `.gba`, `.gbc`, `.gb`
- Dateien werden lokal in Documents/ROMs gespeichert
- Swipe-to-Delete, Metadaten als JSON
- GitHub Actions Workflow für **unsigned IPA**

Noch **nicht** enthalten:

- DS- / GBA-Emulator-Kerne
- Spielstände / Save States
- Link-Cable / Netplay / Freunde
- ZIP-Import

## Cloud-Build (kostenlos)

1. Im GitHub-Repository: **Actions** → **Build unsigned iOS app** → **Run workflow**
2. Nach dem Lauf unter Artifacts die Datei `LinkCable-unsigned-ipa` herunterladen
3. Die IPA muss für dein Gerät signiert werden (z. B. über SideStore / eigene Signing-Tools mit deiner Apple-ID)

Die Workflow-Datei liegt unter `.github/workflows/build-ipa.yml`.

## Projektstruktur

```
LinkCable-iOS/
├── Sources/
│   ├── LinkCableApp.swift
│   ├── RootView.swift
│   └── GameLibraryStore.swift
├── project.yml          # XcodeGen
├── .github/workflows/
│   └── build-ipa.yml
├── README.md
└── TECHNICAL_ROADMAP.md
```

## Wichtige Hinweise

- Android-`.so`-Bibliotheken funktionieren **nicht** auf iOS. Emulator-Kerne müssen neu für iOS gebaut/portiert werden.
- ROMs, BIOS, Zertifikate und die originale APK **niemals** committen.
- Die App ist für privaten Gebrauch gedacht. Keine App-Store-Veröffentlichung erforderlich.

## Nächste Schritte (siehe TECHNICAL_ROADMAP.md)

1. Struktur + Cloud-Build stabil halten
2. Emulator-Kerne (mGBA / DeSmuME oder Alternativen) prüfen und portieren
3. Link-Protokoll / Backend-Anbindung klären
4. Signierung + SideStore-Installation
