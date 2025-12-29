%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void yyerror(const char *s);
int yylex(void);

char sql[512];
%}

/* Union for semantic values */
%union {
    int num;
    char *str;
}

/* Tokens */
%token SHOW ALL WHERE
%token <num> NUMBER
%token <str> IDENTIFIER
%token GT LT EQ
%token AND_TOKEN OR_TOKEN
%token ORDER_BY
%token DELETE FROM
%token REMOVE 
%token DROP_TOKEN
%token CREATE TABLE
%token INT_TOKEN TEXT_TOKEN
%token LPAREN RPAREN COMMA
%token INSERT INTO VALUES
%token <str> STRING_LITERAL

%token UPDATE SET 
%token CHANGE_TOKEN 

%token IS_TOKEN 
%token IS_GT
%token IS_LT
%token IS_GTE
%token IS_LTE
%token IS_NEQ

/* --- AGGREGATE TOKENS --- */
%token SUM AVG AVERAGE COUNT TOTAL OF
%token IN_TOKEN 
/* --- END NEW TOKENS --- */

/* --- GROUP BY, HAVING, JOIN TOKENS --- */
%token GROUP_BY GROUP_TOKEN BY_TOKEN
%token HAVING_TOKEN 
%token STAR_TOKEN 
%token JOIN_TOKEN ON_TOKEN DOT_TOKEN 
/* --- END NEW TOKENS --- */

%token TABLES
%token COLUMNS_TOKEN 
%token WITH AS

/* --- NEW ALTER TOKENS --- */
%token ADD_TOKEN 
A_TOKEN TO_TOKEN THE_TOKEN RENAME_TOKEN
/* --- END NEW TOKENS --- */


/* Non-terminal types (for memory management) */
/* --- FIX: Removed 'commands' as it doesn't return a string --- */
%type <str> command
%type <str> condition
%type <str> optional_where optional_order_by
%type <str> optional_group_by
%type <str> optional_having 
%type <str> col_list col_def data_type
%type <str> value_list value
%type <str> multi_value_list value_tuple 
%type <str> assignment_list assignment
%type <str> select_col_list
%type <str> func_call 
%type <str> comparison_subject 
%type <str> table_source 
%type <str> column_ref 
/* --- FIX: Added new type for resolving S/R conflicts --- */
%type <str> rhs_value


/* Precedence for AND/OR in conditions */
%left OR_TOKEN
%left AND_TOKEN

/* Start symbol */
%start commands

%%

/* Multiple commands */
commands:
      /* empty */                
    | commands command            
    ;
