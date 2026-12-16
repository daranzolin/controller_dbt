# Budget vs. Actuals: how the numbers are prepared

For each department and year, these numbers show how much was budgeted, how
much was actually spent or earned, and the difference. 

## Where the data comes from

The Controller's Office publishes two public datasets on DataSF:

- **Budget:** the adopted budget.
- **Spending and Revenue:** what was actually spent and earned.

Both use the same accounting codes, so we can start with a total and drill down:

- **Who:** Organization Group → Department → Program
- **What for:** Character → Object → Sub-object (the type of spending or revenue)
- **Which pot of money:** Fund Type → Fund → Fund Category

## What happens to the data

1. **Copy.** Both datasets are copied in as published.
2. **Tidy.** Stray spaces are removed, blank codes are marked as missing, and
   amounts and years are stored as numbers.
3. **Keep five years.** Only the latest five fiscal years with actuals are
   kept, now FY2023–FY2027.
4. **Line up.** Budget and actual amounts with the same year and codes are
   added up side by side. A line with only a budget, or only actuals, still
   appears, with zero on the other side.
5. **Check.** Automatic checks confirm the results (see the end of this note).

## How to read the numbers

- **Revenue and spending are separate.** 
- **Budget means the adopted budget.** It leaves out changes made during the
  year, such as supplemental appropriations or money carried forward. A
  department can look over budget simply because it received extra funding
  mid-year.
- **Variance = actual − budget.** A positive number means over budget for
  spending, but more earned than expected for revenue. In the "favorable
  variance" column, positive is always good news.
- **Percent of budget used = actual ÷ budget.** It is blank when there is no
  budget. For a group of rows, divide total actual by total budget; don't add
  or average the percentages.

## Comparing departments fairly

The full data includes everything. Our ranking of the departments most over and
under their spending budget (FY2026, the latest complete year) is narrower, so
that it compares like with like:

- **Operating funds only.** Operating budgets are set one year at a time.
  Capital projects and grants are approved once and spent over several years,
  so a single year can look far over or under budget.
- **Plus debt service paid from other funds.** Departments budget debt service
  mainly in their operating funds, but some is paid from separate funds that
  show no budget (fund category "Unspecified"). Those payments are added back.
- **Minus related government units,** such as the pension and health trust
  funds. Their spending sits largely outside the city budget, so their funds are
  left out entirely. In the full data, their actuals are marked and kept on
  separate rows.

## How we know the numbers are right

The automatic checks confirm that:

- **Totals match the source.** Across the five years, total budget and total
  actuals equal the DataSF datasets to the cent.
- **Nothing is double counted.** No combination of year, program, account, fund
  and the revenue/spending and related-unit labels appears twice.
- **Nothing is missing.** Every amount has a year, a full set of codes, and a
  revenue or spending label.
