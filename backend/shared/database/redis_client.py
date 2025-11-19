import redis
import os
import json

class RedisClient:
    def __init__(self):
        self.redis_url = os.getenv("REDIS_URL", "redis://localhost:6379")
        self.client = redis.from_url(self.redis_url, decode_responses=True)
    
    def set_key(self, key: str, value: dict, expire: int = None):
        """Set a key with optional expiration"""
        serialized_value = json.dumps(value)
        if expire:
            self.client.setex(key, expire, serialized_value)
        else:
            self.client.set(key, serialized_value)
    
    def get_key(self, key: str) -> dict:
        """Get a key and deserialize JSON value"""
        value = self.client.get(key)
        if value:
            return json.loads(value)
        return None
    
    def delete_key(self, key: str):
        """Delete a key"""
        self.client.delete(key)
    
    def increment_counter(self, key: str, amount: int = 1) -> int:
        """Increment a counter"""
        return self.client.incr(key, amount)

# Global Redis client instance
redis_client = RedisClient()