// dim_property_type
// Decodes property_type and groups types into House / Flat (business question Q3).
// Small fixed list, so it is typed directly in M with #table.
// Type O is not included: it is removed during cleaning (D-05).
// Load: Data Model

let
    Source = #table(
        type table [
            property_type = text,
            property_type_name = text,
            property_group = text,
            sort_order = Int64.Type
        ],
        {
            {"D", "Detached",          "House", 1},
            {"S", "Semi-detached",     "House", 2},
            {"T", "Terraced",          "House", 3},
            {"F", "Flat / maisonette", "Flat",  4}
        }
    )
in
    Source
