// dim_borough
// One row per London borough (33). Maps the HMLR district name to a readable
// name, the ONS code and Inner/Outer London (ONS statistical definition).
// Source: data/reference/dim_borough.csv (kept in the repo, see D-19)
// Load: Data Model

let
    Source = Csv.Document(
        File.Contents(p_RefFolder & "dim_borough.csv"),
        [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]
    ),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    Typed = Table.TransformColumnTypes(
        PromotedHeaders,
        {
            {"district", type text},
            {"borough_name", type text},
            {"ons_code", type text},
            {"inner_outer", type text}
        }
    )
in
    Typed
