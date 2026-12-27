#!/bin/bash
set -euo pipefail
swiftc=.toolchains/host/swift-6.4.0-RELEASE-osx/usr/bin/swiftc
src=experiments/spike-077-window-reservation
mkdir -p .build
out=$(mktemp -d .build/spike-077.XXXXXX)
trap 'rm -rf "$out"' EXIT
flags=(-swift-version 6 -sdk "$(xcrun --sdk macosx --show-sdk-path)" -module-cache-path "$out/cache" \
    -enable-experimental-feature LifetimeDependence -enable-experimental-feature Lifetimes)
for mode in -Onone -O; do
    echo "$mode"
    "$swiftc" "${flags[@]}" "$mode" -module-name WindowProbe -emit-library -emit-module \
        -emit-module-path "$out/WindowProbe.swiftmodule" "$src/Window.swift" -o "$out/libWindowProbe.dylib"
    "$swiftc" "${flags[@]}" "$mode" -I "$out" -L "$out" -lWindowProbe "$src/main.swift" -o "$out/client"
    "$out/client"
done
