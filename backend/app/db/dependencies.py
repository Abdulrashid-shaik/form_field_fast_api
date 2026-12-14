from mysql.connector import MySQLConnection

from app.db.connection import get_db_connection

def get_db():
    connection = get_db_connection()
    
    if connection is None:
        raise RuntimeError("database connection failed")
    
    try:
        yield connection

    finally:
        connection.close()
        
    