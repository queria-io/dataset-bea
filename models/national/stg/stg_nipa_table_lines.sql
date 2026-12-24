{# 表と行は「T10705:4|T11705:6」のように 1 つの列に並んでいる #}

with lines as (
    select
        "%SeriesCode" as series_code,
        "SeriesLabel" as label,
        unnest(string_split("TableId:LineNo", '|')) as table_line
    from {{ ref('raw_nipa_series') }}
)

select
    split_part(l.table_line, ':', 1) as table_id,
    cast(split_part(l.table_line, ':', 2) as integer) as line_number,
    t."TableTitle" as table_title,
    l.series_code,
    l.label
from lines l
left join {{ ref('raw_nipa_tables') }} t on t."TableId" = split_part(l.table_line, ':', 1)
where l.table_line like '%:%'
