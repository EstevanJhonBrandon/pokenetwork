from airflow.sensors.base import BaseSensorOperator
from airflow.utils.decorators import apply_defaults
import requests
import logging

logger = logging.getLogger(__name__)

class ApiHealthSensor(BaseSensorOperator):
    """Sensor to check API health before running ETL processes."""
    
    @apply_defaults
    def __init__(self, api_endpoint, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.api_endpoint = api_endpoint

    def poke(self, context):
        try:
            response = requests.get(f"{self.api_endpoint}/health", timeout=10)
            if response.status_code == 200:
                logger.info(f"API {self.api_endpoint} is healthy")
                return True
            else:
                logger.warning(f"API {self.api_endpoint} returned status {response.status_code}")
                return False
        except Exception as e:
            logger.warning(f"API {self.api_endpoint} health check failed: {e}")
            return False

class SocialApiSensor(ApiHealthSensor):
    """Sensor for social media API health."""
    
    @apply_defaults
    def __init__(self, *args, **kwargs):
        super().__init__(api_endpoint="https://api.social.com", *args, **kwargs)

class TradingApiSensor(ApiHealthSensor):
    """Sensor for trading API health."""
    
    @apply_defaults
    def __init__(self, *args, **kwargs):
        super().__init__(api_endpoint="https://api.tcgplayer.com", *args, **kwargs)