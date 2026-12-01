------------------------------ MODULE LastSeat ------------------------------
EXTENDS Naturals, FiniteSets

CONSTANTS Customers, Seats

VARIABLES phase, booked, sawFree

vars == <<phase, booked, sawFree>>

Init ==
    /\ phase = [c \in Customers |-> "check"]
    /\ booked = {}
    /\ sawFree = [c \in Customers |-> FALSE]

Check(c) ==
    /\ phase[c] = "check"
    /\ sawFree' = [sawFree EXCEPT ![c] = Cardinality(booked) < Seats]
    /\ phase' = [phase EXCEPT ![c] = "book"]
    /\ UNCHANGED booked

Book(c) ==
    /\ phase[c] = "book"
    /\ booked' = IF sawFree[c] THEN booked \cup {c} ELSE booked
    /\ phase' = [phase EXCEPT ![c] = "done"]
    /\ UNCHANGED sawFree

Next == \E c \in Customers : Check(c) \/ Book(c)

Spec == Init /\ [][Next]_vars

NoOverbooking == Cardinality(booked) <= Seats
=============================================================================
