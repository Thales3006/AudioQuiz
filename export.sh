#!/usr/bin/env bash
set -euo pipefail

GODOT="${GODOT:-godot}"
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$PROJECT_DIR/../build"
TOOLS_DIR="$PROJECT_DIR/Tools/sherpa-onnx"

# speeches/*.wav are build artifacts (not versioned): generate any that are missing.
generate_speeches() {
    bash "$TOOLS_DIR/generate_speeches.sh"
}

linux() {
    local out="$BUILD_DIR/linux"
    mkdir -p "$out/Tools/sherpa-onnx"
    "$GODOT" --headless --export-release "Linux" "$out/Audio_Quiz-linux_x64.x86_64"
    cp -r "$TOOLS_DIR/linux"  "$out/Tools/sherpa-onnx/"
    cp -r "$TOOLS_DIR/models" "$out/Tools/sherpa-onnx/"
    cp -r "$PROJECT_DIR/speeches" "$out/speeches"
    echo "Linux build ready: $out"
}

windows() {
    local out="$BUILD_DIR/windows"
    mkdir -p "$out/Tools/sherpa-onnx"
    "$GODOT" --headless --export-release "Windows" "$out/Audio_Quiz-windows_x64.exe"
    cp -r "$TOOLS_DIR/windows" "$out/Tools/sherpa-onnx/"
    cp -r "$TOOLS_DIR/models"  "$out/Tools/sherpa-onnx/"
    cp -r "$PROJECT_DIR/speeches" "$out/speeches"
    echo "Windows build ready: $out"
}

case "${1:-all}" in
    linux)   generate_speeches; linux ;;
    windows) generate_speeches; windows ;;
    all)     generate_speeches; linux; windows ;;
    *)       echo "Usage: $0 [linux|windows|all]"; exit 1 ;;
esac
