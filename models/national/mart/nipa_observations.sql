select *, 'https://www.bea.gov/itable/national-gdp-and-personal-income' as source_url
from {{ ref('stg_nipa_observations') }}
order by series_code, frequency, period_start
