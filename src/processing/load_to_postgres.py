import json
import os
import psycopg
from datetime import timezone, datetime
from pathlib import Path

def load_json(path):
    with open(path,"r", encoding="utf-8") as file:
        return json.load(file)

def main():
    conn = psycopg.connect(
        host="db",
        port=5432,
        dbname=os.environ["POSTGRES_DB"],
        user=os.environ["POSTGRES_USER"],
        password=os.environ["POSTGRES_PASSWORD"]
    )

    try:
        with conn.cursor() as cur:

            # Load IHSG 
            ihsg_records = load_json("data/processed/ihsg_processed.json")

            cur.executemany(
                """
                INSERT INTO ihsg_daily (
                    trade_date, trade_date_raw, open, high, low, close,  
                    volume, ingested_at_utc
                )
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
                ON CONFLICT (trade_date) DO 
                UPDATE SET 
                    trade_date_raw = EXCLUDED.trade_date_raw
                """,
                [
                    (
                        r["trade_date"], r["trade_date_raw"], r["Open"], r["High"],
                        r["Low"], r["Close"], r["Volume"],
                        r["ingested_at_utc"]
                    )
                    for r in ihsg_records
                ]
            )
            print(f"IHSG records processed: {len(ihsg_records)}")

            # Load BI Jisdor
            bi_records = load_json("data/processed/bi_processed.json")

            cur.executemany(
                """
                INSERT INTO bi_jisdor (
                    rate_date, rate_date_raw, currency, buy_rate, sell_rate,
                    ingested_at_utc
                )
                VALUES (%s, %s, %s, %s, %s, %s)
                ON CONFLICT (rate_date, currency) 
                DO UPDATE SET 
                    rate_date_raw = EXCLUDED.rate_date_raw
                """, 
                [
                    (
                        r["rate_date"], r["rate_date_raw"], r["Mata Uang"], r["Nilai Beli"],
                        r["Nilai Jual"], r["ingested_at_utc"]
                    )
                    for r in bi_records
                ]
            )
            print(f"BI records processed: {len(bi_records)}")

            # Load CNN articles
            cnn_records = load_json("data/processed/cnn_articles.json")

            cur.executemany(
                """
                INSERT INTO cnn_articles (
                guid, title, link, pub_date_raw, published_utc,
                ingested_at_utc
                )
                VALUES (%s, %s, %s, %s, %s, %s)
                ON CONFLICT (guid) 
                DO UPDATE SET 
                    pub_date_raw = EXCLUDED.pub_date_raw,
                    published_utc = EXCLUDED.published_utc
                """,
                [
                    (r["guid"], r["title"], r["link"],
                     r["pub_date_raw"], 
                     r["published_utc"],
                     r.get("ingested_at_utc") or datetime.now(timezone.utc)
                    )
                    for r in cnn_records
                ]
            )
            print(f"CNN records processed: {len(cnn_records)}")

        conn.commit()
        print("All data loaded successfully.")

    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()

if __name__ == "__main__":
    main()

