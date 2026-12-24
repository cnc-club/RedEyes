#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
test -f .build/link.swift || ./build.sh
swiftc -target arm64-apple-macosx14.0 -module-cache-path "${REDEYES_MODULE_CACHE:-.build/ModuleCache}" -whole-module-optimization \
    Sources/{Display,Controller,LidProtocol,Installer,LidClient,SessionReader,Policy,Hardware,Owl,Panel,Language}.swift .build/{identity,link}.swift Tests/Preview.swift -o .build/preview
if [[ "${1:-}" != --compile-only ]]; then .build/preview; fi
