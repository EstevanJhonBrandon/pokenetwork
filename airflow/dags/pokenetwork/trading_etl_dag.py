from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.dummy import DummyOperator
from airflow.providers.postgres.operators.postgres import PostgresOperator
from datetime import datetime, timedelta
from pokenetwork.utils.api_helpers import fetch_trading_data
from pokenetwork.utils.database_helpers import load_trading_data
from pokenetwork.utils.slack_notifications import send_slack_notification

default_args = {
    'owner': 'pokenetwork',
    'depends_on_past': False,
    'start_date': datetime(2025, 1, 1),
    'email_on_failure': False,
    'email_on_retry': False,
    'retries': 3,
    'retry_delay': timedelta(minutes=10),
    'on_failure_callback': lambda context: send_slack_notification(
        f"Trading ETL DAG failed: {context.get('exception')}"
    )
}

with DAG(
    'trading_etl_dag',
    default_args=default_args,
    description='ETL pipeline for Pokemon trading card market data',
    schedule_interval='@hourly',
    catchup=False,
    tags=['pokenetwork', 'trading', 'etl']
) as dag:

    start = DummyOperator(task_id='start')
    
    extract_trading_data = PythonOperator(
        task_id='extract_trading_data',
        python_callable=fetch_trading_data,
        op_kwargs={'market': 'tcgplayer'}
    )
    
    transform_trading_data = PostgresOperator(
        task_id='transform_trading_data',
        sql="""
        INSERT INTO trading_analytics (
            card_id, market, avg_price, volume, price_change, date
        )
        SELECT 
            card_id,
            market,
            AVG(price) as avg_price,
            SUM(quantity) as volume,
            (AVG(price) - LAG(AVG(price)) OVER (PARTITION BY card_id ORDER BY date)) / 
            LAG(AVG(price)) OVER (PARTITION BY card_id ORDER BY date) as price_change,
            CURRENT_DATE as date
        FROM raw_trading_data
        WHERE date = CURRENT_DATE
        GROUP BY card_id, market, date;
        """
    )
    
    load_trading_analytics = PythonOperator(
        task_id='load_trading_analytics',
        python_callable=load_trading_data
    )
    
    end = DummyOperator(task_id='end')
    
    start >> extract_trading_data >> transform_trading_data >> load_trading_analytics >> end