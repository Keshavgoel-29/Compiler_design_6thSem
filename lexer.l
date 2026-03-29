%{
#include "parser.tab.h"
#include <stdlib.h>
#include <string.h>
%}

%%
"num"       { return NUM; }
"show"      { return SHOW; }
"if"        { return IF; }
"while"     { return WHILE; }

"+"         { return PLUS; }
"-"         { return MINUS; }
"*"         { return MUL; }
"/"         { return DIV; }

"<"         { return LT; }
">"         { return GT; }

"="         { return ASSIGN; }

";"         { return SEMICOLON; }

"("         { return LPAREN; }
")"         { return RPAREN; }
"{"         { return LBRACE; }
"}"         { return RBRACE; }

[0-9]+      { yylval.num = atoi(yytext); return NUMBER; }

[a-zA-Z_][a-zA-Z0-9_]* {
    yylval.str = strdup(yytext);
    return ID;
}

[ \t\n]     ;

.           { printf("Invalid: %s\n", yytext); }

%%

int yywrap(){ return 1; }