command:
    /* --- RULE for "show all tables" --- */
    SHOW ALL TABLES {
        /* This is the SQLite query to list all tables */
        printf("SELECT name FROM sqlite_master WHERE type='table';\n");
        $$ = NULL;
    }
  
  | /* --- RULE for "show tables" --- */
    SHOW TABLES {
        /* This is the SQLite query to list all tables */
        printf("SELECT name FROM sqlite_master WHERE type='table';\n");
        $$ = NULL;
    }

  | /* --- NEW RULE for "show columns from <table>" --- */
    SHOW COLUMNS_TOKEN FROM IDENTIFIER {
        /* This is the SQLite query to list column info */
        sprintf(sql, "PRAGMA table_info(%s);", $4);
        printf("%s\n", sql);
        free($4);
        $$ = NULL;
    }

  | /* --- NEW RULE for "show <cols> from <table>" --- */
    SHOW select_col_list FROM table_source optional_where optional_group_by optional_having optional_order_by {
        char buffer[512];
        char *cols = $2;   /* select_col_list */
        char *tables = $4; /* table_source */
        char *wc = $5;   /* optional_where */
        char *gc = $6;   /* optional_group_by */
        char *hc = $7;   /* optional_having */
        char *oc = $8;   /* optional_order_by */

        sprintf(buffer, "SELECT %s FROM %s", cols, tables);
        if (wc) { sprintf(buffer + strlen(buffer), " WHERE %s", wc); }
        if (gc) { sprintf(buffer + strlen(buffer), " GROUP BY %s", gc); }
        if (hc) { sprintf(buffer + strlen(buffer), " HAVING %s", hc); } 
        if (oc) { sprintf(buffer + strlen(buffer), " ORDER BY %s", oc); }
        strcat(buffer, ";");
        
        printf("%s\n", buffer);
        
        free(cols);
        free(tables);
        if (wc) free(wc);
        if (gc) free(gc);
        if (hc) free(hc); 
        if (oc) free(oc);
        $$ = NULL;
    }
  
  |
    /* Rule 1: SHOW ALL (UPGRADED) */
    /* Now uses 'table_source' instead of 'IDENTIFIER' */
    SHOW ALL table_source optional_where optional_group_by optional_having optional_order_by {
        char buffer[512];
        char *tables = $3; /* table_source */
        char *wc = $4; /* optional_where */
        char *gc = $5; /* optional_group_by (JUST the column) */
        char *hc = $6; /* optional_having (the full condition) */
        char *oc = $7; /* optional_order_by (JUST the column) */

        /* We select * because 'show all' implies all columns */
        sprintf(buffer, "SELECT * FROM %s", tables);
        if (wc) { sprintf(buffer + strlen(buffer), " WHERE %s", wc); }
        if (gc) { sprintf(buffer + strlen(buffer), " GROUP BY %s", gc); }
        if (hc) { sprintf(buffer + strlen(buffer), " HAVING %s", hc); } 
        if (oc) { sprintf(buffer + strlen(buffer), " ORDER BY %s", oc); }
        strcat(buffer, ";");
        
        printf("%s\n", buffer);
        
        free(tables);
        if (wc) free(wc);
        if (gc) free(gc);
        if (hc) free(hc); 
        if (oc) free(oc);
        $$ = NULL;
    }

  |
    /* Rule 1b: SHOW COUNT ALL (UPGRADED) */
    SHOW COUNT ALL table_source optional_where optional_group_by optional_having {
        char buffer[512];
        char *tables = $4; /* table_source */
        char *wc = $5;
        char *gc = $6;
        char *hc = $7; 
        
        sprintf(buffer, "SELECT COUNT(*) FROM %s", tables);
        if (wc) { sprintf(buffer + strlen(buffer), " WHERE %s", wc); }
        if (gc) { sprintf(buffer + strlen(buffer), " GROUP BY %s", gc); }
        if (hc) { sprintf(buffer + strlen(buffer), " HAVING %s", hc); } 
        strcat(buffer, ";");
        
        printf("%s\n", buffer);
        free(tables);
        if (wc) free(wc);
        if (gc) free(gc);
        if (hc) free(hc); 
        $$ = NULL;
    }
    
  |
    /* Rule 1c: SHOW (function) (UPGRADED) */
    SHOW func_call IN_TOKEN table_source optional_where optional_group_by optional_having {
        char buffer[512];
        char *func = $2;
        char *tables = $4; /* table_source */
        char *wc = $5;
        char *gc = $6;
        char *hc = $7; 
        
        sprintf(buffer, "SELECT %s FROM %s", func, tables);
        if (wc) { sprintf(buffer + strlen(buffer), " WHERE %s", wc); }
        if (gc) { sprintf(buffer + strlen(buffer), " GROUP BY %s", gc); }
        if (hc) { sprintf(buffer + strlen(buffer), " HAVING %s", hc); } 
        strcat(buffer, ";");
        
        printf("%s\n", buffer);
        free(func);
        free(tables);
        if (wc) free(wc);
        if (gc) free(gc);
        if (hc) free(hc); 
        $$ = NULL;
    }
    
  |
    /* Rule 2: DELETE (existing) */
    DELETE FROM IDENTIFIER optional_where {
        char buffer[512];
        char *table_name = $3;
        char *wc = $4;
        
        if (wc) {
            sprintf(buffer, "DELETE FROM %s WHERE %s;", table_name, wc);
            free(wc);
        } else {
            sprintf(buffer, "DELETE FROM %s;", table_name);
        }
        
        printf("%s\n", buffer);
        free(table_name);
        $$ = NULL;
    }

  | /* Rule 2b: REMOVE (NEW) */
    REMOVE FROM IDENTIFIER optional_where {
        char buffer[512];
        char *table_name = $3;
        char *wc = $4;
        
        if (wc) {
            /* Still generates a SQL DELETE command */
            sprintf(buffer, "DELETE FROM %s WHERE %s;", table_name, wc);
            free(wc);
        } else {
            sprintf(buffer, "DELETE FROM %s;", table_name);
        }
        
        printf("%s\n", buffer);
        free(table_name);
        $$ = NULL;
    }
    
  |
    /* Rule 3: ORIGINAL CREATE */
    CREATE TABLE IDENTIFIER LPAREN col_list RPAREN {
        char buffer[512];
        sprintf(buffer, "CREATE TABLE %s (%s);", $3, $5);
        printf("%s\n", buffer);
        free($3); /* Free table name */
        free($5); /* Free column list */
        $$ = NULL;
    }

  |
    /* Rule 3b: NEW CREATE SYNTAX */
    CREATE TABLE WITH LPAREN col_list RPAREN AS IDENTIFIER {
        char buffer[512];
        /* $8 is the table name, $5 is the column list */
        sprintf(buffer, "CREATE TABLE %s (%s);", $8, $5);
        printf("%s\n", buffer);
        free($8); /* Free table name */
        free($5); /* Free column list */
        $$ = NULL;
    }
   | /* --- NEW RULE: DROP TABLE (SQL) --- */
     DROP_TOKEN TABLE IDENTIFIER {
         sprintf(sql, "DROP TABLE %s;", $3);
         printf("%s\n", sql);
         free($3); /* table name */
         $$ = NULL;
     }
 
   | /* --- NEW RULE: DROP TABLE (NLP) --- */
     REMOVE TABLE IDENTIFIER {
         /* e.g., "remove table students" */
         sprintf(sql, "DROP TABLE %s;", $3);
         printf("%s\n", sql);
        free($3); /* table name */
        $$ = NULL;
    }
  |
    /* --- ALTER TABLE (ADD COLUMN) Syntax 1 --- */
    ADD_TOKEN A_TOKEN LPAREN col_def RPAREN TO_TOKEN IDENTIFIER {
        /* e.g. add a (name TEXT) to students */
        sprintf(sql, "ALTER TABLE %s ADD COLUMN %s;", $7, $4);
        printf("%s\n", sql);
        free($4); /* col_def string */
        free($7); /* table name */
        $$ = NULL;
    }

  |
    /* --- **NEW** ALTER TABLE (ADD COLUMN) Syntax 2 --- */
    ADD_TOKEN A_TOKEN COLUMNS_TOKEN LPAREN col_def RPAREN TO_TOKEN IDENTIFIER {
        /* e.g. add a column (name TEXT) to students */
        sprintf(sql, "ALTER TABLE %s ADD COLUMN %s;", $8, $5);
        printf("%s\n", sql);
        free($5); /* col_def string */
        free($8); /* table name */
        $$ = NULL;
    }

  |
    /* --- ALTER TABLE (DROP COLUMN) --- */
    REMOVE THE_TOKEN COLUMNS_TOKEN IDENTIFIER FROM IDENTIFIER {
        /* e.g. remove the column age from students */
        sprintf(sql, "ALTER TABLE %s DROP COLUMN %s;", $6, $4);
        printf("%s\n", sql);
        free($4); /* column name */
        free($6); /* table name */
        $$ = NULL;
    }

  |
    /* --- ALTER TABLE (RENAME COLUMN) --- */
    /* --- FIX: Removed stray '|' that caused empty rule warning --- */
    RENAME_TOKEN IDENTIFIER TO_TOKEN IDENTIFIER IN_TOKEN TABLE IDENTIFIER {
        /* e.g. rename age to student_age in table students */
        sprintf(sql, "ALTER TABLE %s RENAME COLUMN %s TO %s;", $7, $2, $4);
        printf("%s\n", sql);
        free($2); /* old col name */
        free($4); /* new col name */
        free($7); /* table name */
        $$ = NULL;
    }
    
  | /* Rule 4: INSERT (handles single AND multiple rows) */
    INSERT INTO IDENTIFIER VALUES multi_value_list {
        char buffer[512];
        /* $5 is the complete string: "(row1), (row2), ..." */
        sprintf(buffer, "INSERT INTO %s VALUES %s;", $3, $5);
        printf("%s\n", buffer);
        free($3); /* Free table name */
        free($5); /* Free multi_value_list */
        $$ = NULL;
    }

  |
    /* Rule 5: UPDATE with SET */
    UPDATE IDENTIFIER SET assignment_list optional_where {
        char buffer[512];
        char *table_name = $2;
        char *assign_list = $4;
        char *wc = $5; /* optional_where */
        
        if (wc) {
            sprintf(buffer, "UPDATE %s SET %s WHERE %s;", table_name, assign_list, wc);
            free(wc);
        } else {
            /* Update all rows if no WHERE clause is provided */
            sprintf(buffer, "UPDATE %s SET %s;", table_name, assign_list);
        }
        
        printf("%s\n", buffer);
        free(table_name);
        free(assign_list);
        $$ = NULL;
    }

  | /* Rule 5b: UPDATE with CHANGE */
    UPDATE IDENTIFIER CHANGE_TOKEN assignment_list optional_where {
        char buffer[512];
        char *table_name = $2;
        char *assign_list = $4;
        char *wc = $5; /* optional_where */
        
        if (wc) {
            /* This still generates a SQL "SET" command */
            sprintf(buffer, "UPDATE %s SET %s WHERE %s;", table_name, assign_list, wc);
            free(wc);
        } else {
            sprintf(buffer, "UPDATE %s SET %s;", table_name, assign_list);
        }
        
        printf("%s\n", buffer);
        free(table_name);
        free(assign_list);
        $$ = NULL;
    }
  ;

