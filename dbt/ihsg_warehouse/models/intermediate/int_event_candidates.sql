select
    a.guid,
    a.title,
    a.link,
    k.category,
    STRING_AGG(
        DISTINCT k.pattern,
        ', ' ORDER BY k.pattern
    ) AS matched_pattern,
    a.published_utc
from {{ ref('stg_cnn_articles') }} a
inner join {{ ref('keyword_map') }} k
    on REGEXP_CONTAINS(LOWER(a.title), k.pattern)
group by a.guid, a.title, a.link, k.category, a.published_utc