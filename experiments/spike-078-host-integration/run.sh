#!/bin/bash
set -euo pipefail
swiftc=.toolchains/host/swift-6.4.0-RELEASE-osx/usr/bin/swiftc
src=experiments/spike-078-host-integration
mkdir -p .build
out=$(mktemp -d .build/spike-078.XXXXXX)
trap 'rm -rf "$out"' EXIT
flags=(-swift-version 6 -sdk "$(xcrun --sdk macosx --show-sdk-path)" -module-cache-path "$out/cache" \
    -enable-experimental-feature LifetimeDependence -enable-experimental-feature Lifetimes)
for mode in -Onone -O; do
    echo "$mode"
    "$swiftc" "${flags[@]}" "$mode" -module-name HostProbe -emit-library -emit-module \
        -emit-module-path "$out/HostProbe.swiftmodule" "$src/Host.swift" -o "$out/libHostProbe.dylib"
    "$swiftc" "${flags[@]}" "$mode" -I "$out" -L "$out" -lHostProbe "$src/main.swift" -o "$out/client"
    "$out/client"
done

# Exclusivity is diagnosed during compilation, after type checking.
if "$swiftc" "${flags[@]}" -Onone -I "$out" -D OVERLAP -c "$src/main.swift" -o "$out/Overlap.o" 2>"$out/diagnostic"; then
    echo "Expected overlapping pool access to fail" >&2
    exit 1
fi
grep -Fq "error: overlapping accesses to 'self.pool'" "$out/diagnostic" || { cat "$out/diagnostic"; exit 1; }
echo "Expected exclusivity diagnostic confirmed for self.pool"
