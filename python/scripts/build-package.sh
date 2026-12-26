#!/usr/bin/env bash
# Build a Python package of the SDK, and hold its distributions to what the
# SDK's bundle must carry, before anything is uploaded.
#
#   python/scripts/build-package.sh <package dir> <version> [<wheel>...]
#
# Leaves a source distribution and a wheel in <package dir>/dist, at <version>:
# the version this build gives the package (scripts/sdk_version.py python),
# and the one a package that takes xynolog takes it at. It writes that version
# into the pyproject.toml it builds, so it runs on a copy of the checkout, as
# scripts/publish-python-local.sh runs it. CI runs it on every change, so a
# release is not the first place a packaging break is seen.
#
# The wheel is built from the source distribution, as an installer builds one.
# It is then installed in an environment of its own, with each <wheel> named,
# the packages of the SDK's it takes, and every module of it is
# imported there: a module that needs what the package does not declare fails
# here, not in whoever installs it. An extra's libraries are not among what it
# declares: a module that uses one imports it when it is called, so every module
# imports where the package is installed without its extras, as in a service's
# image.
#
# Each distribution carries the repository's LICENSE and names it in its
# metadata. Hatchling takes a LICENSE beside pyproject.toml, and builds without
# one it does not find, so the file is copied there from the repository's root
# before the build and each distribution is held to carrying it after.
#
# Needs `uv` and `python3`.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
(($# >= 2)) || { echo 'usage: build-package.sh <package dir> <version> [<wheel>...]' >&2; exit 2; }
PACKAGE="$(cd "$1" && pwd)"
VERSION="$2"
with=()
for wheel in "${@:3}"; do with+=(--with "$(realpath "$wheel")"); done

NAME=$(sed -n 's/^name = "\(.*\)"$/\1/p' "$PACKAGE/pyproject.toml")
if [ -z "$NAME" ]; then
  echo "::error::no name in $PACKAGE/pyproject.toml" >&2
  exit 1
fi
# What the package is imported as, and its distributions' files are named.
MODULE=${NAME//-/_}

# The checkout's pyproject.toml derives its version from version.json, which a
# build's copy does not hold: the copy states this build's version instead,
# for the package and for the xynolog it takes.
python3 - "$PACKAGE/pyproject.toml" "$NAME" "$VERSION" <<'PY'
import re
import sys
from pathlib import Path

path, name, version = Path(sys.argv[1]), sys.argv[2], sys.argv[3]
text = path.read_text()
text, dynamic = re.subn(r'(?m)^dynamic = \["version"\]$', f'version = "{version}"', text)
text, source = re.subn(r'(?m)^# The checkout\'s version is[^\n]*\n(?:#[^\n]*\n)*\[tool\.hatch\.version\]\n(?:[a-z]+ = [^\n]*\n)+\n', "", text)
if dynamic != 1 or source != 1:
    sys.exit(f"{path} does not derive its version as the checkout's does")
text, taken = re.subn(r'(?m)^    "xynolog",$', f'    "xynolog=={version}",', text)
if taken != (name != "xynolog"):
    sys.exit(f"{path} takes xynolog {taken} times")
path.write_text(text)
PY

cd "$PACKAGE"
rm -rf dist
cp "$ROOT/LICENSE" LICENSE
uv build --out-dir dist

# Exactly these two, named for the version: what is uploaded is this directory.
SDIST="$MODULE-$VERSION.tar.gz"
WHEEL="$MODULE-$VERSION-py3-none-any.whl"
built=(dist/*)
if [ "${#built[@]}" -ne 2 ] || [ ! -f "dist/$SDIST" ] || [ ! -f "dist/$WHEEL" ]; then
  echo "::error::expected $WHEEL and $SDIST in dist, and it holds: ${built[*]}" >&2
  exit 1
fi

# The source distribution holds the package, its README, its LICENSE and its
# metadata.
strays=$(tar -tzf "dist/$SDIST" | sed "s#^$MODULE-$VERSION/##" | grep -v -e '^$' -e "^src/$MODULE/" -e '^README\.md$' -e '^LICENSE$' -e '^pyproject\.toml$' -e '^PKG-INFO$' -e '^\.gitignore$' || true)
if [ -n "$strays" ]; then
  echo "::error::the source distribution holds more than the package:" >&2
  echo "$strays" >&2
  exit 1
fi
if ! tar -xzOf "dist/$SDIST" "$MODULE-$VERSION/LICENSE" | cmp -s - "$ROOT/LICENSE"; then
  echo "::error::the source distribution does not carry the repository's LICENSE" >&2
  exit 1
fi
pkg_info=$(tar -xzOf "dist/$SDIST" "$MODULE-$VERSION/PKG-INFO")
if ! grep -qx 'License-File: LICENSE' <<< "$pkg_info"; then
  echo "::error::the source distribution's metadata does not name its LICENSE (License-File: LICENSE)" >&2
  exit 1
fi

# Installed where nothing of this checkout can be imported in its place.
elsewhere=$(mktemp -d)
trap 'rm -rf "$elsewhere"' EXIT
cd "$elsewhere"
uv run --no-project --isolated "${with[@]}" --with "$PACKAGE/dist/$WHEEL" python - "$NAME" "$MODULE" "$VERSION" "$ROOT" <<'PY'
import importlib
import importlib.metadata
import pkgutil
import sys
from pathlib import Path

name, imported, version, checkout = sys.argv[1:]

installed = importlib.metadata.version(name)
if installed != version:
    sys.exit(f"the wheel installs as {name} {installed}, not {version}")

package = importlib.import_module(imported)
if package.__file__ is None or package.__file__.startswith(checkout):
    sys.exit(f"{imported} was imported from {package.__file__}, not from the installed wheel")

modules = sorted(module.name for module in pkgutil.walk_packages(package.__path__, f"{imported}."))
for module in modules:
    importlib.import_module(module)

files = [str(file) for file in importlib.metadata.files(name) or []]
if f"{imported}/py.typed" not in files:
    sys.exit("the wheel does not say it is typed: it holds no py.typed")
strays = sorted({file.split("/")[0] for file in files} - {imported, f"{imported}-{version}.dist-info"})
if strays:
    sys.exit(f"the wheel holds more than the package: {strays}")

distribution = importlib.metadata.distribution(name)
licence_files = distribution.metadata.get_all("License-File")
if licence_files != ["LICENSE"]:
    sys.exit(f"the wheel's metadata names {licence_files} as its licence files, not LICENSE")
if distribution.read_text("licenses/LICENSE") != Path(checkout, "LICENSE").read_text():
    sys.exit("the wheel does not carry the repository's LICENSE")

print(f"{name} {installed}: {len(modules) + 1} modules, each imported with what the package declares and nothing else")
PY
