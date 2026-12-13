#!/usr/bin/env bash
set -uo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
failures=0

show() {
  printf '::group::output: %s\n%s\n::endgroup::\n' "$1" "$2"
}

passes() {
  local name="$1"
  shift
  if output="$("$@" 2>&1)"; then
    echo "ok   $name"
    show "$name" "$output"
  else
    echo "FAIL $name: expected success"
    echo "$output"
    failures=$((failures + 1))
  fi
}

fails_with() {
  local name="$1" expected="$2"
  shift 2
  if output="$("$@" 2>&1)"; then
    echo "FAIL $name: expected a failure"
    echo "$output"
    failures=$((failures + 1))
  elif grep -qF -- "$expected" <<<"$output"; then
    echo "ok   $name (fails with: $expected)"
    show "$name" "$output"
  else
    echo "FAIL $name: failed without \"$expected\""
    echo "$output"
    failures=$((failures + 1))
  fi
}

tla() {
  cd "$root/tla"
  fails_with "TLC finds the last-seat race" "Invariant NoOverbooking is violated" \
    java -cp "$TLA2TOOLS" tlc2.TLC -workers auto -config LastSeat.cfg LastSeat.tla
  passes "TLC checks the fixed booking" \
    java -cp "$TLA2TOOLS" tlc2.TLC -workers auto -config LastSeatFixed.cfg LastSeatFixed.tla
  for customers in 2 3 4; do
    passes "TLC counts the race model's states with $customers customers" \
      java -cp "$TLA2TOOLS" tlc2.TLC -workers auto -config "sizes/customers-$customers.cfg" LastSeat.tla
  done
}

quint() {
  cd "$root/quint"
  fails_with "Quint finds the last-seat race" "❌ noOverbooking" \
    command quint verify lastSeat.qnt
  passes "Quint verifies the fixed booking" command quint verify lastSeatFixed.qnt --apalache-config=apalache.json
}

dafny() {
  cd "$root/dafny"
  passes "Dafny proves Abs" command dafny verify Abs.dfy
  passes "Dafny proves Book and CountBooked" command dafny verify Booking.dfy
  fails_with "Dafny rejects the off-by-one booking" "a postcondition could not be proved" \
    command dafny verify BookingBug.dfy
  fails_with "Dafny needs a loop invariant" "a postcondition could not be proved" \
    command dafny verify CountBookedNoInvariant.dfy
}

lean() {
  cd "$root/lean"
  passes "Lean checks the booking proofs" lake build
  fails_with "Lean rejects a false theorem" "unsolved goals" lake env lean Rejected.lean
}

kani() {
  cd "$root/kani"
  passes "the unit test passes" cargo test --quiet
  fails_with "Kani finds the refund overflow" "attempt to multiply with overflow" \
    cargo kani --harness refund_never_exceeds_price
  passes "Kani proves the fixed refund" cargo kani --harness fixed_refund_never_exceeds_price
}

verus() {
  cd "$root/verus"
  passes "Verus proves book" command verus booking.rs
  fails_with "Verus rejects the off-by-one booking" "postcondition not satisfied" command verus booking_bug.rs
}

python() {
  cd "$root/python"
  fails_with "Hypothesis finds the group overbooking" "test_never_overbooked" \
    env PYTHONPATH=bug python -m pytest -q tests/test_venue.py
  fails_with "the model-based test finds the rebooking bug" "TestVenueMatchesModel" \
    env PYTHONPATH=bug python -m pytest -q tests/test_venue_model.py
  passes "the fixed venue passes every test" env PYTHONPATH=fixed python -m pytest -q tests
}

for tool in "$@"; do
  echo "== $tool"
  "$tool"
done

exit $((failures > 0))
