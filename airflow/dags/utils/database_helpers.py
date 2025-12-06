
def get_db_connection():
    """Establish database connection."""
    try:
        conn = psycopg2.connect(
            dbname='pokenetwork',
            user='airflow',
            password='airflow',
            host='postgres',
            port='5432'
        )
        return conn
    except Exception as e:
        logger.error(f"Database connection failed: {e}")
        raise

def load_social_data():
    """Load processed social data into analytics tables."""