#!/usr/bin/env bash
# Windows only: give back the RAM that WSL keeps as Linux file cache after a test run. Stops nothing: WSL, containers and
# running tests stay up, they only read their files from disk again.
# Usage: libera_wsl.sh [min_GB]   (default 1: a smaller cache is not what fills the RAM, so it is left alone)
# Exit 0 dropped, or nothing to drop · 1 WSL did not answer. Test: scripts/test_libera_wsl.sh
set -uo pipefail
WSL="${LIBERA_WSL_CMD:-wsl.exe}"; MIN="${1:-1}"
export MSYS_NO_PATHCONV=1
command -v "$WSL" >/dev/null 2>&1 || { echo "no WSL on this device: nothing to drop"; exit 0; }
# wsl.exe prints UTF-16 for its own lists; every distro shares one VM, so one running distro is enough
distro="$("$WSL" -l --running -q 2>/dev/null | tr -d '\0\r')" || distro=""
distro="$(echo "$distro" | awk 'NF {print; exit}')"
[ -n "$distro" ] || { echo "WSL is off: nothing to drop"; exit 0; }
kb="$("$WSL" -d "$distro" -- cat /proc/meminfo 2>/dev/null | awk '/^(Cached|SReclaimable):/ {s+=$2} END {print s+0}')"
[ "${kb:-0}" -gt 0 ] || { echo "WSL ($distro) did not answer"; exit 1; }
gb="$(LC_ALL=C awk -v k="$kb" 'BEGIN {printf "%.1f", k/1048576}')"
if LC_ALL=C awk -v g="$gb" -v m="$MIN" 'BEGIN {exit !(g < m)}'; then
  echo "WSL file cache is only $gb GB: something else holds the RAM"; exit 0
fi
"$WSL" -d "$distro" -u root -- sh -c 'sync; echo 3 > /proc/sys/vm/drop_caches' || { echo "WSL ($distro) did not drop its cache"; exit 1; }
echo "WSL file cache dropped: $gb GB, back to Windows in about 30 s (check with memoria.sh)"
