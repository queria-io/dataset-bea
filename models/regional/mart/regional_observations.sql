{# 値。表・行・地域に絞り込んで読むことが多いので、その順に並べる #}

select
    v.table_code,
    v.line_code,
    v.geo_fips,
    v.frequency,
    v.period_start,
    v.value,
    v.missing_code,
    t.source_url
from {{ ref('stg_regional_values') }} v
join {{ ref('stg_regional_tables') }} t using (table_code)
order by v.table_code, v.line_code, v.geo_fips, v.period_start
