pub fn refund_cents(price_cents: u32, percent: u32) -> u32 {
    price_cents * percent / 100
}

pub fn refund_cents_fixed(price_cents: u32, percent: u32) -> u32 {
    (u64::from(price_cents) * u64::from(percent) / 100) as u32
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn half_refund() {
        assert_eq!(refund_cents(5_000, 50), 2_500);
    }
}

#[cfg(kani)]
mod proofs {
    use super::*;

    #[kani::proof]
    fn refund_never_exceeds_price() {
        let price: u32 = kani::any();
        let percent: u32 = kani::any();
        kani::assume(percent <= 100);
        assert!(refund_cents(price, percent) <= price);
    }

    #[kani::proof]
    fn fixed_refund_never_exceeds_price() {
        let price: u32 = kani::any();
        let percent: u32 = kani::any();
        kani::assume(percent <= 100);
        assert!(refund_cents_fixed(price, percent) <= price);
    }
}

#[cfg(test)]
mod properties {
    use super::*;
    use proptest::prelude::*;

    proptest! {
        #[test]
        fn refund_never_exceeds_price(price in 0u32..=1_000_000, percent in 0u32..=100) {
            prop_assert!(refund_cents(price, percent) <= price);
        }
    }
}
