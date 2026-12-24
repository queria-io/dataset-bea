-- 地域経済勘定の全国の名目 GDP は、国民所得・生産勘定の値と同じ
select r.period_start, r.value as regional, n.value as national
from {{ ref('regional_observations') }} r
left join {{ ref('nipa_observations') }} n
    on n.series_code = 'A191RC' and n.frequency = 'annual' and n.period_start = r.period_start
where r.table_code = 'SAGDP1' and r.line_code = 3 and r.geo_fips = '00000'
    and r.value is distinct from n.value
