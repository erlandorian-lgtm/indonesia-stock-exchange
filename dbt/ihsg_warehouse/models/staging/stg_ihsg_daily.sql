# one row per trading 

select 
    trade_date,
    open,
    high,
    low,
    close,
    volume,
    ingested_at_utc,
    trade_date_raw
from {{source('ihsg_pipeline_sources','raw_ihsg_daily')}}