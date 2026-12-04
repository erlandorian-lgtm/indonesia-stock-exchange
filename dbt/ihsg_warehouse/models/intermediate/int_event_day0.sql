with int_market_day as (
    select *
    from {{ref('int_market_day')}}
),

market_events as (
    select 
        CASE
            WHEN TIME(DATETIME(announced_at_utc, 'Asia/Jakarta')) > TIME '16:00:00'
                THEN DATE_ADD(DATE(DATETIME(announced_at_utc, 'Asia/Jakarta')),INTERVAL 1 DAY)
            ELSE DATE(DATETIME(announced_at_utc, 'Asia/Jakarta'))
        END AS eligible_date,
        event_name, event_id
    from {{ref('market_events')}}
)

select me.event_id, me.event_name, 
    me.eligible_date, 
    MIN(imd.trade_date) as day0_date
from market_events me
left join int_market_day imd
    on imd.trade_date >= me.eligible_date 
group by me.event_id, me.event_name, me.eligible_date