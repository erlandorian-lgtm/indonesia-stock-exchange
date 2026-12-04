with event_day0 as (
    select *
    from {{ref('int_event_day0')}}
), 

market_day as (
    select *
    from {{ref('int_market_day')}}
),

event_recovery as (
    select ed.event_id,
        MIN(imd.trade_date) as recovery_date
    from event_day0 ed 
    join market_day md on md.trade_date = ed.day0_date
    join market_day imd on imd.trading_day_index > md.trading_day_index
    where md.close < md.previous_close
        and imd.close >= md.previous_close
    group by ed.event_id
),

market_events as (
    select * 
    from {{ref('market_events')}}
)

select ed.event_id, 
    ed.event_name, 
    ed.day0_date,
    md.previous_close as pre_event_close, 
    md.close as close_d0, 
    md1.close as close_d1,
    md5.close as close_d5,
    md20.close as close_d20,
    SAFE_DIVIDE(md.close - md.previous_close, md.previous_close
        ) * 100 as cum_return_d0_pct,
     SAFE_DIVIDE(md1.close - md.previous_close, md.previous_close
        ) * 100 as cum_return_d1_pct,
    SAFE_DIVIDE(md5.close - md.previous_close, md.previous_close
        ) * 100 as cum_return_d5_pct,
    SAFE_DIVIDE(md20.close - md.previous_close, md.previous_close
        ) * 100 as cum_return_d20_pct,
    CASE
        WHEN md.close < md.previous_close
        THEN SAFE_DIVIDE(
            md5.close - md.close,
            md.previous_close - md.close
        ) * 100
        ELSE NULL
    END AS recovery_pct_d5,
    CASE
        WHEN md.close < md.previous_close
        THEN SAFE_DIVIDE(
            md20.close - md.close,
            md.previous_close - md.close
        ) * 100
        ELSE NULL
    END AS recovery_pct_d20,
    er.recovery_date,
    CASE
        WHEN md.close < md.previous_close
        THEN mdr.trading_day_index - md.trading_day_index
    END AS recovery_days,
    CASE
        WHEN md.close >= md.previous_close THEN 'no_drop'
        WHEN md.close < md.previous_close
            AND er.recovery_date IS NOT NULL THEN 'recovered'
        WHEN md.close < md.previous_close
            AND er.recovery_date IS NULL THEN 'not_recovered'
    END AS recovery_status,
    me.event_category, 
    me.confidence, 
    me.added_after_move,
    md20.close IS NOT NULL AS has_full_window
from event_day0 ed
inner join market_day md 
    on ed.day0_date = md.trade_date
left join market_events me 
    on ed.event_id = me.event_id
left join market_day md1
    on md1.trading_day_index = md.trading_day_index + 1
left join market_day md5
    on md5.trading_day_index = md.trading_day_index + 5
left join market_day md20
    on md20.trading_day_index = md.trading_day_index + 20
left join event_recovery er 
    on ed.event_id = er.event_id
left join market_day mdr
    on er.recovery_date = mdr.trade_date