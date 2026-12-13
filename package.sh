#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/game"
mkdir -p ../preview ../build ../release
godot --headless --editor --import >/tmp/import-final 2>&1
godot --headless --export-release Web >/tmp/buildweb 2>&1
godot --headless --export-release macOS >/tmp/buildmac 2>&1
godot --headless --export-release iOS >/tmp/buildios 2>&1
cp ../build/SplatCity.zip ../release/SplatCity-Mac.zip
sed -i 's/LOCALBUILD/""/g' ../build/Chicago.xcodeproj/project.pbxproj
cd ../build
zip -q -r -1 ../release/SplatCity-iPad-Xcode.zip Chicago Chicago.*proj Chicago.pck *.xcframework PrivacyInfo.xcprivacy
cd ../release
unzip -tq SplatCity-iPad-Xcode.zip
unzip -tq SplatCity-Mac.zip
