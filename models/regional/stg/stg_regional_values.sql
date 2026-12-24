{# コードは空白と引用符が付いたまま入っている。名前と説明の末尾の * と「1/」は脚注の印なので除く #}

select
    trim("TableName") as table_code,
    cast(trim("LineCode") as integer) as line_code,
    trim("GeoFIPS", ' "') as geo_fips,
    rtrim("GeoName", ' *') as geo_name,
    regexp_replace(trim("Description"), '(\s+\d+/,?)+$', '') as description,
    nullif(trim("IndustryClassification"), '...') as industry_code,
    trim("Unit") as unit,
    case when period like '%Q%' then 'quarterly' else 'annual' end as frequency,
    make_date(
        cast(period[1:4] as integer),
        case when period like '%Q%' then cast(period[7:] as integer) * 3 - 2 else 1 end,
        1
    ) as period_start,
    try_cast(value as double) as value,
    case when try_cast(value as double) is null then trim(value, '()') end as missing_code
from {{ ref('raw_regional_values') }}
