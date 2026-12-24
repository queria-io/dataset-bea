-- 1 行が 1 系列（または 1 つの統計表の 1 項目の 1 地域）の 1 時期
select series_code as key, frequency, period_start, count(*) as n
from {{ ref('nipa_observations') }}
group by all
having count(*) > 1
union all
select concat_ws('/', table_code, line_code, geo_fips), frequency, period_start, count(*)
from {{ ref('regional_observations') }}
group by all
having count(*) > 1
