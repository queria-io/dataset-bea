select table_code, line_code, description, industry_code, unit
from {{ ref('stg_regional_values') }}
group by all
order by table_code, line_code