/* --- NEW table_source Rule (for JOINs) --- */
table_source:
    IDENTIFIER { $$ = $1; }
  | table_source JOIN_TOKEN IDENTIFIER ON_TOKEN condition {
      /* e.g. ... students JOIN courses ON students.id = courses.student_id */
      sprintf(sql, "%s JOIN %s ON %s", $1, $3, $5);
      $$ = strdup(sql);
      free($1);
      free($3);
      free($5); /* $5 is the 'condition' string */
    }
  ;
/* --- Aggregate Function Rules --- */
func_call:
    SUM LPAREN IDENTIFIER RPAREN     { sprintf(sql, "SUM(%s)", $3); $$ = strdup(sql); free($3); }
  | SUM OF IDENTIFIER                { sprintf(sql, "SUM(%s)", $3); $$ = strdup(sql); free($3); }
  | TOTAL LPAREN IDENTIFIER RPAREN   { sprintf(sql, "SUM(%s)", $3); $$ = strdup(sql); free($3); }
  | TOTAL OF IDENTIFIER              { sprintf(sql, "SUM(%s)", $3); $$ = strdup(sql); free($3); }
  | AVG LPAREN IDENTIFIER RPAREN     { sprintf(sql, "AVG(%s)", $3); $$ = strdup(sql); free($3); }
  | AVG OF IDENTIFIER                { sprintf(sql, "AVG(%s)", $3); $$ = strdup(sql); free($3); }
  | AVERAGE LPAREN IDENTIFIER RPAREN { sprintf(sql, "AVG(%s)", $3); $$ = strdup(sql); free($3); }
  | AVERAGE OF IDENTIFIER            { sprintf(sql, "AVG(%s)", $3); $$ = strdup(sql); free($3); }
  | COUNT LPAREN IDENTIFIER RPAREN   { sprintf(sql, "COUNT(%s)", $3); $$ = strdup(sql); free($3); }
  | COUNT OF IDENTIFIER              { sprintf(sql, "COUNT(%s)", $3); $$ = strdup(sql); free($3); }
  | COUNT LPAREN STAR_TOKEN RPAREN   { $$ = strdup("COUNT(*)"); } 
  ;

