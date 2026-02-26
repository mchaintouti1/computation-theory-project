%{

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>
#include <math.h>
#include "cgen.h"

extern int yylex(void);
extern int line_num;
extern int yyerror_count;

void yyerror(const char *pat, ...);

%}

%union {
    char *str;
    int num;
    float fl_num;
}


/* Define tokens */ 
%token KW_INTEGER 
%token KW_SCALAR
%token KW_FALSE 
%token KW_FOR 
%token KW_BREAK 
%token KW_DEF
%token KW_ENDCOMP 
%token KW_CONST 
%token KW_IN 
%token KW_CONTINUE
%token KW_ENDDEF
%token KW_OF 
%token KW_STR 
%token KW_IF 
%token KW_ENDFOR 
%token KW_NOT 
%token KW_MAIN 
%token KW_BOOL 
%token KW_ELSE
%token KW_WHILE 
%token KW_AND
%token KW_RETURN 
%token KW_TRUE 
%token KW_ENDIF 
%token KW_ENDWHILE 
%token KW_OR
%token KW_COMP
%token KW_MALLOC

%token <str> IDENTIFIER
%token <num> NUMBER 
%token <fl_num> DECIMAL
%token <num> REAL
%token <str> STRING

%token PLUS_OP MINUS_OP MULTI_OP DIV_OP MOD_OP POWER_OP
%token EQ_OP INEQ_OP LT LE GT GE ASSIGN_OP PLUS_ASSIGN_OP MINUS_ASSIGN_OP
%token MULTI_ASSIGN_OP DIV_ASSIGN_OP MOD_ASSIGN_OP COLON_ASSIGN_OP ARROW
%token SEMICOLON LPAREN RPAREN COMMA LBRACKET RBRACKET COLON

%start input

%left OR AND
%left EQ_OP INEQ_OP LT LE GT GE
%left PLUS_OP MINUS_OP
%left MULTI_OP DIV_OP MOD_OP
%left POWER_OP
%right NOT
%right ASSIGN_OP PLUS_ASSIGN_OP MINUS_ASSIGN_OP MULTI_ASSIGN_OP DIV_ASSIGN_OP MOD_ASSIGN_OP COLON_ASSIGN_OP

%type <str> input
%type <str> statements 
%type <str> statement
%type <str> expression 
%type <str> declaration
%type <str> const_declaration
%type <str> array_declaration
%type <str> identifier_list
%type <str> type
%type <str> assignment 
%type <str> if_statement 
%type <str> else_statement
%type <str> while_statement 
%type <str> for_statement
%type <str> func_def 
%type <str> params
%type <str> param
%type <str> func_main
%type <str> func_call
%type <str> args
%type <str> malloc_func
%type <str> return_statement

%%

input:  
     statements 
{ 
  if (yyerror_count == 0) {
    puts(c_prologue);
    printf("%s\n",$1); 
  }  
}
;
    
statements:
      statement { $$ = $1; }
    | statements statement { $$ = template("%s\n%s", $1, $2); }
    ;

statement:
      expression SEMICOLON { $$ = template("%s;", $1); }
    | declaration SEMICOLON { $$ = $1; }
    | const_declaration { $$ = $1; }
    | array_declaration { $$ = $1; }
    | assignment SEMICOLON { $$ = template("%s;", $1); }
    | if_statement { $$ = $1; }
    | while_statement { $$ = $1; }
    | for_statement { $$ = $1; }
    | func_def { $$ = $1; } 
    | func_main { $$ = $1; }
    | malloc_func { $$ =  $1; }
    | return_statement SEMICOLON { $$ = $1; }
    ;

expression:
      IDENTIFIER { $$ = template("%s" ,$1); }
    | NUMBER { $$ = template("%d" ,$1); }
    | DECIMAL { $$ = template("%f" ,$1); }
    | REAL { $$ = template("%d" ,$1); }
    | STRING { $$ = template("%s", $1); }
    | func_call { $$ = $1; }
    | KW_TRUE	{ $$ = "1"; }
    | KW_FALSE  { $$ = "0"; }
    | LPAREN expression RPAREN { $$ = template("(%s)", $2); }
    | expression PLUS_OP expression { $$ = template("%s + %s", $1, $3); }
    | expression MINUS_OP expression { $$ = template("%s - %s", $1, $3); }
    | expression MULTI_OP expression { $$ = template("%s * %s", $1, $3); }
    | expression DIV_OP expression { $$ = template("%s / %s", $1, $3); }
    | expression MOD_OP expression { $$ = template("%s %% %s", $1, $3); }
    | expression EQ_OP expression { $$ = template("%s == %s", $1, $3); }
    | expression INEQ_OP expression { $$ = template("%s != %s", $1, $3); }
    | expression LT expression { $$ = template("%s < %s", $1, $3); }
    | expression LE expression { $$ = template("%s <= %s", $1, $3); }
    | expression GT expression { $$ = template("%s > %s", $1, $3); }
    | expression GE expression { $$ = template("%s >= %s", $1, $3); }
    | MINUS_OP expression {$$ = template("-%s", $2);}
    | KW_MALLOC LPAREN expression RPAREN { $$ = template("malloc(%s)", $3); }
    ;

identifier_list:
      IDENTIFIER { $$ = strdup($1); }
    | identifier_list COMMA IDENTIFIER { $$ = template("%s, %s", $1, $3); }
    ;

