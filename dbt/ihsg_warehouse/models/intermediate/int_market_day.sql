# one trading day 

with ihsg as (
    select 
        trade_date, open, high, low, close,
        volume, ingested_at_utc, 
        LAG(close) OVER(ORDER BY trade_date) AS previous_close
    from {{ref('stg_ihsg_daily')}}
),

bi_jisdor as (
    select * 
    from {{ref('stg_bi_jisdor')}}
    where currency = 'USD'
)

select 
    i.trade_date, i.open, i.high, i.low,
    i.close, i.volume, bj.buy_rate, bj.sell_rate,
    i.previous_close,
    SAFE_DIVIDE(i.close - i.previous_close, i.previous_close) as daily_return,
    ROW_NUMBER() over(order by i.trade_date) as trading_day_index,
    i.ingested_at_utc
from ihsg i 
left join bi_jisdor bj on i.trade_date = bj.rate_date 
