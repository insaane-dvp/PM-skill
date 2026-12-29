#!/usr/bin/env bash
# Test of libera_wsl.sh with a fake wsl.exe. Run: bash scripts/test_libera_wsl.sh  → «ok» or the failing cases.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
fail=0
bad() { echo "FAIL $*"; fail=1; }
cat > "$T/wsl" <<'F'
#!/usr/bin/env bash
echo "$*" | tee -a "$FAKE_LOG" >> "$FAKE_LOG.all"
case "$*" in
  "-l --running -q") [ -n "$FAKE_DISTRO" ] || exit 1; printf '%s\r\n' "$FAKE_DISTRO" ;;
  *meminfo*) printf 'MemTotal: 8000000 kB\nCached: %s kB\nSwapCached: 9000000 kB\nSReclaimable: 0 kB\n' "$FAKE_CACHE" ;;
esac
F
chmod +x "$T/wsl"
c() { : > "$T/log"; FAKE_LOG="$T/log" FAKE_DISTRO="$1" FAKE_CACHE="$2" LIBERA_WSL_CMD="$T/wsl" bash "$HERE/libera_wsl.sh" 2>&1; }

out="$(c Ubuntu 6291456)"; rc=$?
[ $rc -eq 0 ] && echo "$out" | grep -q '6.0 GB' || bad "a 6 GB cache is dropped and its size printed: rc=$rc $out"
grep -q -- '-d Ubuntu -u root .*drop_caches' "$T/log" || bad "the drop runs as root in the running distro: $(cat "$T/log")"

out="$(c Ubuntu 204800)"
grep -q drop_caches "$T/log" && bad "a 0.2 GB cache is left alone: $out"

out="$(c '' 6291456)"; rc=$?
[ $rc -eq 0 ] && [ "$(wc -l < "$T/log")" -eq 1 ] || bad "with WSL off nothing starts it: rc=$rc $(cat "$T/log")"

grep -Eq -- '--shutdown|--terminate|(^| )-t( |$)' "$T/log.all" && bad "a call stops the VM: $(cat "$T/log.all")"
[ $fail -eq 0 ] && echo ok
exit $fail
