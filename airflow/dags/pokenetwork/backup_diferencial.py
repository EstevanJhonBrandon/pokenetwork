# dags/ponetwork/backup_differential.py
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.bash import BashOperator
from airflow.operators.dummy import DummyOperator
from datetime import datetime, timedelta
from pokenetwork.utils.database_helpers import backup_database
from pokenetwork.utils.slack_notifications import send_slack_notification

BASE_PATH = "/usr/local/airflow/pokenetwork/backups/diff"

default_args = {
    'owner': 'pokenetwork',
    'start_date': datetime(2025, 1, 1),
    'retries': 1,
    'retry_delay': timedelta(minutes=10),
    'on_failure_callback': lambda context: send_slack_notification(
        f"DIFF backup failed: {context.get('exception')}"
    )
}

with DAG(
    'backup_differential',
    default_args=default_args,
    schedule_interval='0 2 * * 1-6',  # lunes-sabado 2AM
    catchup=False,
    tags=['pokenetwork', 'backup']
) as dag:

    start = DummyOperator(task_id='start')

    diff_backup = PythonOperator(
        task_id='run_diff_backup',
        python_callable=lambda: backup_database(
            mode="differential",
            output_path=f"{BASE_PATH}/{datetime.now().strftime('%Y-%m-%d')}"
        )
    )

    cleanup = BashOperator(
        task_id='cleanup_old_backups',
        bash_command=f'find {BASE_PATH} -type f -mtime +30 -delete'
    )

    verify = BashOperator(
        task_id='verify_backup',
        bash_command=f'test -f {BASE_PATH}/{datetime.now().strftime("%Y-%m-%d")}/diff-$(date +%Y%m%d).sql'
    )

    notify = PythonOperator(
        task_id='notify_success',
        python_callable=lambda: send_slack_notification("DIFF backup OK")
    )

    end = DummyOperator(task_id='end')

    start >> diff_backup >> cleanup >> verify >> notify >> end