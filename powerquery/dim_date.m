// dim_date
// Calendar table: one row per day, full calendar years around the analysis period.
// Full years are needed for DAX time intelligence (YoY, same period last year).
// is_in_period marks the days inside p_StartDate..p_EndDate (data ends Jul 2026).
// Load: Data Model, then Mark as Date Table in Power Pivot

let
    StartDate = Date.StartOfYear(p_StartDate),
    EndDate = Date.EndOfYear(p_EndDate),
    DayCount = Duration.Days(EndDate - StartDate) + 1,

    Dates = List.Dates(StartDate, DayCount, #duration(1, 0, 0, 0)),
    AsTable = Table.FromList(Dates, Splitter.SplitByNothing(), {"date"}),
    Typed = Table.TransformColumnTypes(AsTable, {{"date", type date}}),

    AddedYear = Table.AddColumn(Typed, "year", each Date.Year([date]), Int64.Type),
    AddedQuarter = Table.AddColumn(AddedYear, "quarter", each "Q" & Text.From(Date.QuarterOfYear([date])), type text),
    AddedMonthNum = Table.AddColumn(AddedQuarter, "month_num", each Date.Month([date]), Int64.Type),
    AddedMonthName = Table.AddColumn(AddedMonthNum, "month_name", each Date.ToText([date], "MMM", "en-GB"), type text),
    AddedMonthStart = Table.AddColumn(AddedMonthName, "month_start", each Date.StartOfMonth([date]), type date),
    AddedYearMonth = Table.AddColumn(AddedMonthStart, "year_month", each Date.ToText([date], "MMM yyyy", "en-GB"), type text),
    AddedInPeriod = Table.AddColumn(
        AddedYearMonth,
        "is_in_period",
        each [date] >= p_StartDate and [date] <= p_EndDate,
        type logical
    )
in
    AddedInPeriod
