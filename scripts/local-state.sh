# Where make build stages this checkout's packages, and the dependency
# caches every checkout shares. A package is staged under its version, so two
# checkouts staging into one directory would hand a bundle the other's
# archive; a cache holds only what a lockfile names, so sharing it is safe.

source "$ROOT/scripts/checkout-build-dir.sh"

LOCAL_PACKAGES="$(checkout_build_dir "$ROOT" packages)"
LOCAL_CACHES="${XDG_CACHE_HOME:-$HOME/.cache}/xynolog-sdk/local"
