from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.dummy import DummyOperator
from airflow.providers.postgres.operators.postgres import PostgresOperator
from datetime import datetime, timedelta
from pokenetwork.utils.database_helpers import generate_analytics_report
from pokenetwork.utils.slack_notifications import send_slack_notification

default_args = {
    'owner': 'pokenetwork',
    'depends_on_past': False,
    'start_date': datetime(2024, 1, 1),
    'email_on_failure': False,
    'email_on_retry': False,
    'retries': 2,
    'retry_delay': timedelta(minutes=5),
    'on_failure_callback': lambda context: send_slack_notification(
        f"Analytics DAG failed: {context.get('exception')}"
    )
}

with DAG(
    'analytics_dag',
    default_args=default_args,
    description='Generate analytics reports and insights',
    schedule_interval='@weekly',
    catchup=False,
    tags=['pokenetwork', 'analytics', 'reporting']
) as dag:

    start = DummyOperator(task_id='start')
    
    social_analytics = PostgresOperator(
        task_id='generate_social_analytics',
        sql="""
        INSERT INTO weekly_social_report (
            week_start, pokemon_id, total_mentions, avg_sentiment, top_platform
        )
        SELECT 
            DATE_TRUNC('week', date) as week_start,
            pokemon_id,
            SUM(mentions) as total_mentions,
            AVG(sentiment_score) as avg_sentiment,
            MODE() WITHIN GROUP (ORDER BY platform) as top_platform
        FROM social_analytics
        WHERE date >= CURRENT_DATE - INTERVAL '7 days'
        GROUP BY DATE_TRUNC('week', date), pokemon_id;
        """
    )
    
    trading_analytics = PostgresOperator(
        task_id='generate_trading_analytics',
        sql="""
        INSERT INTO weekly_trading_report (
            week_start, card_id, avg_weekly_price, total_volume, price_trend
        )
        SELECT 
            DATE_TRUNC('week', date) as week_start,
            card_id,
            AVG(avg_price) as avg_weekly_price,
            SUM(volume) as total_volume,
            CASE 
                WHEN AVG(price_change) > 0.1 THEN 'UP'
                WHEN AVG(price_change) < -0.1 THEN 'DOWN'
                ELSE 'STABLE'
            END as price_trend
        FROM trading_analytics
        WHERE date >= CURRENT_DATE - INTERVAL '7 days'
        GROUP BY DATE_TRUNC('week', date), card_id;
        """
    )
    
    geo_analytics = PostgresOperator(
        task_id='generate_geo_analytics',
        sql="""
        INSERT INTO weekly_geo_report (
            week_start, region, total_appearances, rare_pokemon_count, popular_pokemon
        )
        SELECT 
            DATE_TRUNC('week', date) as week_start,
            region,
            SUM(appearance_rate * 1000) as total_appearances,
            COUNT(CASE WHEN appearance_rate < 0.01 THEN 1 END) as rare_pokemon_count,
            MODE() WITHIN GROUP (ORDER BY pokemon_id) as popular_pokemon
        FROM geo_analytics
        WHERE date >= CURRENT_DATE - INTERVAL '7 days'
        GROUP BY DATE_TRUNC('week', date), region;
        """
    )
    
    generate_report = PythonOperator(
        task_id='generate_analytics_report',
        python_callable=generate_analytics_report
    )
    
    end = DummyOperator(task_id='end')
    
    start >> [social_analytics, trading_analytics, geo_analytics] >> generate_report >> end