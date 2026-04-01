%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

FILE *out;

/* Symbol Table Structure */
struct symbol {
    char name[50];
    char type[10];
} symtab[100];

int symcount = 0;

/* Function Declarations */
int lookup(char *name);
void insert(char *name, char *type);

void yyerror(const char *s);
int yylex();
%}

/* Data Types */
%union {
    int num;
    char *str;
}

/* Tokens */
%token NUM FLOAT CHAR SHOW IF WHILE
%token ASSIGN SEMICOLON
%token PLUS MINUS MUL DIV
%token LT GT EQ
%token LPAREN RPAREN LBRACE RBRACE

%token <str> ID
%token <num> NUMBER

/* Operator Precedence */
%left PLUS MINUS
%left MUL DIV
%left LT GT EQ

%type <str> expr

%%

program:
    statements
;

statements:
    statement
    | statements statement
;

statement:
      declaration
    | assignment
    | print_stmt
    | if_stmt
    | while_stmt
;

declaration:
    NUM ID ASSIGN expr SEMICOLON
    {
        if(lookup($2) == 0){
            insert($2, "int");
            fprintf(out, "int %s = %s;\n", $2, $4);
        } else {
            printf("Error: Variable %s already declared\n", $2);
        }
    }
;

assignment:
    ID ASSIGN expr SEMICOLON
    {
        if(lookup($1)){
            fprintf(out, "%s = %s;\n", $1, $3);
        } else {
            printf("Error: Variable %s not declared\n", $1);
        }
    }
;

print_stmt:
    SHOW ID SEMICOLON
    {
        if(lookup($2)){
            fprintf(out, "printf(\"%%d\\n\", %s);\n", $2);
        } else {
            printf("Error: Variable %s not declared\n", $2);
        }
    }
;

if_stmt:
    IF LPAREN expr RPAREN LBRACE statements RBRACE
    {
        fprintf(out, "if(%s){\n}\n", $3);
    }
;

while_stmt:
    WHILE LPAREN expr RPAREN LBRACE statements RBRACE
    {
        fprintf(out, "while(%s){\n}\n", $3);
    }
;

/* Expressions */
expr:
      expr PLUS expr   { 
            char *temp = malloc(50);
            sprintf(temp, "%s + %s", $1, $3);
            $$ = temp;
      }
    | expr MINUS expr  {
            char *temp = malloc(50);
            sprintf(temp, "%s - %s", $1, $3);
            $$ = temp;
      }
    | expr MUL expr    {
            char *temp = malloc(50);
            sprintf(temp, "%s * %s", $1, $3);
            $$ = temp;
      }
    | expr DIV expr    {
            char *temp = malloc(50);
            sprintf(temp, "%s / %s", $1, $3);
            $$ = temp;
      }
    | expr LT expr     {
            char *temp = malloc(50);
            sprintf(temp, "%s < %s", $1, $3);
            $$ = temp;
      }
    | expr GT expr     {
            char *temp = malloc(50);
            sprintf(temp, "%s > %s", $1, $3);
            $$ = temp;
      }
    | NUMBER           {
            char *temp = malloc(20);
            sprintf(temp, "%d", $1);
            $$ = temp;
      }
    | ID               {
            if(!lookup($1)){
                printf("Error: Variable %s not declared\n", $1);
            }
            $$ = $1;
      }
    | LPAREN expr RPAREN { $$ = $2; }
;

%%

/* Symbol Table Functions */

int lookup(char *name){
    for(int i=0;i<symcount;i++){
        if(strcmp(symtab[i].name, name)==0)
            return 1;
    }
    return 0;
}

void insert(char *name, char *type){
    strcpy(symtab[symcount].name, name);
    strcpy(symtab[symcount].type, type);
    symcount++;
}

/* Main Function */

int main(){
    out = fopen("output.c","w");

    fprintf(out,"#include <stdio.h>\nint main(){\n");

    yyparse();

    fprintf(out,"return 0;\n}");
    fclose(out);

    printf("Translation Completed!\n");
    return 0;
}

void yyerror(const char *s){
    printf("Syntax Error\n");
}