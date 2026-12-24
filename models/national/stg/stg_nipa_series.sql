{# 尺度は 10 の何乗かの負の数で書かれている（-6 なら値は百万単位） #}

select
    "%SeriesCode" as series_code,
    "SeriesLabel" as label,
    "MetricName" as metric,
    "CalculationType" as calculation_type,
    cast(pow(10, -cast("DefaultScale" as integer)) as bigint) as unit_multiplier
from {{ ref('raw_nipa_series') }}
