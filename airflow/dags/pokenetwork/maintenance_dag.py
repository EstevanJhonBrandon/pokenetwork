from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.dummy import DummyOperator
from airflow.providers.postgres.operators.postgres import PostgresOperator
from datetime import datetime, timedelta
from pokenetwork.utils.database_helpers import cleanup_old_data, optimize_tables
from pokenetwork.utils.slack_notifications import send_slack_notification

default_args = {
    'owner': 'pokenetwork',
    'depends_on_past': False,
    'start_date': datetime(2024, 1, 1),
    'email_on_failure': False,
    'email_on_retry': False,
    'retries': 1,
    'retry_delay': timedelta(minutes=10),
    'on_failure_callback': lambda context: send_slack_notification(
        f"Maintenance DAG failed: {context.get('exception')}"
    )
}

with DAG(
    'maintenance_dag',
    default_args=default_args,
    description='Database maintenance and cleanup tasks',
    schedule_interval='@monthly',
    catchup=False,
    tags=['pokenetwork', 'maintenance', 'cleanup']
) as dag:

    start = DummyOperator(task_id='start')
    
    cleanup_raw_data = PythonOperator(
        task_id='cleanup_old_raw_data',
        python_callable=cleanup_old_data,
        op_kwargs={'table': 'raw_social_data', 'days_to_keep': 90}
    )
    
    cleanup_analytics_data = PythonOperator(
        task_id='cleanup_old_analytics_data',
        python_callable=cleanup_old_data,
        op_kwargs={'table': 'social_analytics', 'days_to_keep': 365}
    )
    
    optimize_database = PythonOperator(
        task_id='optimize_database_tables',
        python_callable=optimize_tables
    )
    
    update_statistics = PostgresOperator(
        task_id='update_database_statistics',
        sql='ANALYZE;'
    )
    
    notify_completion = PythonOperator(
        task_id='notify_maintenance_completion',
        python_callable=lambda: send_slack_notification("Monthly maintenance completed successfully")
    )
    
    end = DummyOperator(task_id='end')
    
    start >> [cleanup_raw_data, cleanup_analytics_data] >> optimize_database >> update_statistics >> notify_completion >> end