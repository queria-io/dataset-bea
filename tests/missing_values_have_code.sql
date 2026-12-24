-- 値がない行には必ず BEA の記号があり、数値の読み取りに失敗した行が紛れ込んでいない
select *
from {{ ref('regional_observations') }}
where value is null and (missing_code is null or missing_code not in ('D', 'NA', 'NM', 'L', 'T'))
