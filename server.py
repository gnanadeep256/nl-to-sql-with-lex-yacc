import subprocess
import sqlite3
import os
from flask import Flask, request, jsonify, render_template, send_from_directory
from flask_cors import CORS

# --- Configuration ---
COMPILER_EXECUTABLE = "nl2sql.exe"
DATABASE_NAME = "project.db"
# ---------------------

app = Flask(__name__)
# Allow requests from the file:// protocol and our server
CORS(app, resources={r"/*": {"origins": ["null", "http://127.0.0.1:5000"]}})

def setup_database():
    """Creates a database and a sample 'students' table if they don't exist."""
    conn = sqlite3.connect(DATABASE_NAME)
    cursor = conn.cursor()
    try:
        # Create a default table for initial testing
        cursor.execute("""
        CREATE TABLE IF NOT EXISTS students (
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            age INTEGER,
            marks INTEGER
        );
        """)
        cursor.execute("SELECT COUNT(*) FROM students")
        if cursor.fetchone()[0] == 0:
            cursor.execute("INSERT INTO students (name, age, marks) VALUES ('Alice', 20, 85)")
            cursor.execute("INSERT INTO students (name, age, marks) VALUES ('Bob', 22, 90)")
            conn.commit()
    except Exception as e:
        print(f"Error setting up database: {e}")
    finally:
        conn.close()

def run_compiler(nl_query):
    """
    Runs the C compiler subprocess and returns the SQL string or an error.
    """
    executable_path = f".\\{COMPILER_EXECUTABLE}" # Use .\\ for Windows
    if not os.path.exists(executable_path):
        executable_path = COMPILER_EXECUTABLE # Fallback for non-Windows or PATH
        if not os.path.exists(executable_path):
            try:
                # Last attempt: check if it's in the PATH
                subprocess.run([COMPILER_EXECUTABLE, "-v"], capture_output=True) 
            except (subprocess.CalledProcessError, FileNotFoundError):
                 return None, f"Error: '{COMPILER_EXECUTABLE}' not found. Please run 'make' to compile."


    try:
        process = subprocess.Popen(
            [executable_path],
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            encoding='utf-8'
        )
        stdout, stderr = process.communicate(input=nl_query + "\n")
        
        if stderr:
            return None, f"Compiler Syntax Error:\n{stderr.strip()}"
        
        return stdout.strip(), None # Return SQL string
    except Exception as e:
        return None, f"Subprocess Error: {e}"

def execute_sql(sql_query):
    """
    Executes the generated SQL on the database and returns the results.
    """
    if not sql_query:
        return {"error": "Empty SQL query generated."}

    try:
        conn = sqlite3.connect(DATABASE_NAME)
        cursor = conn.cursor()
        
        cursor.execute(sql_query)
        
        response = {"sql": sql_query} # Start building the response
        
        # Check if it was a SELECT query
        if sql_query.lstrip().upper().startswith("SELECT"):
            rows = cursor.fetchall()
            if not rows:
                response["message"] = "Query executed, but no results found."
                response["headers"] = []
                response["rows"] = []
            else:
                # Get column headers
                response["headers"] = [desc[0] for desc in cursor.description]
                response["rows"] = rows
        else:
            # It was an INSERT, DELETE, CREATE, etc.
            conn.commit()
            response["message"] = "Command executed successfully."
            response["headers"] = []
            response["rows"] = []
            
        return response

    except sqlite3.Error as e:
        return {"sql": sql_query, "error": f"Database Error: {e}"}
    except Exception as e:
        return {"sql": sql_query, "error": f"An unexpected error occurred: {e}"}
    finally:
        if conn:
            conn.close()

@app.route('/')
def index():
    """Serves the main HTML file."""
    return send_from_directory('.', 'nl2sql-ui.html')

@app.route('/convert', methods=['POST'])
def handle_convert():
    """
    API Endpoint
    1. Gets NL query from request.
    2. Runs C compiler to get SQL.
    3. Runs SQL on database.
    4. Returns full results as JSON.
    """
    try:
        data = request.json
        nl_query = data.get('query')
        if not nl_query:
            return jsonify({"error": "No query provided."}), 400

        # Step 1: Run C compiler
        sql_query, compiler_error = run_compiler(nl_query)
        
        if compiler_error:
            return jsonify({"sql": "No SQL generated.", "error": compiler_error})

        # Step 2: Execute SQL on database
        result = execute_sql(sql_query)
        
        # 'result' contains {sql, headers, rows, message, or error}
        return jsonify(result)

    except Exception as e:
        return jsonify({"error": str(e)}), 500

if __name__ == '__main__':
    setup_database()
    print(f" * Starting server... checking for '{COMPILER_EXECUTABLE}'.")
    try:
        # Try to run 'make' automatically
        subprocess.run("make", check=True, shell=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        print(f" * 'make' ran successfully. '{COMPILER_EXECUTABLE}' is ready.")
    except Exception as e:
        print(f" ! Could not run 'make'. Will try to use existing '{COMPILER_EXECUTABLE}'.")
        print(f" ! (Make error: {e.stderr.decode()})")
        
    print(f" * Running on http://127.0.0.1:5000 (Press CTRL+C to quit)")
    app.run(port=5000, debug=True)