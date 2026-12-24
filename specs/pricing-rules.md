# Pricing Formulas & Golden Test Cases

## Formulas (All calculations use `decimal`, rounded to 2dp with `MidpointRounding.AwayFromZero`)
1. `Subtotal = Sum(LineItem.Days * LineItem.DayRate)`
2. `DiscountAmount = Round(Subtotal * (DiscountPercent / 100m), 2)`
3. `DiscountedSubtotal = Subtotal - DiscountAmount`
4. `ContingencyAmount = Round(DiscountedSubtotal * (ContingencyPercent / 100m), 2)`
5. `NetTotal = DiscountedSubtotal + ContingencyAmount`
6. `VatAmount = Round(NetTotal * (VatPercent / 100m), 2)`
7. `GrossTotal = NetTotal + VatAmount`

## Golden Test Cases (Default Contingency = 15%, Default UK VAT = 20%)

| Case | Subtotal | Discount % | Discount £ | Contingency % | Contingency £ | Net Total | VAT (20%) | Gross Total |
|------|----------|------------|------------|---------------|---------------|-----------|-----------|-------------|
| TC-1 | 12000.00 | 10.00      | 1200.00    | 15.00         | 1620.00       | 12420.00  | 2484.00   | 14904.00    |
| TC-2 | 8500.00  | 15.00      | 1275.00    | 15.00         | 1083.75       | 8308.75   | 1661.75   | 9970.50     |
| TC-3 | 25000.00 | 5.00       | 1250.00    | 15.00         | 3562.50       | 27312.50  | 5462.50   | 32775.00    |
| TC-4 | 42000.00 | 20.00      | 8400.00    | 15.00         | 5040.00       | 38640.00  | 7728.00   | 46368.00    |
| TC-5 | 15000.00 | 7.50       | 1125.00    | 15.00         | 2081.25       | 15956.25  | 3191.25   | 19147.50    |
