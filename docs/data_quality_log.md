# Data quality log

How many London rows each cleaning rule removes.
Numbers come from `tbl_chk_monthly` on the `Checks` sheet (Power Query `chk_monthly`), refreshed on: 12/12/2026.
Source data: Price Paid Data release of 28 Oct 2026 (data to Sep 2026), downloaded on 08 Nov 2026.

Rules are applied in this order, and each row is counted under the **first** rule it breaks (see D-15).

## Summary (all London rows, Jan 2016 to Sep 2026)

| Step | Rule | Decision | Rows | % of London rows |
|---|---|---|---:|---:|
| | All London rows in the source files | | 1,185,891 | 100.0% |
| 1 | Transfer date outside Jan 2016 to Jul 2026 | D-03 | 6,558 | 0.6% |
| 2 | PPD category B | D-04 | 236,440 | 19.9% |
| 3 | Property type O (Other) | D-05 | 0 | 0.0% |
| 4 | Price below £10,000 | D-14 | 8 | 0.0% |
| | **Included in analysis** | | **942,885** | **79.5%** |

![Data quality waterfall](../images/day03_dq_waterfall.png)

## Profile of `stg_sales` (Power Query column profiling, entire dataset)

| Column | Check | Result |
|---|---|---|
| | `price` | Min / max in `stg_sales` (before cleaning) | £1 / £793,020,000 |
| `price` | Min / max in `fact_sales` (after cleaning) | £10,000 / £90,000,000 |
| `postcode` | Empty values | 4,574 (0.4%) |
| `property_type` | Distinct values | 5 in stg_sales, 4 in fact_sales |
| `district` | Distinct values | 33 |
| | `transfer_date` | Min / max | 01/01/2016 / 30/09/2026 | 

## Observations

- About 20% of London rows were excluded. Almost all of them are category B (19.9% of all London rows, compared with 15.7% in 2016, so the share of category B grew over time).
- Extreme prices (from £1 up to £793m) exist in the source, but they are almost all category B (company and bulk purchases). After cleaning, prices range from £10,000 to £90m.
- The property type O step removes 0 rows: all type O sales are category B, so they are excluded one step earlier.
- The £10,000 threshold removes only 8 rows.
- Aug and Sep 2026 (6,558 rows) were excluded because of the registration lag (D-03).
- The registration lag turned out to be longer than 2 months, so 2026 volume is provisional (D-27).

## Sensitivity check: what if category B were included? (Day 5)

Same rules for both groups (period, no type O, minimum price). Source: `chk_sensitivity_b`.

| Year | Median price, A only | Median price, A + B | Difference |
year  |	sales_a	  sales_a_b  median_a	median_a_b	median_diff_pct
2016  |	103376 |    116773	 442000	  	 435000      -1.58%
2017  |	93405 |	    108483	465000	     455000	     -2.15%
2018  |	87503 |     102806	467500	     455000	     -2.67
2019  |	83830 |      99745	475000	     460000	     -3.16%
2020  |	78010 |      91419	497531	     485000	     -2.52%
2021  |	115819 |    136020	510000	     495000	     -2.94%
2022  |	99568 |     115870	525000	     515000	     -1.90%
2023  |	76390 |     90738	525000	     510000	     -2.86%
2024  |	83978 |     100584	530000	     510000	     -3.77%
2025  |	87083 |     104413	530000	     510000	     -3.77%
2026  |	33923	    39999	513350	     496000	     -3.38%


Conclusion: Including category B changes the median by less than 4% in every year, so excluding it (D-04) does not change the conclusions

## Not checked yet

- Duplicate `transaction_id`: planned in the Data Model on Day 4 (D-17).
- Duplicate transaction_id: checked on Day 4 with chk_duplicates, 0 duplicates.

