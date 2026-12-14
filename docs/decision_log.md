# Decision log

Every decision that changes the data or the scope, with the reason.
If someone asks "why is your number different from X?", the answer should be here.

| ID | Day | Decision | Reason | Impact |
|---|---|---|---|---|
| D-01 | 1 | Use HM Land Registry Price Paid Data, yearly files | Official, free, updated monthly, every sale in England and Wales. Better than Kaggle datasets that are old or synthetic | |
| D-02 | 1 | Limit to Greater London (`county = "GREATER LONDON"`) | Business question is about London. Keeps the model at around 1M rows instead of 10M+ | Filter applied in Power Query |
| D-03 | 1 | Period Jan 2016 to **Jul 2026**, not Sep 2026 | Latest release (28 Oct 2026) includes data to Sep 2026, but sales take months to be registered. Aug and Sep 2026 would look like a drop in sales that didn't really happen | Aug to Sep 2026 excluded. A later test showed the lag is longer than 2 months, see D-27 |
| D-04 | 1 | Use only PPD category `A` | Category B mixes repossessions, company purchases and buy-to-let with a mortgage, and HMLR doesn't say which is which. Category A gives like-for-like market sales. Category B row count is reported in the data quality log | Applied on Day 3 (`int_sales_flagged`) |
| D-05 | 1 | Exclude property type `O` (Other) | Not a normal home (e.g. several parcels of land), prices are not comparable | Applied on Day 3 (`int_sales_flagged`) |
| D-06 | 1 | Use median, not mean, as the main price KPI | London prices are heavily right-skewed. A few very expensive sales in Westminster or Kensington move the mean a lot | |
| D-07 | 1 | Do not store raw data in the repo | Files are large (100+ MB each). Download steps are in `data/README.md` so anyone can rebuild the workbook | |
| D-08 | 1 | Build for Excel 2021 compatibility: no LAMBDA, VSTACK, TEXTSPLIT, GROUPBY | This is the version I have. A workbook built for 2021 also opens and works in Microsoft 365, the reverse is not true | Reusable logic done with LET and named ranges instead of LAMBDA |
| D-09 | 2 | Load data with Power Query into the Data Model, not onto worksheets | One yearly file (2016) has 1,046,796 rows, close to the sheet limit of 1,048,576. The 2021 file is bigger and would be cut silently. Ten years of data is around 10M rows | All loading in Power Query |
| D-10 | 2 | Parse `transfer_date` explicitly from ISO text (`yyyy-mm-dd`) | When the CSV was opened in Excel directly, dates came in as text and depended on regional settings. ISO parsing gives the same result on any PC | `Date.FromText(Text.Start(...))` in `stg_sales` |
| D-11 | 2 | Filter to London and drop address columns inside the per-file function, before combining files | About 88% of rows are outside London. Dropping them first makes refresh faster and uses less memory | `fx_LoadPricePaidFile` |
| D-12 | 2 | Keep the source file name on every row (`source_file`) | Lineage: any row can be traced back to its file | Column in `stg_sales` |
| D-13 | 2 | Read Power Query parameters from named cells on the `Settings` sheet. Raw folder path is built from the workbook location | Anyone who clones the repo can refresh without editing queries | `p_RawFolder` |
| D-14 | 3 | Exclude sales below £10,000 (`p_MinPrice`). Keep very expensive sales | A London home for less than £10k is not a normal market sale (data error, garage space, share of a property). Very high prices (£10m+) are real sales in central London. They don't distort the median, so they stay | Threshold is a parameter on `Settings`, can be changed and refreshed |
| D-15 | 3 | Flag first, filter after: every row gets one `dq_reason`, rules checked in a fixed order (period, category, property type, price) | Shows how many rows each rule removes without reading the files again. A row that breaks several rules is counted once, under the first one | `int_sales_flagged`, data quality log |
| D-16 | 3 | Replace full postcode with postcode district (`SW1A 1AA` -> `SW1A`) | Full postcode is almost unique per sale and would make the Data Model much bigger. District is enough for local analysis | `fact_sales` |
| D-17 | 3 | Check duplicate `transaction_id` outside the main refresh. **Revised on Day 4:** done in a separate query `chk_duplicates`, not in the Data Model | Originally planned as a DAX check. Revised because `transaction_id` is not loaded into the Data Model (D-22). The check reads the files again, so it is excluded from Refresh All and run by hand | `chk_duplicates`, Checks sheet |
| D-18 | 4 | Star schema: one fact table (`fact_sales`) and five dimensions (borough, property type, new build, tenure, date) | Standard model for pivots and DAX. Codes stay in the fact table (small), readable names live in the dimensions. Each name is stored once | Data Model |
| D-19 | 4 | Borough reference data is a CSV in the repo (`data/reference/dim_borough.csv`), not typed on a sheet | Small, rarely changes, readable on GitHub and version-controlled. Unlike raw data, it is committed | `dim_borough` |
| D-20 | 4 | Inner / Outer London follows the ONS statistical definition (14 Inner boroughs incl. Haringey and Newham, Greenwich is Outer) | This is the definition used in ONS statistics, which are joined on Day 7 | `dim_borough[inner_outer]` |
| D-21 | 4 | Calendar covers full years (1 Jan 2016 to 31 Dec 2026) and has an `is_in_period` flag | DAX time intelligence needs complete years. The flag shows where the data ends (31 Jul 2026) | `dim_date` |
| D-22 | 4 | Do not load `transaction_id` into the Data Model | It is a unique 38-character text on every row, which compresses badly and would make the workbook much bigger. It is not used in the analysis | Removed in `fact_sales` |
| D-23 | 5 | Year-over-year measures compare like-for-like periods: 2026 (Jan to Jul) is compared with Jan to Jul 2025, not with the full year 2025 | Data ends on 31 Jul 2026 while the calendar runs to December. A plain year comparison would compare 7 months with 12 and show a fake 61% drop in 2026 volume (33,923 vs 87,083) | `Sales Count PY`, `Median Price PY` |
| D-24 | 5 | The category B sensitivity check is done in Power Query (`chk_sensitivity_b`), not in DAX | Category B is not in the Data Model (D-04). A separate check query compares yearly medians with and without B, and is excluded from Refresh All | `chk_sensitivity_b`, result in data_quality_log.md |
| D-25 | 5 | The new-build premium is read per property type, not only at London level | Most new builds in London are flats, which are cheaper than houses. At total level this mix can make the premium look smaller or even negative | `New Build Premium %` used with property type |
| D-26 | 5 | Only explicit DAX measures are used in pivots, no implicit ones (dragging `price` into Values) | Implicit measures give Sum of price by default, which is meaningless here, and their logic is not visible or reusable | All pivots |
| D-27 | 5 | Sales volume for 2026 is provisional. Volume trends and conclusions use the full years 2016 to 2025. The 2026 volume YoY is shown only with a note | Two effects make the like-for-like 2026 YoY (-34.3%) too negative. (1) Registration lag is longer than 2 months: in the next release (Oct 2026, published 27 Nov 2026) London category A sales for Jan to Jul 2026 grew from 33,923 to 36,143 (+6.5%), and even Jan 2026 grew by 7%. (2) The base is inflated: in Mar 2025 there were 16,590 sales against about 6,000 to 7,000 in a normal month, because the Stamp Duty nil rate band fell from £250,000 to £125,000 on 1 Apr 2025. Without Mar and Apr, and with the newer release, 2026 is about 21% below 2025 and still not complete | The data snapshot is not refreshed (the workbook stays reproducible and the checks keep their expected values). The 2026 median price is kept: in the newer release it moved only from £513,350 to £516,000 |

## Resolved questions (Day 1 checks)

| Question | Answer |
|---|---|
| 15 or 16 columns in yearly files? | 16, `record_status` is included |
| Is `pp-2026.csv` complete? | Yes. 75.9 MB, not 9.3 MB as listed on the download page |
| How are London districts spelled? | Upper case. 33 values. Westminster is `CITY OF WESTMINSTER`, so joins with ONS data must use codes, not names (Day 4) |
| Category B share in London | 15.7% in 2016. A with/without B sensitivity check is planned for Day 5 |
| `record_status` values | Only `A` in 2016. Checked on all years on Day 2 |
