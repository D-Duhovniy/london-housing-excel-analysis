// chk_sensitivity_b
// Sensitivity check for D-04 (category A only):
// how would the yearly median price change if category B sales were included?
// Category B rows get the same other rules (period, no type O, minimum price),
// so the only difference between the two medians is category B.
// median_a must match the DAX measure [Median Price] for the same year
// (two independent calculations of the same number, see Checks sheet).
// Excluded from Refresh All, refreshed by hand.
// Load: Table on the Checks sheet (tbl_chk_sensitivity)

let
    Source = int_sales_flagged,

    Comparable = Table.SelectRows(
        Source,
        each ([dq_reason] = "5. Included" or [dq_reason] = "2. Category B")
            and [transfer_date] >= p_StartDate
            and [transfer_date] <= p_EndDate
            and [property_type] <> "O"
            and [price] >= p_MinPrice
    ),

    AddedYear = Table.AddColumn(Comparable, "year", each Date.Year([transfer_date]), Int64.Type),

    // Inside each group, _ is the table of that year's sales
    Grouped = Table.Group(
        AddedYear,
        {"year"},
        {
            {"sales_a",    each Table.RowCount(Table.SelectRows(_, each [ppd_category] = "A")), Int64.Type},
            {"sales_a_b",  each Table.RowCount(_), Int64.Type},
            {"median_a",   each List.Median(Table.SelectRows(_, each [ppd_category] = "A")[price]), type number},
            {"median_a_b", each List.Median([price]), type number}
        }
    ),

    AddedDiff = Table.AddColumn(
        Grouped,
        "median_diff_pct",
        each [median_a_b] / [median_a] - 1,
        type number
    ),

    Sorted = Table.Sort(AddedDiff, {{"year", Order.Ascending}})
in
    Sorted
