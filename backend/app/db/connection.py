
import sys
from pathlib import Path

# Add backend root to Python's import path
BACKEND_DIR = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(BACKEND_DIR))
import mysql.connector
from mysql.connector import Error
from app.core.config import settings


def get_db_connection():
    try:
        connection = mysql.connector.connect(
            host=settings.DB_HOST,
            port=settings.DB_PORT,
            user=settings.DB_USER,
            password=settings.DB_PASSWORD,
            database=settings.DB_NAME,
        )

        if connection.is_connected():
            print("MySQL connected successfully!")

        return connection
    except Error as error:
        print(f"MySQL connection failed: {error}")
        return None
    
