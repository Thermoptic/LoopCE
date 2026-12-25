#!/bin/bash
# The GitHub build uses a newer Swift than Catalina has. This catches the newer syntax that slips in most easily.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
status=0

check() {
  if grep -rnE --include='*.swift' "$1" Sources; then
    echo "^^^ not available in Swift 5.3 / macOS 10.15: $2"
    status=1
  fi
}

check '(if|guard|,) (let|var) [A-Za-z_]+( else)?( \{|,|$)' 'if let x { } shorthand'
check '\bawait\b|\basync (let|throws|->)|@MainActor|Task \{' 'Swift concurrency'
check '= (if|switch) ' 'if/switch expressions'
check '\.onChange\(|@StateObject|systemName:|Color\(nsColor:|foregroundStyle' 'newer SwiftUI'
check 'String\(localized:|URL\(filePath:|Date\.now' 'newer Foundation'
check '^import (Defaults|Luminare)' 'removed dependency'

[[ $status -eq 0 ]] && echo "No newer Swift syntax found."
exit $status
