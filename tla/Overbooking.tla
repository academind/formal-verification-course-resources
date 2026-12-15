----------------------------- MODULE Overbooking -----------------------------
EXTENDS LastSeat

PairSawFree ==
    Cardinality(booked) > Seats =>
        \E c1, c2 \in booked : c1 # c2 /\ sawFree[c1] /\ sawFree[c2]
=============================================================================
