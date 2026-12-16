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

passes_with() {
  local name="$1" expected="$2"
  shift 2
  if ! output="$("$@" 2>&1)"; then
    echo "FAIL $name: expected success"
    echo "$output"
    failures=$((failures + 1))
  elif grep -qF -- "$expected" <<<"$output"; then
    echo "ok   $name (prints: $expected)"
    show "$name" "$output"
  else
    echo "FAIL $name: passed without \"$expected\""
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
    java -cp "$TLA2TOOLS" tlc2.TLC -config LastSeat.cfg LastSeat.tla
  fails_with "TLC prints the race's trace" \
    "trace: Check(alice) -> Check(bob) -> Book(alice) -> Book(bob), booked = {alice, bob}" \
    with_trace java -cp "$TLA2TOOLS" tlc2.TLC -config LastSeat.cfg LastSeat.tla
  passes_with "TLC checks the fixed booking" "No error has been found." \
    java -cp "$TLA2TOOLS" tlc2.TLC -config LastSeatFixed.cfg LastSeatFixed.tla
  passes_with "TLC accepts the weak invariant TypeOK on the racy booking" "No error has been found." \
    java -cp "$TLA2TOOLS" tlc2.TLC -config WeakSpec.cfg WeakSpec.tla
  counts "one customer" customers-1 "3 states generated, 3 distinct states found"
  counts "two customers" customers-2 "15 states generated, 13 distinct states found"
  counts "three customers" customers-3 "106 states generated, 69 distinct states found"
  counts "four customers" customers-4 "797 states generated, 385 distinct states found"
  passes "TLC finds no overbooking with one customer and one seat" \
    java -cp "$TLA2TOOLS" tlc2.TLC -config seats/one-customer-one-seat.cfg LastSeat.tla
  passes "TLC finds no overbooking with two customers and two seats" \
    java -cp "$TLA2TOOLS" tlc2.TLC -config seats/two-customers-two-seats.cfg LastSeat.tla
  fails_with "TLC finds overbooking with three customers and two seats" "Invariant NoOverbooking is violated" \
    java -cp "$TLA2TOOLS" tlc2.TLC -config seats/three-customers-two-seats.cfg LastSeat.tla
  fails_with "TLC stops the race with two customers on one seat after 12 distinct states" \
    "13 states generated, 12 distinct states found, 3 states left on queue" \
    java -cp "$TLA2TOOLS" tlc2.TLC -config LastSeat.cfg LastSeat.tla
  fails_with "TLC stops the race with three customers on one seat after 27 distinct states" \
    "33 states generated, 27 distinct states found, 13 states left on queue" \
    java -cp "$TLA2TOOLS" tlc2.TLC -config seats/three-customers-one-seat.cfg LastSeat.tla
  pair "two customers" two-customers "15 states generated, 13 distinct states found"
  pair "three customers" three-customers "106 states generated, 69 distinct states found"
  fails_with "TLC prints the race's trace with three customers on one seat" \
    "trace: Check(alice) -> Check(bob) -> Book(alice) -> Book(bob), booked = {alice, bob}" \
    with_trace java -cp "$TLA2TOOLS" tlc2.TLC -config seats/three-customers-one-seat.cfg LastSeat.tla
}

pair() {
  passes_with "TLC finds two customers who both saw the seat free in every overbooking with $1" "$3" \
    java -cp "$TLA2TOOLS" tlc2.TLC -config "pair/$2.cfg" Overbooking.tla
}

with_trace() {
  local output status
  output="$("$@" 2>&1)"
  status=$?
  printf '%s\ntrace: %s, %s\n' "$output" \
    "$(sed -n 's/^State [0-9]*: <\([A-Za-z]*([a-z]*)\) .*/\1/p' <<<"$output" | paste -sd ' ' | sed 's/ / -> /g')" \
    "$(grep -o 'booked = .*' <<<"$output" | tail -n 1)"
  return "$status"
}

counts() {
  passes_with "TLC counts the race model's states with $1" "$3" \
    java -cp "$TLA2TOOLS" tlc2.TLC -config "sizes/$2.cfg" LastSeat.tla
}

quint() {
  cd "$root/quint"
  fails_with "Quint finds the last-seat race" "❌ noOverbooking" \
    command quint verify lastSeat.qnt
  passes "Quint verifies the fixed booking" command quint verify lastSeatFixed.qnt --apalache-config=apalache.json
}

