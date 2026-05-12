import os
from flask import Flask, jsonify, render_template, request
import psycopg2
from psycopg2.extras import RealDictCursor

app = Flask(__name__)

def get_db_connection():
    conn = psycopg2.connect(
        host=os.environ.get('DB_HOST', 'db'),
        port=os.environ.get('DB_PORT', 5432),
        dbname=os.environ.get('DB_NAME', 'weather_station'),
        user=os.environ.get('DB_USER', 'admin'),
        password=os.environ.get('DB_PASSWORD', 'secret123')
    )
    return conn

@app.route('/')
def index():
    return render_template('index.html')

@app.route('/api/tables')
def list_tables():
    conn = get_db_connection()
    cur = conn.cursor()
    cur.execute("""
        SELECT table_name
        FROM information_schema.tables
        WHERE table_schema = 'public'
        ORDER BY table_name
    """)
    tables = [row[0] for row in cur.fetchall()]
    cur.close()
    conn.close()
    return jsonify(tables)

@app.route('/api/table/<table_name>')
def table_data(table_name):
    table_name = table_name.strip().lower()
    if not table_name.isidentifier():
        return jsonify({"error": "Invalid table name"}), 400
    
    conn = get_db_connection()
    cur = conn.cursor(cursor_factory=RealDictCursor)
    try:

        cur.execute(f"""
            SELECT column_name
            FROM information_schema.columns
            WHERE table_schema = 'public' AND table_name = %s
            ORDER BY ordinal_position
        """, (table_name,))
        columns = [row['column_name'] for row in cur.fetchall()]
        
        cur.execute(f'SELECT * FROM "{table_name}" LIMIT 200')
        rows = cur.fetchall()
        
        return jsonify({
            "columns": columns,
            "data": rows
        })
    except Exception as e:
        return jsonify({"error": str(e)}), 500
    finally:
        cur.close()
        conn.close()

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)