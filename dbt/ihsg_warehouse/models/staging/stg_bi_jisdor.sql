# One row per currency rate 

select 
    rate_date,
    currency,
    buy_rate,
    sell_rate,
    ingested_at_utc,
    rate_date_raw
from {{source('ihsg_pipeline_sources','raw_bi_jisdor')}}