dafny() {
  cd "$root/dafny"
  passes_with "Dafny proves Abs" "1 verified, 0 errors" command dafny verify Abs.dfy
  passes_with "Dafny proves Book and CountBooked" "3 verified, 0 errors" command dafny verify Booking.dfy
  fails_with "Dafny rejects the off-by-one booking" "a postcondition could not be proved" \
    command dafny verify BookingBug.dfy
  fails_with "Dafny rejects a call that breaks Book's precondition" "a precondition for this call could not be proved" \
    command dafny verify Caller.dfy
  passes_with "Dafny accepts a call that meets Book's precondition" "1 verified, 0 errors" \
    command dafny verify CallerOk.dfy
  passes_with "JavaScript calls the compiled Book with booked 2 and seats 1, and nothing stops it" \
    "Book(2, 1) returned newBooked = 2, ok = false" book_from_js
  fails_with "Dafny needs a loop invariant" "a postcondition could not be proved" \
    command dafny verify CountBookedNoInvariant.dfy
  fails_with "Dafny rejects an invariant the loop body does not keep" "this invariant could not be proved to be maintained by the loop" \
    command dafny verify CountBookedWeakInvariant.dfy
  passes_with "Dafny accepts a Book that never books under newBooked <= seats alone" "1 verified, 0 errors" \
    command dafny verify BookingWeakContract.dfy
  passes_with "Dafny accepts a Book that reports a booking it never made under newBooked <= seats alone" "1 verified, 0 errors" \
    command dafny verify BookingWeakClaimsSuccess.dfy
  passes_with "Dafny accepts a Book that never books under the full contract" "1 verified, 0 errors" \
    command dafny verify BookingNeverBooks.dfy
  fails_with "Dafny rejects a Book that reports a booking it never made" "a postcondition could not be proved" \
    command dafny verify BookingClaimsSuccess.dfy
}

book_from_js() {
  local out status
  out="$(mktemp -d)"
  command dafny translate js --include-runtime --output "$out/Booking.js" Booking.dfy &&
    cat "$out/Booking.js" CallBook.js | node
  status=$?
  rm -rf "$out"
  return "$status"
}

source_lines() {
  local lines
  lines="$(find "$1/$2" -type f \( -name '*.lean' -o -name '*.c' -o -name '*.cpp' -o -name '*.h' \) -exec cat {} + | wc -l)"
  printf '%s: %s lines\n' "$2" "$lines"
}

lean() {
  cd "$root/lean"
  passes_with "Lean checks the booking proofs" "Build completed successfully" lake build
  passes_with "Lean shows book_safe's goals" "⊢ v.booked + 1 ≤ v.seats" lake env lean Goals.lean
  passes_with "Lean shows bookMany_safe's generalized ih" "ih : ∀ (v : Venue), Safe v → Safe (bookMany n v)" \
    lake env lean Goals.lean
  passes_with "Lean turns bookMany 0 v into v" "⊢ Safe v" lake env lean Goals.lean
  passes_with "Lean lists the axioms book_safe uses" "'book_safe' depends on axioms: [propext, Quot.sound]" \
    lake env lean Axioms.lean
  passes_with "Lean lists the axioms the proofs use" "'bookMany_safe' depends on axioms: [propext, Quot.sound]" \
    lake env lean Axioms.lean
  fails_with "Lean rejects a false theorem" "unsolved goals" lake env lean Rejected.lean
  fails_with "Lean records the rejected theorem as sorry" "'book_always_succeeds' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]" \
    lake env lean Rejected.lean
  fails_with "Lean names the open case after Decidable's isFalse" "case isFalse" lake env lean Rejected.lean
  fails_with "Lean marks split's unnamed hypothesis inaccessible" "h✝ : ¬v.booked < v.seats" lake env lean Rejected.lean
  fails_with "Lean leaves False to prove in the full venue's case" "⊢ False" lake env lean Rejected.lean
  passes_with "Lean types Safe as a proposition" "Safe (v : Venue) : Prop" lake env lean Claims.lean
  passes_with "Lean types book_safe as a proof of Safe (book v)" "book_safe (v : Venue) (h : Safe v) : Safe (book v)" \
    lake env lean Claims.lean
  passes "Lean proves that three booked of five seats is Safe and six of five is not" lake env lean Values.lean
  fails_with "Lean finds no proof that six booked of five seats is Safe" "is false" lake env lean ValuesRejected.lean
  fails_with "Lean's decide reports the proposition for six of five false" "Tactic \`decide\` proved that the proposition" \
    lake env lean ValuesRejected.lean
  passes_with "Lean computes the 2025 credit at the investment income limit and one dollar over" "(8046, 0)" \
    lake env lean TaxCliff.lean
  passes_with "Lean accepts the unproved booking file with a warning for each sorry" 'declaration uses `sorry`' \
    lake env lean Unproved.lean
  passes_with "Lean accepts the proved booking file with no sorry: book_safe rests only on propext and Quot.sound" "'book_safe' depends on axioms: [propext, Quot.sound]" \
    lake env lean Proved.lean
  passes_with "Lean accepts the proved booking file with no sorry: bookMany_safe rests only on propext and Quot.sound" "'bookMany_safe' depends on axioms: [propext, Quot.sound]" \
    lake env lean Proved.lean
  passes_with "Lean accepts a theorem that proves only True, resting on no axioms" "'book_safe_placeholder' does not depend on any axioms" \
    lake env lean Proved.lean
  passes_with "Lean proves the misstated Fermat's Last Theorem false with a = b = c = 0 and n = 3" "'misstated_fermat_is_false' does not depend on any axioms" \
    lake env lean FermatMisstated.lean
  local lean_src
  lean_src="$(mktemp -d)"
  passes "Git fetches Lean's source at the course's toolchain" \
    git clone --quiet --depth 1 --branch "$(cut -d: -f2 lean-toolchain)" https://github.com/leanprover/lean4.git "$lean_src"
  passes_with "Lean's kernel is 7556 lines" "src/kernel: 7556 lines" source_lines "$lean_src" src/kernel
  passes_with "Lean's elaborator is 77465 lines" "src/Lean/Elab: 77465 lines" source_lines "$lean_src" src/Lean/Elab
  passes_with "Lean's src/Lean is 288788 lines" "src/Lean: 288788 lines" source_lines "$lean_src" src/Lean
  passes_with "Lean's whole source is 775701 lines" "src: 775701 lines" source_lines "$lean_src" src
}

