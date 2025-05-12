%{
#include "formlang.tab.h"
#include <string.h>
%}

%%

"form"           { return FORM; }
"text"           { return TEXT; }
"email"          { return EMAIL; }
"password"       { return PASSWORD; }
"number"         { return NUMBER; }
"checkbox"       { return CHECKBOX; }
"submit"         { return SUBMIT; }
"required"       { return REQUIRED; }
"min="        { return MIN; }
"max="        { return MAX; }


\"[^\"]+\"       {
                    yylval.str = strdup(yytext + 1);
                    yylval.str[strlen(yylval.str) - 1] = '\0';
                    return STRING;
                 }

[0-9]+           {
                    yylval.num = atoi(yytext);
                    return NUMBER_VAL;
                 }

[a-zA-Z_][a-zA-Z0-9_]* {
                    yylval.str = strdup(yytext);
                    return IDENTIFIER;
                 }

"{"              { return LBRACE; }
"}"              { return RBRACE; }
";"              { return SEMICOLON; }
[ \t\r\n]+       { /* skip whitespace */ }
.                { return yytext[0]; }

%%

int yywrap() { return 1; }
