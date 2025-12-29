%{
#include "yacc.tab.h"
#include <string.h>
#ifdef __cplusplus
extern "C" int yywrap(void) { return 1; }
#else
int yywrap(void) { return 1; }
#endif
%}

%%
"show"      { return SHOW; }
"list"      { return SHOW; }
"display"   { return SHOW; }
"all"       { return ALL; }
"where"     { return WHERE; }
"having"    { return HAVING_TOKEN; }
"HAVING"    { return HAVING_TOKEN; }
"and"       { return AND_TOKEN; }
"AND"       { return AND_TOKEN; }
"or"        { return OR_TOKEN; }
"OR"        { return OR_TOKEN; }

"is greater than or equal to" { return IS_GTE; }
"IS GREATER THAN OR EQUAL TO" { return IS_GTE; }
"is less than or equal to"    { return IS_LTE; }
"IS LESS THAN OR EQUAL TO"    { return IS_LTE; }
"is not equal to"           { return IS_NEQ; }
"IS NOT EQUAL TO"           { return IS_NEQ; }
"is greater than"           { return IS_GT; }
"IS GREATER THAN"           { return IS_GT; }
"is less than"              { return IS_LT; }
"IS LESS THAN"              { return IS_LT; }
"is"        { return IS_TOKEN; } 
"IS"        { return IS_TOKEN; } 

"order by"  { return ORDER_BY; }
"ORDER BY"  { return ORDER_BY; }

"delete"    { return DELETE; }
"DELETE"    { return DELETE; }
"remove"    { return REMOVE; } 
"REMOVE"    { return REMOVE; } 
"drop"      { return DROP_TOKEN;}
"DROP"      { return DROP_TOKEN;}
"group by"  { return GROUP_BY; } 
"GROUP BY"  { return GROUP_BY; } 
"group"     { return GROUP_TOKEN; } 
"GROUP"     { return GROUP_TOKEN; } 
"by"        { return BY_TOKEN; } 
"BY"        { return BY_TOKEN; } 

"from"      { return FROM; }
"FROM"      { return FROM; }
"create"    { return CREATE; }
"CREATE"    { return CREATE; }
"table"     { return TABLE; }
"TABLE"     { return TABLE; }
"tables"    { return TABLES; }

"columns"   { return COLUMNS_TOKEN; }
"COLUMNS"   { return COLUMNS_TOKEN; }
"column"    { return COLUMNS_TOKEN; } 
"COLUMN"    { return COLUMNS_TOKEN; } 


"add"       { return ADD_TOKEN; }
"ADD"       { return ADD_TOKEN; }
"a"         { return A_TOKEN; }
"A"         { return A_TOKEN; }
"to"        { return TO_TOKEN; }
"TO"        { return TO_TOKEN; }
"the"       { return THE_TOKEN; }
"THE"       { return THE_TOKEN; }
"rename"    { return RENAME_TOKEN; }
"RENAME"    { return RENAME_TOKEN; }


"with"      { return WITH; }
"WITH"      { return WITH; }
"as"        { return AS; }
"AS"        { return AS; }
"update"    { return UPDATE; } 
"UPDATE"    { return UPDATE; } 
"set"       { return SET; }    
"SET"       { return SET; }    
"change"    { return CHANGE_TOKEN; } 
"CHANGE"    { return CHANGE_TOKEN; } 
"insert"    { return INSERT; }
"INSERT"    { return INSERT; }
"into"      { return INTO; }
"INTO"      { return INTO; }
"values"    { return VALUES; }
"VALUES"    { return VALUES; }


"join"      { return JOIN_TOKEN; }
"JOIN"      { return JOIN_TOKEN; }
"on"        { return ON_TOKEN; }
"ON"        { return ON_TOKEN; }


"sum"       { return SUM; }
"SUM"       { return SUM; }
"total"     { return TOTAL; }
"TOTAL"     { return TOTAL; }
"avg"       { return AVG; }
"AVG"       { return AVG; }
"average"   { return AVERAGE; }
"AVERAGE"   { return AVERAGE; }
"count"     { return COUNT; }
"COUNT"     { return COUNT; }
"of"        { return OF; }
"OF"        { return OF; }
"in"        { return IN_TOKEN; } 
"IN"        { return IN_TOKEN; } 


"int"       { return INT_TOKEN; }
"INT"       { return INT_TOKEN; }
"integer"   { return INT_TOKEN; }
"INTEGER"   { return INT_TOKEN; }
"text"      { return TEXT_TOKEN; }
"TEXT"      { return TEXT_TOKEN; }

'[^']+'     { 
              yylval.str = strdup(yytext + 1);
              yylval.str[strlen(yylval.str) - 1] = '\0';
              return STRING_LITERAL; 
            }

[0-9]+      { yylval.num = atoi(yytext); return NUMBER; }

[a-zA-Z_][a-zA-Z0-9_]* { yylval.str = strdup(yytext); return IDENTIFIER; }

">"         { return GT; }
"<"         { return LT; }
"="         { return EQ; }
"*"         { return STAR_TOKEN; } 
"("         { return LPAREN; }
")"         { return RPAREN; }
","         { return COMMA; }
"."         { return DOT_TOKEN; }
[ \t\r\n]+  { /* skip */ }

.           { fprintf(stderr, "Lexer Error: Unknown token '%s'\r\n", yytext); }
%%