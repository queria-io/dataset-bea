select * from {{ ref('stg_regional_tables') }} order by table_code
