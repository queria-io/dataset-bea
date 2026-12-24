select * from {{ ref('stg_nipa_series') }} order by series_code
