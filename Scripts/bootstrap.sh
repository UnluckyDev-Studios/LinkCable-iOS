#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

mkdir -p Vendor
if [ ! -d Vendor/DeltaCore/.git ]; then
  git clone --depth 1 --recursive https://github.com/rileytestut/DeltaCore.git Vendor/DeltaCore
fi
if [ ! -d Vendor/MelonDSDeltaCore/.git ]; then
  git clone --depth 1 --recursive https://github.com/rileytestut/MelonDSDeltaCore.git Vendor/MelonDSDeltaCore
fi

# Ensure melonDS submodule
if [ ! -f Vendor/MelonDSDeltaCore/melonDS/src/NDS.h ] && [ ! -f Vendor/MelonDSDeltaCore/melonDS/src/NDS.cpp ]; then
  (cd Vendor/MelonDSDeltaCore && git submodule update --init --recursive) || true
fi

# ZIPFoundation deployment target patch (ignore failure on Linux sed)
sed -i.bak 's/IPHONEOS_DEPLOYMENT_TARGET = 12.0;/IPHONEOS_DEPLOYMENT_TARGET = 15.0;/' \
  Vendor/DeltaCore/External/ZIPFoundation/ZIPFoundation.xcodeproj/project.pbxproj 2>/dev/null || true

# Firmware username
sed -i.bak 's/Config::FirmwareUsername = "Delta";/Config::FirmwareUsername = "LinkCable";/' \
  Vendor/MelonDSDeltaCore/MelonDSDeltaCore/Bridge/MelonDSEmulatorBridge.mm 2>/dev/null || true

xcodegen generate
