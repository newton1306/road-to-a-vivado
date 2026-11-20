#!/usr/bin/env bash
# Run every self-checking testbench with locally-built Icarus Verilog.
set -u
cd "$(dirname "$0")/.." || exit 1
IVDIR="$HOME/.local/iverilog/bin"
IVERILOG="$IVDIR/iverilog"
VVP="$IVDIR/vvp"
mkdir -p sim
fail=0
shopt -s nullglob
for tb in tb/tb_*.v; do
  name=$(basename "$tb" .v)
  mod=${name#tb_}
  vvp_out="sim/${name}.vvp"
  rm -f "$vvp_out"
  if ! "$IVERILOG" -g2005 -s "$name" -o "$vvp_out" rtl/*.v "$tb" >"sim/${name}.build.log" 2>&1; then
    echo "FAIL $mod: compile error"
    fail=1
    continue
  fi
  out=$("$VVP" "$vvp_out" 2>&1)
  if printf '%s\n' "$out" | grep -q "^PASS $mod"; then
    echo "PASS $mod"
  else
    reason=$(printf '%s\n' "$out" | grep -m1 "^FAIL" || printf '%s\n' "$out" | tail -1)
    echo "FAIL $mod: ${reason:-no PASS line}"
    fail=1
  fi
done
exit $fail
