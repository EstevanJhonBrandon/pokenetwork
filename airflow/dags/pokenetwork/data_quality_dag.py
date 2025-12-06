from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.dummy import DummyOperator
from datetime import datetime, timedelta
from pokenetwork.utils.data_quality_checks import (
    check_data_completeness,
    check_data_freshness,
    check_data_consistency,
    run_data_validation
)
from pokenetwork.utils.slack_notifications import send_slack_notification

default_args = {
    'owner': 'pokenetwork',
    'depends_on_past': False,
    'start_date': datetime(2025, 1, 1),
    'email_on_failure': False,
    'email_on_retry': False,
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
    'on_failure_callback': lambda context: send_slack_notification(
        f"Data Quality DAG failed: {context.get('exception')}"
    )
}

with DAG(
    'data_quality_dag',
    default_args=default_args,
    description='Data quality checks for PokeNetwork data',
    schedule_interval='@daily',
    catchup=False,
    tags=['pokenetwork', 'data-quality', 'monitoring']
) as dag:

    start = DummyOperator(task_id='start')
    
    completeness_check = PythonOperator(
        task_id='check_data_completeness',
        python_callable=check_data_completeness,
        op_kwargs={'tables': ['social_analytics', 'trading_analytics', 'geo_analytics']}
    )
    
    freshness_check = PythonOperator(
        task_id='check_data_freshness',
        python_callable=check_data_freshness,
        op_kwargs={'max_age_hours': 24}
    )
    
    consistency_check = PythonOperator(
        task_id='check_data_consistency',
        python_callable=check_data_consistency
    )
    
    data_validation = PythonOperator(
        task_id='run_data_validation',
        python_callable=run_data_validation
    )
    
    quality_report = DummyOperator(task_id='generate_quality_report')
    
    start >> [completeness_check, freshness_check, consistency_check] >> data_validation >> quality_report