select * from {{ ref('stg_nipa_table_lines') }} order by table_id, line_number, series_code
