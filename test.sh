#!/bin/bash
# 실제 화면은 건드리지 않고 판단 로직만 시험한다.
set -euo pipefail
cd "$(dirname "$0")"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
swiftc Sources/Core.swift tests/main.swift -o "$T/t" && "$T/t"
