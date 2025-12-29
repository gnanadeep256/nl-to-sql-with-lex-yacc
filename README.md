# Natural Language to SQL Query Converter  
**Using Lex, Yacc (C) and Python Backend**

---

## Overview
This project implements an end-to-end system that converts **natural language queries** into **SQL statements** using compiler design techniques, and then **executes those SQL queries** on a database.

The system is divided into two layers:
- **Compiler Layer (C + Lex + Yacc):** Converts English queries into SQL.
- **Execution Layer (Python + SQLite):** Executes the generated SQL and displays results.

This modular design demonstrates practical application of **lexical analysis, parsing, and semantic actions**.

---

## System Architecture
User (Natural Language Query)
↓
Lex + Yacc (C Executable)
↓ SQL
Python Backend (server.py)
↓
SQLite Database (project.db)
↓
Query Result Output

---

## Technologies Used
- **Lex (Flex)** – Lexical analysis
- **Yacc (Bison)** – Syntax parsing
- **C (GCC / MinGW)** – Compiler implementation
- **Python 3** – Backend execution
- **SQLite** – Database
- **HTML** – User interface

---

## Supported SQL Operations
- SELECT  
- INSERT  
- UPDATE  
- DELETE  

(with simple WHERE conditions)

---

## Example

**Input (Natural Language):**
show name and marks from students where marks greater than 80

**Generated SQL:**
```sql
SELECT name, marks FROM students WHERE marks > 80;
Output:
name    marks
Alice   85
Rahul   92

## How to Run the Project

Flex and Bison (Windows)
 Option A: Use Included Flex & Bison (Recommended)

This repository already includes Windows-compatible versions of Flex and Bison.

Verify:
win_flex --version
win_bison --version
If the above commands work, no installation is needed.

Option B: Install Flex & Bison Manually (If Not Present)

Download from:

https://gnuwin32.sourceforge.net/packages/flex.htm

https://gnuwin32.sourceforge.net/packages/bison.htm

Add their bin directories to PATH.

Verify:
flex --version
bison --version

Step 2: Clone the Repository
git clone https://github.com/<your-username>/nl-to-sql-using-lex-yacc.git
cd nl-to-sql-using-lex-yacc

Step 3: Generate Lexer and Parser

If using included tools:
win_bison -d yacc.y
win_flex lex.l

If using system-installed tools:
bison -d yacc.y
flex lex.l

This generates:

yacc.tab.c

yacc.tab.h

lex.yy.c

Step 4: Compile the Compiler Module
gcc lex.yy.c yacc.tab.c main.c -o nl2sql.exe


This creates:

nl2sql.exe

Step 5: Start the Python Backend
python server.py


Keep this terminal running.

Step 6: Run the Compiler

Open a new terminal in the same folder:

.\nl2sql.exe


Enter a natural language query:

show all students

## How It Works

User inputs a natural language query

Lex tokenizes the input

Yacc parses tokens using grammar rules

Semantic actions generate an SQL query

SQL is sent to the Python backend

Python executes the query on SQLite

Results are displayed to the user

## Project Scope & Limitations

Rule-based natural language parsing

Limited grammar and predefined query patterns

Designed for academic and demonstration purposes

Not machine-learning-based NLP

## Future Enhancements

JOIN, GROUP BY, ORDER BY

Schema-aware validation

Improved natural language flexibility

Web deployment

Advanced NLP integration



---

