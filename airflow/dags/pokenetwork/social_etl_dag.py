from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.dummy import DummyOperator
from airflow.providers.postgres.operators.postgres import PostgresOperator
from datetime import datetime, timedelta
from pokenetwork.utils.api_helpers import fetch_social_data
from pokenetwork.utils.database_helpers import load_social_data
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
        f"Social ETL DAG failed: {context.get('exception')}"
    )
}

with DAG(
    'social_etl_dag',
    default_args=default_args,
    description='ETL pipeline for social media Pokemon data',
    schedule_interval='@daily',
    catchup=False,
    tags=['pokenetwork', 'social', 'etl']
) as dag:

    start = DummyOperator(task_id='start')
    
    extract_social_data = PythonOperator(
        task_id='extract_social_data',
        python_callable=fetch_social_data,
        op_kwargs={'platform': 'twitter'}
    )
    
    transform_social_data = PostgresOperator(
        task_id='transform_social_data',
        sql="""
        INSERT INTO social_analytics (
            pokemon_id, platform, mentions, sentiment_score, engagement_rate, date
        )
        SELECT 
            pokemon_id,
            platform,
            COUNT(*) as mentions,
            AVG(sentiment_score) as sentiment_score,
            AVG(engagement_rate) as engagement_rate,
            CURRENT_DATE as date
        FROM raw_social_data
        WHERE date = CURRENT_DATE
        GROUP BY pokemon_id, platform;
        """
    )
    
    load_social_analytics = PythonOperator(
        task_id='load_social_analytics',
        python_callable=load_social_data
    )
    
    end = DummyOperator(task_id='end')
    
    start >> extract_social_data >> transform_social_data >> load_social_analytics >> end