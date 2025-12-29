#include <stdio.h>
#include <stdlib.h>

extern int yyparse();
extern FILE *yyin;

int main() {
    /*
     * We no longer read from input.txt.
     * The python server will pipe the user's query
     * directly into this program's standard input (stdin).
     */
    yyin = stdin;
    
    /* Run the parser */
    yyparse();

    return 0;
}