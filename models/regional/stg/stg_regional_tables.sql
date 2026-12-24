select
    table_code,
    regexp_replace(title, '\s+\d+\.$', '') as title,
    strptime(regexp_extract(updated, 'Last updated: +(\w+ +\d+, \d{4})', 1), '%B %d, %Y')::date as last_updated_on,
    'https://apps.bea.gov/regional/zip/' || zip_name || '.zip' as source_url
from {{ ref('raw_regional_tables') }}
