from fastapi import FastAPI,Depends
from app.db.dependencies import get_db
app = FastAPI(title= "Form and Field API", 
              description="Backend api for the form and field commerce application",
              version= "1.0.0"
              )

@app.get("/")
def root():
    return {
        "message": "welcome to form and field API"
    }
    
@app.get("/health")
def health():
    return {
        "status":"healthy"
    }
    
@app.get('/db-test')
def test_database(db = Depends(get_db)):
    cursor = db.cursor()
    
    try:
        cursor.execute("select version()")
        version = cursor.fetchone()
        
        return {
            "status": "connected",
            "mysql_version":version[0]
        }
    finally:
        cursor.close()
