"""Swift 6.4 macOS probe for docs/spikes/spike-076-static-requirement-discovery.md."""

from pathlib import Path
import shutil
import subprocess
import tempfile

root = Path(__file__).resolve().parents[2]
fixtures = Path(__file__).resolve().parent
swiftc = root / ".toolchains/host/swift-6.4.0-RELEASE-osx/usr/bin/swiftc"
sdk = subprocess.check_output(["xcrun", "--sdk", "macosx", "--show-sdk-path"], text=True).strip()
(root / ".build").mkdir(exist_ok=True)
scratch = Path(tempfile.mkdtemp(prefix="spike-076.", dir=root / ".build"))
print(f"Results: {scratch}", flush=True)

source = scratch / "GiftUI"
shutil.copytree(root / "Sources/GiftUI", source)
views = source / "DeclarativeView.swift"
definition = "public protocol View<Domain> {"
assert views.read_text().count(definition) == 1
views.write_text(views.read_text().replace(definition, definition + "\n    static var _testShape: UInt16 { get }"))

# No macro is exercised. Keep all state types, omit only the plugin declaration.
state = source / "ObservableState.swift"
original = state.read_text()
prefix, remainder = original.split("/// Generated application schemas", 1)
assert prefix.startswith("@attached(") and "public macro ObservableStateHost()" in prefix
state.write_text("/// Generated application schemas" + remainder)

for flavor in ("regular", "inlinable"):
    out = scratch / flavor
    out.mkdir()
    flags = [swiftc, "-O", "-sdk", sdk, "-module-cache-path", out / "cache",
             "-swift-version", "6", "-enable-experimental-feature", "LifetimeDependence",
             "-enable-experimental-feature", "Lifetimes"]
    rules = (fixtures / "Shape.swift").read_text()
    if flavor == "inlinable":
        rules = rules.replace("static var _testShape", "@inlinable static var _testShape")
        rules = rules.replace("public @inlinable", "@inlinable public")
    (source / "Shape.swift").write_text(rules)
    subprocess.run(flags + ["-module-name", "GiftUI", "-package-name", "GiftUI",
                   "-parse-as-library", "-emit-module", "-emit-module-path", out / "GiftUI.swiftmodule",
                   "-emit-library", "-o", out / "libGiftUI.dylib", *sorted(source.glob("*.swift"))],
                   check=True)
    client = flags + ["-module-name", "Consumer", "-package-name", "Outside", "-I", out]
    subprocess.run(client + ["-L", out, "-lGiftUI", fixtures / "Consumer.swift", fixtures / "main.swift",
                   "-o", out / "client"], check=True)
    subprocess.run([out / "client"], check=True)
    subprocess.run(client + ["-parse-as-library", "-emit-sil", fixtures / "Consumer.swift",
                   "-o", out / "Consumer.sil"], check=True)
