%{

#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
#include "cgen.h"
#include "myanalyzer.tab.h"

int line_num = 1;

%}

ID      [a-zA-Z_][0-9a-zA-Z_]*
DIGIT   [0-9]
NUMBER  {DIGIT}{DIGIT}*
DECIMAL ("."{NUMBER})|({NUMBER}("."{NUMBER}?)?)
REAL    {DECIMAL}([eE][+-]?{NUMBER})?
STRING  (\"(([^\"\\]|\\[ntr\\"'])*)\")

%x comment

%%

integer         return KW_INTEGER; 
scalar          return KW_SCALAR; 
False           return KW_FALSE; 
for             return KW_FOR; 
break           return KW_BREAK;
def             return KW_DEF; 
endcomp         return KW_ENDCOMP; 
const           return KW_CONST; 
in              return KW_IN; 
continue        return KW_CONTINUE; 
enddef          return KW_ENDDEF; 
of              return KW_OF; 
str             return KW_STR; 
if              return KW_IF; 
endfor          return KW_ENDFOR; 
not             return KW_NOT; 
main            return KW_MAIN; 
bool            return KW_BOOL; 
else            return KW_ELSE; 
while           return KW_WHILE; 
and             return KW_AND; 
return          return KW_RETURN; 
True            return KW_TRUE; 
endif           return KW_ENDIF; 
endwhile        return KW_ENDWHILE; 
or              return KW_OR; 
comp            return KW_COMP; 


{ID}            { yylval.str = strdup(yytext);  return IDENTIFIER; }
{NUMBER}        { yylval.num = atoi(yytext);  return NUMBER; }
{DECIMAL}       { yylval.fl_num = atof(yytext);  return DECIMAL; }
{REAL}          { yylval.num = atoi(yytext);  return REAL; }
{STRING}        { yylval.str = strdup(yytext);  return STRING; }

"+"             return PLUS_OP; 
"-"             return MINUS_OP; 
"*"             return MULTI_OP; 
"/"             return DIV_OP; 
"%"             return MOD_OP; 
"**"            return POWER_OP; 
"=="            return EQ_OP; 
"!="            return INEQ_OP; 
"<"             return LT; 
"<="            return LE; 
">"             return GT; 
">="            return GE; 
"="             return ASSIGN_OP; 
"+="            return PLUS_ASSIGN_OP; 
"-="            return MINUS_ASSIGN_OP; 
"*="            return MULTI_ASSIGN_OP; 
"/="            return DIV_ASSIGN_OP; 
"%="            return MOD_ASSIGN_OP; 
":="            return COLON_ASSIGN_OP; 
";"             return SEMICOLON; 
"("             return LPAREN; 
")"             return RPAREN; 
","             return COMMA; 
"["             return LBRACKET; 
"]"             return RBRACKET; 
":"             return COLON; 
"->"		return ARROW;

"//".*           /* eat line comments */
"/*"            { BEGIN(comment); }

<comment>[^*\n]*        /* eat anything that's not a '*' */
<comment>"*"+[^*/\n]*   /* eat up '*'s not followed by '/'s */
<comment>\n             { ++line_num; }
<comment>"*"+"/"        { BEGIN(INITIAL); }

[ \r\t]         /* eat up whitespace */
\n              { ++line_num; }
<<EOF>>         return 0;
.               { yyerror("lexical error: unrecognized literal '%s'\n", yytext); }

%%


