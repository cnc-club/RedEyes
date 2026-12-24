#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
app="RedEyes.app"
bin="$app/Contents/MacOS"
res="$app/Contents/Resources"
mkdir -p .build/ModuleCache "$bin" "$res"
opt=(-target arm64-apple-macosx14.0 -module-cache-path "${REDEYES_MODULE_CACHE:-.build/ModuleCache}" -whole-module-optimization -swift-version 5)
if [[ Resources/Owl.png -nt Resources/RedEyes.icns || ! -f Resources/RedEyes.icns || Sources/Owl.swift -nt Resources/RedEyes.icns || Tools/MakeIcon.swift -nt Resources/RedEyes.icns ]]; then
  /usr/bin/swiftc "${opt[@]}" Sources/Owl.swift Tools/MakeIcon.swift -o .build/MakeIcon
  .build/MakeIcon .build/RedEyes.iconset
  /usr/bin/iconutil -c icns -o Resources/RedEyes.icns .build/RedEyes.iconset
fi
/usr/bin/swiftc "${opt[@]}" -O Sources/{LidProtocol,LidState,LidDaemon}.swift -o .build/local.dozor.lid
/usr/bin/codesign -f -s - --options runtime --identifier local.dozor.lid .build/local.dozor.lid
/bin/cp .build/local.dozor.lid "$res/local.dozor.lid"
sha=$(/usr/bin/shasum -a 256 .build/local.dozor.lid | cut -d' ' -f1)
cdhash=$(/usr/bin/codesign -dvvv .build/local.dozor.lid 2>&1 | sed -n 's/^CDHash=//p')
[[ ${#sha} == 64 && ${#cdhash} == 40 ]]
printf 'let helperSHA256 = "%s"\nlet helperCDHash = "%s"\n' "$sha" "$cdhash" > .build/identity.swift
link="$app/Contents/XPCServices/PowerLink.xpc"
mkdir -p "$link/Contents/MacOS"
/bin/cp Resources/PowerLink.plist "$link/Contents/Info.plist"
/usr/bin/swiftc "${opt[@]}" -O Sources/{PowerLink,LidProtocol}.swift .build/identity.swift -o "$link/Contents/MacOS/PowerLink"
/usr/bin/codesign --force --sign - --options runtime "$link"
linkhash=$(/usr/bin/codesign -dvvv "$link" 2>&1 | sed -n 's/^CDHash=//p')
[[ ${#linkhash} == 40 ]]
printf 'let linkCDHash = "%s"\n' "$linkhash" > .build/link.swift
/usr/bin/swiftc "${opt[@]}" -Osize Sources/{App,Panel,Language,Display,Controller,Owl,Policy,SessionReader,Hardware,LidProtocol,Installer,LidClient}.swift .build/{identity,link}.swift -o .build/RedEyes
/bin/cp .build/RedEyes "$bin/RedEyes"
/bin/cp Resources/Info.plist "$app/Contents/Info.plist"
/bin/cp Resources/{RedEyes.icns,Owl.png} "$res/"
/bin/cp -R Resources/*.lproj "$res/"
/usr/bin/plutil -lint "$app/Contents/Info.plist"
/usr/bin/codesign --force --sign - --options runtime "$app"
/usr/bin/codesign --verify --deep --strict --verbose=2 "$app"
/usr/bin/ditto -c -k --keepParent --norsrc "$app" RedEyes-Mac-arm64.zip
