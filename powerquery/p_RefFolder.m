// p_RefFolder
// Folder with small reference files that ARE stored in the repo (data/reference).
// Built from p_RawFolder: <repo>\data\raw\ -> <repo>\data\reference\
// Load: Connection only

let
    Source = Text.Replace(p_RawFolder, "\data\raw\", "\data\reference\")
in
    Source
