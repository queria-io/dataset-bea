{# 都市圏のコードは 5 桁で郡と見分けが付かないので、出てくる表で種類を決める #}

select
    geo_fips,
    any_value(geo_name) as name,
    case
        when geo_fips = '00000' then 'country'
        when any_value(geo_name) like '%Portion)' then 'portion'
        when bool_or(table_code like 'MA%') then 'metropolitan area'
        when geo_fips like '9_000' then 'region'
        when geo_fips like '__000' then 'state'
        else 'county'
    end as area_type
from {{ ref('stg_regional_values') }}
group by geo_fips
order by geo_fips