liquid() {
  cd "$root/liquid"
  passes_with "Liquid Haskell accepts book, which adds one only while booked < seats" "LIQUID: SAFE" liquid_ghc Booking.hs
  fails_with "Liquid Haskell rejects book adding one with no check" "Liquid Type Mismatch" liquid_ghc BookingBug.hs
  fails_with "Liquid Haskell rejects setBooked, which sets booked directly" "Liquid Type Mismatch" liquid_ghc SetBooked.hs
}

liquid_ghc() {
  local out status
  out="$(mktemp -d)"
  ghc -package-env liquidhaskell -fforce-recomp -fplugin=LiquidHaskell -outputdir "$out" "$1"
  status=$?
  rm -rf "$out"
  return "$status"
}

kani() {
  cd "$root/kani"
  passes "the unit test passes" cargo test --quiet
  fails_with "Kani finds the refund overflow" "Failed Checks: attempt to multiply with overflow" \
    cargo kani --harness proofs::refund_never_exceeds_price --exact
  fails_with "Kani plays back the refund overflow's counterexample" "// 2147483648" \
    cargo kani --harness proofs::refund_never_exceeds_price --exact -Z concrete-playback --concrete-playback=print
  passes_with "Kani proves the fixed refund" "VERIFICATION:- SUCCESSFUL" \
    cargo kani --harness proofs::fixed_refund_never_exceeds_price --exact
  passes_with "proptest finds no refund above a ticket price" "test properties::refund_never_exceeds_price ... ok" \
    cargo test -- --exact properties::refund_never_exceeds_price
}

verus() {
  cd "$root/verus"
  passes_with "Verus proves book" "2 verified, 0 errors" command verus booking.rs
  fails_with "Verus rejects the off-by-one booking" "postcondition not satisfied" command verus booking_bug.rs
}

with_steps() {
  local output status
  output="$("$@" 2>&1)"
  status=$?
  printf '%s\nsteps: %s\n' "$output" "$(sed -n 's/^E *state\.\(book\|cancel\)/\1/p' <<<"$output" | paste -sd ' ')"
  return "$status"
}

python() {
  cd "$root/python"
  fails_with "Hypothesis finds the group overbooking" "groups=[['a', 'aa']]" \
    env PYTHONPATH=bug python -m pytest -q tests/test_venue.py
  fails_with "the model-based test finds the rebooking bug" \
    "steps: book(customer='alice') book(customer='bob') book(customer='alice')" \
    with_steps env PYTHONPATH=bug python -m pytest -q tests/test_venue_model.py
  passes "the fixed venue passes every test" env PYTHONPATH=fixed python -m pytest -q tests
}

for tool in "$@"; do
  echo "== $tool"
  "$tool"
done

exit $((failures > 0))
