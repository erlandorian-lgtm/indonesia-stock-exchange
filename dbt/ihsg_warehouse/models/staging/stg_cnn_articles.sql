# one row per cnn articles 

select 
    guid,
    title,
    link,
    pub_date_raw,
    published_utc,
    ingested_at_utc
from {{source('ihsg_pipeline_sources','raw_cnn_articles')}}