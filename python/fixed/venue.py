class Venue:
    def __init__(self, seats: int) -> None:
        self.seats = seats
        self.booked: set[str] = set()

    def book(self, customer: str) -> bool:
        if customer in self.booked:
            return True
        if len(self.booked) < self.seats:
            self.booked.add(customer)
            return True
        return False

    def book_group(self, customers: list[str]) -> bool:
        newcomers = set(customers) - self.booked
        if len(self.booked) + len(newcomers) <= self.seats:
            self.booked.update(newcomers)
            return True
        return False

    def cancel(self, customer: str) -> None:
        self.booked.discard(customer)