type:
      KW_INTEGER { $$ = strdup("int"); }
    | REAL   { $$ = template("%s", "double"); }
    | STRING { $$ = template("%s", "char*"); }
    | KW_BOOL   { $$ = "int"; }
    | KW_SCALAR { $$ = "double"; }
    ;

declaration:
      identifier_list COLON type { $$ = template("%s %s;", $3, $1); }
    ;
    
const_declaration:
      KW_CONST IDENTIFIER ASSIGN_OP expression COLON type SEMICOLON
    {
        $$ = template("const %s %s = %s;", $2, $4, $6);
    }
    ;

array_declaration:
      IDENTIFIER LBRACKET expression RBRACKET COLON type SEMICOLON
    {
        $$ = template("%s[%d]: %d;", $1, $3, $6);
    }
    | IDENTIFIER LBRACKET expression RBRACKET ASSIGN_OP expression SEMICOLON{
        $$ = template("%s[%d] = %d;", $1, $3, $6);
    }
    ;
    

assignment:
      IDENTIFIER ASSIGN_OP expression { $$ = template("%s = %s", $1, $3); }
    | IDENTIFIER PLUS_ASSIGN_OP expression { $$ = template("%s += %s", $1, $3); }
    | IDENTIFIER MINUS_ASSIGN_OP expression { $$ = template("%s -= %s", $1, $3); }
    | IDENTIFIER MULTI_ASSIGN_OP expression { $$ = template("%s *= %s", $1, $3); }
    | IDENTIFIER DIV_ASSIGN_OP expression { $$ = template("%s /= %s", $1, $3); }
    | IDENTIFIER MOD_ASSIGN_OP expression { $$ = template("%s %%= %s", $1, $3); }
    | IDENTIFIER COLON_ASSIGN_OP expression { $$ = template("%s := %s", $1, $3); }
    | IDENTIFIER KW_AND expression { $$ = template("%s && %s", $1, $3); }
    | IDENTIFIER KW_OR expression { $$ = template("%s || %s", $1, $3); }
    ;

if_statement:
    KW_IF LPAREN expression RPAREN COLON statements KW_ENDIF SEMICOLON { $$ = template("if (%s) {\n%s}\n", $3, $6); }
    | KW_IF LPAREN expression RPAREN COLON statements else_statement KW_ENDIF SEMICOLON { $$ = template("if (%s) {\n%s}\n%s", $3, $6, $7); }
    ;

else_statement:
      KW_ELSE COLON statements { $$ = template("else {\n%s}\n", $3); }
    ;

while_statement:
      KW_WHILE LPAREN assignment RPAREN COLON statements KW_ENDWHILE SEMICOLON { $$ = template("while (%s) {\n%s}\n", $3, $6); }
    ;

for_statement:
        KW_FOR IDENTIFIER KW_IN LBRACKET expression COLON expression COLON expression RBRACKET COLON statements KW_ENDFOR SEMICOLON { 
        $$ = template("for (%s = %s; %s <= %s; %s += %s) {\n%s}\n", $2, $5, $2, $7, $2,$9, $12); }
        | KW_FOR IDENTIFIER KW_IN LBRACKET expression COLON expression RBRACKET COLON statements KW_ENDFOR SEMICOLON{
        $$ = template("for (%s = %s; %s < %s; %s += %s) {\n%s}\n", $2, $5, $2, $7, $2, $10); }
        | KW_FOR IDENTIFIER COLON type KW_IN IDENTIFIER KW_OF expression RBRACKET COLON type{
        $$ = template("for (%s %s; %s<%s; %s + 1) {\n%s}\n", $4, $8, $2, $8, $2);}
    ;
    

func_def:
      KW_DEF IDENTIFIER LPAREN params RPAREN ARROW type COLON statements KW_ENDDEF SEMICOLON { 
      $$ = template("%s %s(%s) {\n %s\n}\n", $7, $2, $4, $9); }
    ;
    

params:
      /* empty */ { $$ = ""; }
    | param { $$ = template("%s", $1); }
    | params COMMA param { $$ = template("%s, %s", $1, $3); }
    ;

param:
      IDENTIFIER COLON type { $$ = template("%s %s", $3, $1); }
    ;

func_main:
      KW_DEF KW_MAIN LPAREN RPAREN COLON statements KW_ENDDEF SEMICOLON { 
      $$ = template("int main() {\n%s\nreturn 0;\n}\n", $6); }
    ;

func_call:
     IDENTIFIER LPAREN args RPAREN { $$ = template("%s(%s)", $1, $3); }
    ;
    
args:
     /*empty*/ { $$ = ""; }
    |  expression { $$ = template("%s", $1); }
    | args COMMA expression { $$ = template("%s, %s", $1, $3); }
    ;
    
malloc_func:
     IDENTIFIER COLON_ASSIGN_OP LBRACKET expression for_statement COLON type SEMICOLON
    {
        $$ = template("%s *%s = (%s*)malloc(%s * sizeof(%s));\n%s\n",$7, $1, $7, $4, $7, $7);
    }
    ;

return_statement:
      KW_RETURN expression { $$ = template("return %s;", $2); }
    ;

%%

/* Error handling function */
void yyerror(const char *pat, ...) {
    va_list args;
    va_start(args, pat);
    fprintf(stderr, "Syntax error in line %d: ", line_num);
    vfprintf(stderr, pat, args);
    fprintf(stderr, "\n");
    va_end(args);
}

/* Main function */
int main() {
    if (yyparse() == 0)
        printf("Accepted!\n");
    else
        printf("Rejected!\n");
}

