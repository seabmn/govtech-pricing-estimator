# Pricing Formulas & Golden Test Cases

## Formulas (All calculations use `decimal`, rounded to 2dp with `MidpointRounding.AwayFromZero`)
1. `Subtotal = Sum(LineItem.Days * LineItem.DayRate)`
2. `ContingencyAmount = Round(Subtotal * (ContingencyPercent / 100m), 2)`
3. `SubtotalWithContingency = Subtotal + ContingencyAmount`
4. `DiscountAmount = Round(SubtotalWithContingency * (DiscountPercent / 100m), 2)`
5. `NetTotal = SubtotalWithContingency - DiscountAmount`
6. `VatAmount = Round(NetTotal * (VatPercent / 100m), 2)`
7. `GrossTotal = NetTotal + VatAmount`

## Golden Test Cases (Default Contingency = 15%, Default UK VAT = 20%)

| Case | Subtotal | Discount % | Discount £ | Contingency % | Contingency £ | Net Total | VAT (20%) | Gross Total |
|------|----------|------------|------------|---------------|---------------|-----------|-----------|-------------|
| TC-1 | 12000.00 | 10.00      | 1380.00    | 15.00         | 1800.00       | 12420.00  | 2484.00   | 14904.00    |
| TC-2 | 8500.00  | 15.00      | 1466.25    | 15.00         | 1275.00       | 8308.75   | 1661.75   | 9970.50     |
| TC-3 | 25000.00 | 5.00       | 1437.50    | 15.00         | 3750.00       | 27312.50  | 5462.50   | 32775.00    |
| TC-4 | 42000.00 | 20.00      | 9660.00    | 15.00         | 6300.00       | 38640.00  | 7728.00   | 46368.00    |
| TC-5 | 15000.00 | 7.50       | 1293.75    | 15.00         | 2250.00       | 15956.25  | 3191.25   | 19147.50    |
