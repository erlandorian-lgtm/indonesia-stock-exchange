select 
    guid,
    title,
    link,
    DATE(published_utc, 'Asia/Jakarta') as published_date
from {{ref('stg_cnn_articles')}}