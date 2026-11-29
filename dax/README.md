# DAX

All measures of the Data Model, as plain text: [measures.dax](measures.dax).
The source of truth is the workbook (Power Pivot > Measures). When a measure changes, this file is updated in the same commit.

## Data model (star schema)

```
                 dim_date
                    │ date
                    │
dim_borough ──── fact_sales ──── dim_property_type
  district          │  │            property_type
                    │  │
       dim_tenure ──┘  └── dim_new_build
         tenure              is_new_build
```

All relationships are many-to-one (many sales, one dimension row), filtering from the dimension to the fact table.
Key columns in `fact_sales` are hidden from client tools, so pivots use the readable columns from the dimensions.

## Conventions

- Measures are explicit (written in DAX), never implicit (dragging a numeric column into Values).
- Measure names are in plain English with spaces: `Sales Count`, `Median Price`.
- Check measures return 0 when everything is fine.
