#!/usr/bin/env bash
CACHE_DIR="$HOME/.local/share/godot/app_userdata/TCC-Jogo/tts_cache"
if [ -d "$CACHE_DIR" ]; then
    rm -f "$CACHE_DIR"/*.wav
    echo "Cache cleared: $CACHE_DIR"
else
    echo "Cache directory not found: $CACHE_DIR"
fi
