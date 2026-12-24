-- 州の名目 GDP の合計は、州をまとめた 8 地域の合計と丸めの差の範囲で合う。
-- 全国の値は、国外の軍などの連邦政府の活動を含むので州の合計より大きい
select
    o.period_start,
    sum(o.value) filter (a.area_type = 'state') as states,
    sum(o.value) filter (a.area_type = 'region') as regions,
    max(o.value) filter (a.area_type = 'country') as country
from {{ ref('regional_observations') }} o
join {{ ref('regional_areas') }} a using (geo_fips)
where o.table_code = 'SAGDP1' and o.line_code = 3
group by o.period_start
having states is null or regions is null or abs(states / regions - 1) > 0.00001 or states > country
