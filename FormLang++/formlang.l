%{
#include "formlang.tab.h"
#include <string.h>

int yycolumn = 1;
%}

%option yylineno

%x COMMENT

%%

"form"           {yycolumn += yyleng; return FORM; }
"text"           {yycolumn += yyleng; return TEXT; }
"email"          {yycolumn += yyleng; return EMAIL; }
"password"       {yycolumn += yyleng; return PASSWORD; }
"number"         {yycolumn += yyleng; return NUMBER; }
"checkbox"       {yycolumn += yyleng; return CHECKBOX; }
"radio"          {yycolumn += yyleng; return RADIO; }
"submit"         {yycolumn += yyleng; return SUBMIT; }
"required"       {yycolumn += yyleng; return REQUIRED; }
"min="[ \t]*    { yycolumn += yyleng; return MIN; }
"max="[ \t]*    { yycolumn += yyleng; return MAX; }


\"[^\"]+\" {
    yycolumn += yyleng;

    // Safely extract the string without quotes
    int len = yyleng - 2;  // remove the two quote characters
    char* temp = (char*)malloc(len + 1);
    strncpy(temp, yytext + 1, len);  // copy without first quote
    temp[len] = '\0';  // null-terminate

    yylval.str = temp;
    return STRING;
}


[0-9]+           {
                    yycolumn += yyleng;
                    yylval.num = atoi(yytext);
                    return NUMBER_VAL;
                 }

[a-zA-Z_][a-zA-Z0-9_]* {
                    yycolumn += yyleng;
                    yylval.str = strdup(yytext);
                    return IDENTIFIER;
                 }

"{"              { yycolumn += yyleng; return LBRACE; }
"}"              { yycolumn += yyleng; return RBRACE; }
";"              { yycolumn += yyleng; return SEMICOLON; }

[ \t]+           { yycolumn += yyleng; }  // skip whitespace and update column number
[\r\n]+          { yycolumn = 1; } // increment line, reset column on newline

"/*"            { BEGIN(COMMENT); }  // Enter comment state
<COMMENT>"*/"            { BEGIN(INITIAL); }
<COMMENT>\r\n            { yycolumn = 1; } // Windows line ending
<COMMENT>\n|\r           { yycolumn = 1; } // Unix or old Mac line ending
<COMMENT>.               { yycolumn++; }               // Count characters in comments


"//"            {
                    yycolumn += 2;
                    int c;
                    while ((c = input()) != '\n' && c != 0) yycolumn++;  // Read until newline or EOF
                    if (c == '\n') {
                        yycolumn = 1;
                    }
                }

.                {
                    fprintf(stderr, "Unknown character '%s' at line %d, column %d\n", yytext, yylineno, yycolumn);
                    yycolumn += yyleng;  // Update column number for unknown characters
                    return yytext[0];
                 }

%%

int yywrap() { return 1; }