/* --- Clause Rules --- */

optional_where:
    /* empty */       { $$ = NULL; }
  | WHERE condition   { $$ = $2; }
  ;
optional_order_by:
    /* empty */         { $$ = NULL; }
  | ORDER_BY IDENTIFIER { $$ = $2; } /* Returns JUST the column name */
  ;
optional_group_by:
    /* empty */ { $$ = NULL; }
  | GROUP_BY IDENTIFIER { $$ = $2; } /* e.g., group by age */
  | GROUP_TOKEN BY_TOKEN IDENTIFIER { $$ = $3; } /* e.g., group by age */
  ;

optional_having:
    /* empty */ { $$ = NULL; }
  | HAVING_TOKEN condition { $$ = $2; }
  ;
/* --- column_ref Rule (for table.column) --- */
column_ref:
    IDENTIFIER { $$ = $1; }
  | IDENTIFIER DOT_TOKEN IDENTIFIER { 
      sprintf(sql, "%s.%s", $1, $3); 
      $$ = strdup(sql); 
      free($1); 
      free($3);
    }
  ;

/* --- comparison_subject Rule (UPGRADED) --- */
/* This allows column_ref or func_call on the left side of a condition */
comparison_subject:
    column_ref { $$ = $1; } 
  | func_call  { $$ = $1; }
  ;

/* --- FIX: REPLACED ALL 'condition' RULES TO FIX 9 S/R CONFLICTS --- */
/* We now compare a 'comparison_subject' to an 'rhs_value', 
   which can be a literal (value) or another column (column_ref) */
