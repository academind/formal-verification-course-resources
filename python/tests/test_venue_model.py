from hypothesis import strategies as st
from hypothesis.stateful import RuleBasedStateMachine, invariant, rule

from venue import Venue

SEATS = 2
customers = st.sampled_from(["alice", "bob", "carol"])


class VenueMatchesModel(RuleBasedStateMachine):
    def __init__(self):
        super().__init__()
        self.venue = Venue(SEATS)
        self.model: set[str] = set()

    @rule(customer=customers)
    def book(self, customer):
        expected = customer in self.model or len(self.model) < SEATS
        if expected:
            self.model.add(customer)
        assert self.venue.book(customer) == expected

    @rule(customer=customers)
    def cancel(self, customer):
        self.model.discard(customer)
        self.venue.cancel(customer)

    @invariant()
    def same_bookings(self):
        assert self.venue.booked == self.model


TestVenueMatchesModel = VenueMatchesModel.TestCase
