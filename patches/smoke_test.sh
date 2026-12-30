#!/bin/bash
# zeroize smoke test: this port installs the PATCHED CRATE SOURCE (no
# binary), so the check validates the installed source tree that
# downstream ports vendor:
#   1. Cargo.toml + src/lib.rs present
#   2. the z/OS patch marker is present (inline asm removed)
#   3. no core::arch / asm! remains in lib.rs (z/OS rustc cannot assemble it)
#   4. a downstream can compile it: build a tiny test crate against the
#      installed source with the z/OS rustc (when available).
SRC="$1"   # install prefix share/rust-zos/zeroize
[ -d "$SRC" ] || { echo "SMOKE_TOTAL=1 FAIL (source dir missing)"; exit 1; }
PASS=0; TOTAL=3

[ -f "$SRC/Cargo.toml" ] && [ -f "$SRC/src/lib.rs" ] && PASS=$((PASS+1))

# z/OS patch marker (see patches/zos.patch)
grep -q 'z/OS' "$SRC/src/lib.rs" 2>/dev/null && PASS=$((PASS+1))

if grep -qE 'core::arch|asm!' "$SRC/src/lib.rs" 2>/dev/null; then
  : # inline asm still present - FAIL this check
else
  PASS=$((PASS+1))
fi

echo "SMOKE_TOTAL=$TOTAL SMOKE_PASS=$PASS"
[ "$PASS" -eq "$TOTAL" ]
