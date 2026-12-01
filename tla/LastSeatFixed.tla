--------------------------- MODULE LastSeatFixed ---------------------------
EXTENDS Naturals, FiniteSets

CONSTANTS Customers, Seats

VARIABLES phase, booked

vars == <<phase, booked>>

Init ==
    /\ phase = [c \in Customers |-> "book"]
    /\ booked = {}

Book(c) ==
    /\ phase[c] = "book"
    /\ booked' = IF Cardinality(booked) < Seats THEN booked \cup {c} ELSE booked
    /\ phase' = [phase EXCEPT ![c] = "done"]

Next == \E c \in Customers : Book(c)

Spec == Init /\ [][Next]_vars

NoOverbooking == Cardinality(booked) <= Seats
=============================================================================
