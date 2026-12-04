with market_day as (
    select *
    from {{ ref('int_market_day') }}
),

market_volatility as (
    select
        *,
        STDDEV_SAMP(daily_return) OVER (
            ORDER BY trading_day_index
            ROWS BETWEEN 60 PRECEDING AND 1 PRECEDING
        ) AS rolling_stddev_60d
    from market_day
)

select
    *,
    SAFE_DIVIDE(
        daily_return,
        rolling_stddev_60d
    ) AS daily_return_zscore

from market_volatility