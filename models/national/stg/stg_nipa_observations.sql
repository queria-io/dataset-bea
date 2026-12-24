{# 時期の書き方は 2025、2025Q3、2025M11 の 3 つ #}

select
    "%SeriesCode" as series_code,
    case when "Period" like '%Q%' then 'quarterly' when "Period" like '%M%' then 'monthly' else 'annual' end as frequency,
    make_date(
        cast("Period"[1:4] as integer),
        case
            when "Period" like '%Q%' then cast("Period"[6:] as integer) * 3 - 2
            when "Period" like '%M%' then cast("Period"[6:] as integer)
            else 1
        end,
        1
    ) as period_start,
    cast(replace("Value", ',', '') as double) as value
from {{ ref('raw_nipa_values') }}
