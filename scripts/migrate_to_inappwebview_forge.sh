#!/usr/bin/env bash
# Migrates the project from flutter_inappwebview to flutter_inappwebview_forge.
# See: https://github.com/emirkanacar/flutter_inappwebview/blob/master/documentation/migration-from-upstream.md
# Usage: scripts/migrate_to_inappwebview_forge.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

FORGE_VERSION="${FORGE_VERSION:-^2.1.79}"

if [[ ! -f pubspec.yaml ]]; then
  echo "pubspec.yaml not found in $ROOT" >&2
  exit 1
fi

python3 - "$FORGE_VERSION" <<'PY'
import pathlib
import re
import sys

forge_version = sys.argv[1]
changed = []


def write_if_changed(path: pathlib.Path, new_text: str) -> None:
    old_text = path.read_text()
    if new_text != old_text:
        path.write_text(new_text)
        changed.append(str(path))


# 1. pubspec.yaml: swap the main package, drop upstream platform packages.
pubspec = pathlib.Path("pubspec.yaml")
lines = pubspec.read_text().splitlines(keepends=True)
has_forge = any(
    re.match(r'^\s*["\']?flutter_inappwebview_forge["\']?\s*:', line) for line in lines
)
out = []
for line in lines:
    main = re.match(r'^(\s*)["\']?flutter_inappwebview["\']?\s*:', line)
    if main:
        if not has_forge:
            out.append(f"{main.group(1)}flutter_inappwebview_forge: {forge_version}\n")
            has_forge = True
        continue
    if re.match(
        r'^\s*["\']?flutter_inappwebview_(?!forge\b)[A-Za-z0-9_]+["\']?\s*:', line
    ):
        continue
    out.append(line)
write_if_changed(pubspec, "".join(out))

# 2. Dart imports: point at the forge packages and library.
dart_roots = [d for d in ("lib", "test", "bin", "integration_test", "example") if pathlib.Path(d).is_dir()]
for root in dart_roots:
    for path in pathlib.Path(root).rglob("*.dart"):
        text = path.read_text()
        migrated = re.sub(
            r"package:flutter_inappwebview(?!_forge)", "package:flutter_inappwebview_forge", text
        )
        migrated = migrated.replace(
            "package:flutter_inappwebview_forge/flutter_inappwebview.dart",
            "package:flutter_inappwebview_forge/flutter_inappwebview_forge.dart",
        )
        write_if_changed(path, migrated)

# 3. Android minSdk >= 24.
for gradle in (
    pathlib.Path("android/app/build.gradle.kts"),
    pathlib.Path("android/app/build.gradle"),
):
    if not gradle.exists():
        continue
    text = gradle.read_text()
    migrated = re.sub(
        r"minSdk\s*=\s*flutter\.minSdkVersion\b",
        "minSdk = maxOf(flutter.minSdkVersion, 24)",
        text,
    )
    migrated = re.sub(
        r"minSdkVersion\s+flutter\.minSdkVersion\b",
        "minSdkVersion Math.max(flutter.minSdkVersion, 24)",
        migrated,
    )
    migrated = re.sub(
        r"(minSdk\s*=\s*)(\d+)",
        lambda m: f"{m.group(1)}{max(int(m.group(2)), 24)}",
        migrated,
    )
    migrated = re.sub(
        r"(minSdkVersion\s+)(\d+)",
        lambda m: f"{m.group(1)}{max(int(m.group(2)), 24)}",
        migrated,
    )
    write_if_changed(gradle, migrated)

# 4. Windows: the app-level /await workaround is no longer needed because the
#    forge Windows plugin defines the macro on its own target.
cmake = pathlib.Path("windows/CMakeLists.txt")
if cmake.exists():
    text = cmake.read_text()
    migrated = re.sub(
        r"\n# flutter_inappwebview_windows still builds with /await.*?"
        r"\nadd_definitions\(-D_SILENCE_EXPERIMENTAL_COROUTINE_DEPRECATION_WARNINGS\)\n",
        "\n",
        text,
        flags=re.S,
    )
    write_if_changed(cmake, migrated)

if changed:
    print("Updated:")
    for path in changed:
        print(f"  {path}")
else:
    print("Already migrated; nothing to change.")
PY

echo "==> flutter pub get"
flutter pub get

echo "==> flutter analyze"
flutter analyze --no-fatal-infos --no-fatal-warnings
