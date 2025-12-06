from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.dummy import DummyOperator
from airflow.providers.postgres.operators.postgres import PostgresOperator
from datetime import datetime, timedelta
from pokenetwork.utils.api_helpers import fetch_geo_data
from pokenetwork.utils.database_helpers import load_geo_data
from pokenetwork.utils.slack_notifications import send_slack_notification

default_args = {
    'owner': 'pokenetwork',
    'depends_on_past': False,
    'start_date': datetime(2025, 1, 1),
    'email_on_failure': False,
    'email_on_retry': False,
    'retries': 2,
    'retry_delay': timedelta(minutes=5),
    'on_failure_callback': lambda context: send_slack_notification(
        f"Geo ETL DAG failed: {context.get('exception')}"
    )
}

with DAG(
    'geo_etl_dag',
    default_args=default_args,
    description='ETL pipeline for Pokemon geographic distribution data',
    schedule_interval='@daily',
    catchup=False,
    tags=['pokenetwork', 'geo', 'etl']
) as dag:

    start = DummyOperator(task_id='start')
    
    extract_geo_data = PythonOperator(
        task_id='extract_geo_data',
        python_callable=fetch_geo_data,
        op_kwargs={'source': 'pokemon_go'}
    )
    
    transform_geo_data = PostgresOperator(
        task_id='transform_geo_data',
        sql="""
        INSERT INTO geo_analytics (
            pokemon_id, region, appearance_rate, weather_boost, time_of_day, date
        )
        SELECT 
            pokemon_id,
            region,
            COUNT(*) / (SELECT COUNT(*) FROM raw_geo_data WHERE date = CURRENT_DATE) as appearance_rate,
            MODE() WITHIN GROUP (ORDER BY weather_condition) as weather_boost,
            MODE() WITHIN GROUP (ORDER BY time_of_day) as time_of_day,
            CURRENT_DATE as date
        FROM raw_geo_data
        WHERE date = CURRENT_DATE
        GROUP BY pokemon_id, region;
        """
    )
    
    load_geo_analytics = PythonOperator(
        task_id='load_geo_analytics',
        python_callable=load_geo_data
    )
    
    end = DummyOperator(task_id='end')
    
    start >> extract_geo_data >> transform_geo_data >> load_geo_analytics >> end