// dim_new_build
// Decodes is_new_build (Y / N).
// Load: Data Model

let
    Source = #table(
        type table [is_new_build = text, new_build_name = text],
        {
            {"Y", "New build"},
            {"N", "Established"}
        }
    )
in
    Source
