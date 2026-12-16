# Formal Verification: Course Resources

The examples shown in Academind's formal verification course on Infinite. Every snippet in the course comes from this repository, and CI checks each one on every push. Correct versions must verify; the buggy versions must fail with the error the course shows.

All examples share one tiny system. A venue has a limited number of seats, customers book them, and the rule that must always hold is:

> Never more bookings than seats.

| Folder | Tool | What it shows |
|---|---|---|
| [`tla`](tla) | TLA+ (TLC) | Two customers race for the last seat. TLC finds the overbooking and prints the step-by-step trace. Booking in one atomic step fixes it. The [`sizes`](tla/sizes) configs count the race model's states: with one, two, three and four customers on one seat, TLC finds 3, 13, 69 and 385 distinct states. The [`seats`](tla/seats) configs show that overbooking needs more customers than seats: one customer cannot overbook one seat, two customers cannot overbook two seats, and three customers overbook two. [`Overbooking.tla`](tla/Overbooking.tla) checks that every overbooking on one seat has two customers who both saw the seat free, with two and with three customers (the [`pair`](tla/pair) configs), and with three customers on one seat TLC prints the same four-step race as with two: alice and bob check, then both book. |
| [`quint`](quint) | Quint | The same race in Quint, TLA+'s typed sibling, found by its model checker (`quint verify`). |
| [`dafny`](dafny) | Dafny | Pre- and postconditions on `Book`, a loop invariant in `CountBooked`, the off-by-one bug the verifier rejects, a call that breaks `Book`'s precondition, the same call from JavaScript running unchecked once `Book` is compiled (specifications are erased at compilation), and what the contract leaves open: a `Book` that never books verifies, one that reports a booking it never made does not. Also `Abs` from Dafny's own guide. |
| [`lean`](lean) | Lean 4 | A proof that booking never overbooks, for any number of bookings, the goals Lean shows at each step of the first proof, the axioms the proofs rest on, the types Lean gives `Safe` (a proposition) and `book_safe` (a proof of `Safe (book v)`), a false claim Lean refuses to accept, showing the case it cannot prove and the sorry it records instead, and `Safe` for a venue with three of five seats booked proved, with six of five refuted (`decide` finds the proposition false). A tax rule as code: the 2025 earned income tax credit, which a family loses entirely once its investment income is over $11,950, computed for $8,046 at the limit and one dollar over, and proved to be zero for every credit and every income over the limit. CI also counts the lines of Lean's own source at the toolchain's version (v4.36.0): 7556 in its kernel (`src/kernel`), 77465 in its elaborator (`src/Lean/Elab`), 288788 in `src/Lean` and 775701 in all of `src`. |
| [`liquid`](liquid) | Liquid Haskell | `booked` refined to at most `seats` in the venue's type. A `book` that adds one only while `booked < seats` passes ("LIQUID: SAFE"); one that always adds one, and a `setBooked` that sets `booked` directly, fail to compile with "Liquid Type Mismatch": the refinement is checked wherever a venue is built. |
| [`kani`](kani) | Kani (Rust) | A refund calculation that passes its unit test but overflows. Kani finds it by checking every price and every percentage up to 100, and concrete playback prints a failing input (price 2147483648, percent 64). |
| [`verus`](verus) | Verus (Rust) | `Book` with a contract proved over Rust code. |
| [`python`](python) | Hypothesis | Property-based testing finds a group-booking bug and shrinks it to the smallest failing example, one seat and one group of two (`seats=1, groups=[['a', 'aa']]`). A model-based (stateful) test finds a second bug: book alice, book bob, book alice again, where the venue says no and the model says yes. The [`conftest.py`](python/tests/conftest.py) derandomizes Hypothesis, so every run prints the same examples. |

## Running the checks

[`scripts/check.sh`](scripts/check.sh) runs the checks for the tools you name, for example `scripts/check.sh dafny lean`. Each tool's install is in [the CI workflow](.github/workflows/check.yml). Every check prints its tool's full output, folded under its name in the CI log; the course copies its outputs from there.
