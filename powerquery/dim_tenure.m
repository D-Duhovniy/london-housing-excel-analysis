// dim_tenure
// Decodes tenure (F / L).
// Load: Data Model

let
    Source = #table(
        type table [tenure = text, tenure_name = text],
        {
            {"F", "Freehold"},
            {"L", "Leasehold"}
        }
    )
in
    Source
