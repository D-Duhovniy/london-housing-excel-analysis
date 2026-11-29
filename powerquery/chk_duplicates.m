// chk_duplicates
// One-off check: are there duplicate transaction_id values among included sales?
// Reads int_sales_flagged (not fact_sales), because transaction_id is not kept
// in the Data Model (see D-17, D-22).
// Excluded from Refresh All (Connection Properties), refreshed by hand when needed.
// Load: Table on the Checks sheet (tbl_chk_duplicates)

let
    Source = int_sales_flagged,
    Included = Table.SelectRows(Source, each [dq_reason] = "5. Included"),
    Ids = Table.SelectColumns(Included, {"transaction_id"}),

    TotalRows = Table.RowCount(Ids),
    DistinctIds = Table.RowCount(Table.Distinct(Ids)),

    Result = #table(
        type table [rows = Int64.Type, distinct_ids = Int64.Type, duplicates = Int64.Type],
        {{TotalRows, DistinctIds, TotalRows - DistinctIds}}
    )
in
    Result
