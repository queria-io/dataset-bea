-- 値のコードは一覧に必ずある
select distinct series_code as code from {{ ref('nipa_observations') }}
where series_code not in (select series_code from {{ ref('nipa_series') }})
union all
select distinct table_code || '/' || line_code from {{ ref('regional_observations') }}
where (table_code, line_code) not in (select (table_code, line_code) from {{ ref('regional_lines') }})
