"""
Independent reference implementation of the pricing rules in ZCL_SOMS_PRICING.
It was used to calculate the expected values of the ABAP Unit tests and the billing demo.
Same rules: tier 2 (>= 100,000) 5 %, tier 1 (>= 50,000) 2 %, else 0 %, tax 18 % on the
discounted amount, every step rounded to 2 decimals (half up, like ABAP packed numbers).
Run:  python pricing_reference.py
"""
from decimal import Decimal, ROUND_HALF_UP

def r2(x):
    return x.quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)

def calc(gross):
    gross = Decimal(gross)
    if gross < 0:
        raise ValueError("Gross amount cannot be negative")
    pct = Decimal("5.0") if gross >= 100000 else Decimal("2.0") if gross >= 50000 else Decimal("0.0")
    discount = r2(gross * pct / 100)
    taxable = gross - discount
    tax = r2(taxable * Decimal("18.0") / 100)
    return pct, discount, taxable, tax, taxable + tax

if __name__ == "__main__":
    cases = ["0", "2400", "9600", "49999.99", "50000", "54000", "99999.99", "100000", "128000"]
    print(f"{'gross':>10} {'disc%':>6} {'discount':>10} {'taxable':>11} {'tax':>10} {'net payable':>12}")
    for g in cases:
        pct, d, t, tax, net = calc(g)
        print(f"{g:>10} {pct:>6} {d:>10} {t:>11} {tax:>10} {net:>12}")
    try:
        calc("-1")
    except ValueError as e:
        print("negative amount ->", e)