condition:
    /* --- NEW: Compare subject to an RHS value (handles val or col) --- */
    comparison_subject GT rhs_value     { sprintf(sql, "%s > %s", $1, $3); $$ = strdup(sql); free($1); free($3); }
  | comparison_subject LT rhs_value     { sprintf(sql, "%s < %s", $1, $3); $$ = strdup(sql); free($1); free($3); }
  | comparison_subject EQ rhs_value     { sprintf(sql, "%s = %s", $1, $3); $$ = strdup(sql); free($1); free($3); }
  | comparison_subject IS_TOKEN rhs_value { sprintf(sql, "%s = %s", $1, $3); $$ = strdup(sql); free($1); free($3); }
  | comparison_subject IS_GT rhs_value   { sprintf(sql, "%s > %s", $1, $3); $$ = strdup(sql); free($1); free($3); }
  | comparison_subject IS_LT rhs_value   { sprintf(sql, "%s < %s", $1, $3); $$ = strdup(sql); free($1); free($3); }
  | comparison_subject IS_GTE rhs_value  { sprintf(sql, "%s >= %s", $1, $3); $$ = strdup(sql); free($1); free($3); }
  | comparison_subject IS_LTE rhs_value  { sprintf(sql, "%s <= %s", $1, $3); $$ = strdup(sql); free($1); free($3); }
  | comparison_subject IS_NEQ rhs_value  { sprintf(sql, "%s != %s", $1, $3); $$ = strdup(sql); free($1); free($3); }

    /* --- Logic operators --- */
  | condition AND_TOKEN condition { sprintf(sql, "(%s AND %s)", $1, $3);
                                  $$ = strdup(sql);
                                  free($1); 
                                  free($3); 
                                }
  | condition OR_TOKEN condition  { sprintf(sql, "(%s OR %s)", $1, $3);
                                  $$ = strdup(sql);
                                  free($1); 
                                  free($3); 
                                }
  ;

/* --- FIX: REPLACED ALL 'assignment' RULES TO USE 'rhs_value' --- */
assignment:
    IDENTIFIER EQ rhs_value       { sprintf(sql, "%s = %s", $1, $3); $$ = strdup(sql); free($1); free($3); }
  | IDENTIFIER IS_TOKEN rhs_value { sprintf(sql, "%s = %s", $1, $3); $$ = strdup(sql); free($1); free($3); }
  ;

assignment_list:
    assignment {
        $$ = $1; /* Base case */
    }
  | assignment_list COMMA assignment {
        sprintf(sql, "%s, %s", $1, $3);
        $$ = strdup(sql);
        free($1);
        free($3);
    }
  ;

/* --- CREATE TABLE Rules --- */
col_list:
    col_def                 { $$ = $1; }
  | col_list COMMA col_def  { 
        sprintf(sql, "%s, %s", $1, $3);
        $$ = strdup(sql);
        free($1);
        free($3);
    }
  ;

col_def:
    IDENTIFIER data_type   { 
        sprintf(sql, "%s %s", $1, $2);
        $$ = strdup(sql);
        free($1);
        free($2);
    }
  ;

data_type:
    INT_TOKEN             { $$ = strdup("INTEGER"); }
  | TEXT_TOKEN            { $$ = strdup("TEXT"); }
  ;

/* --- NEW: Rules for SELECT column list --- */
/* Re-uses 'comparison_subject' to handle 'name' and 'SUM(age)' */
select_col_list:
    comparison_subject { 
        $$ = $1; /* Base case: "name" or "SUM(age)" */
    }
  | select_col_list COMMA comparison_subject {
        /* Recursive case: "name, age" or "name, SUM(age)" */
        sprintf(sql, "%s, %s", $1, $3);
        $$ = strdup(sql);
        free($1);
        free($3);
    }
  ;

/* --- INSERT Rules --- */
value_list:
    value                 { $$ = $1; }
  | value_list COMMA value { 
        sprintf(sql, "%s, %s", $1, $3);
        $$ = strdup(sql);
        free($1);
        free($3);
    }
  ;

value:
    NUMBER                { 
                            sprintf(sql, "%d", $1);
                            $$ = strdup(sql);
                          }
  | STRING_LITERAL        { 
                            sprintf(sql, "'%s'", $1);
                            $$ = strdup(sql);
                            free($1);
                          }
  ;

/* --- FIX: NEW RULE to resolve S/R conflicts --- */
/* This can be a literal 'value' or a 'column_ref' */
rhs_value:
    value       { $$ = $1; }
  | column_ref  { $$ = $1; }
  ;

/* --- RULES FOR MULTI-INSERT --- */
value_tuple:
    LPAREN value_list RPAREN {
        /* Creates the string "(val1, val2, ...)" */
        sprintf(sql, "(%s)", $2);
        $$ = strdup(sql);
        free($2);
    }
  ;

multi_value_list:
    value_tuple { 
        /* Base case: one tuple */
        $$ = $1;
    }
  | multi_value_list COMMA value_tuple {
        /* Recursive case: "(row1), (row2), ..." */
        sprintf(sql, "%s, %s", $1, $3);
        $$ = strdup(sql);
        free($1);
        free($3);
    }
  ;

%%

/* Error handling */
void yyerror(const char *s) {
    /* Send errors to stderr so Python can catch them */
    fprintf(stderr, "%s\n", s);
}