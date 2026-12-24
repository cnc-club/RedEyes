#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p .build/ModuleCache
swiftc -target arm64-apple-macosx14.0 -module-cache-path "${REDEYES_MODULE_CACHE:-.build/ModuleCache}" -whole-module-optimization \
    Sources/{LidProtocol,LidState,SessionReader,Policy,Hardware}.swift Tests/Tests.swift -o .build/RedEyesTests
.build/RedEyesTests
swiftc -target arm64-apple-macosx14.0 -module-cache-path "${REDEYES_MODULE_CACHE:-.build/ModuleCache}" -whole-module-optimization \
    Sources/{Language,Policy}.swift Tests/Locales.swift -o .build/CheckLocales
.build/CheckLocales
