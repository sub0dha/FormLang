%{
#include "formlang.tab.h"
#include <string.h>
#include <ctype.h>

int yycolumn = 1;
%}

%option yylineno

%x COMMENT

%%

"form"           { yycolumn += yyleng; return FORM; }
"text"           { yycolumn += yyleng; return TEXT; }
"textarea"       { yycolumn += yyleng; return TEXTAREA; }
"email"          { yycolumn += yyleng; return EMAIL; }
"password"       { yycolumn += yyleng; return PASSWORD; }
"number"         { yycolumn += yyleng; return NUMBER; }
"date"           { yycolumn += yyleng; return DATE; }
"checkbox"       { yycolumn += yyleng; return CHECKBOX; }
"radio"          { yycolumn += yyleng; return RADIO; }
"dropdown"       { yycolumn += yyleng; return DROPDOWN; }
"option"         { yycolumn += yyleng; return OPTION; }
"file"           { yycolumn += yyleng; return FILEFIELD; }
"submit"         { yycolumn += yyleng; return SUBMIT; }

"required"       { yycolumn += yyleng; return REQUIRED; }
"pattern"[ \t]*"="[ \t]*  { yycolumn += yyleng; return PATTERN; }
"default"[ \t]*"="[ \t]*  { yycolumn += yyleng; return DEFAULT; }
"rows"[ \t]*"="[ \t]*     { yycolumn += yyleng; return ROWS; }
"cols"[ \t]*"="[ \t]*     { yycolumn += yyleng; return COLS; }
"min"[ \t]*"="[ \t]*      { yycolumn += yyleng; return MIN; }
"max"[ \t]*"="[ \t]*      { yycolumn += yyleng; return MAX; }

\"[0-9]{4}-[0-9]{2}-[0-9]{2}\" {
    yycolumn += yyleng;
    int len = yyleng - 2;  // remove the two quote characters
    char* temp = (char*)malloc(len + 1);
    strncpy(temp, yytext + 1, len);  // copy without first quote
    temp[len] = '\0';  // null-terminate
    yylval.str = temp;
    return DATE_STRING;
}
"accept="        { yycolumn += yyleng; return ACCEPT; }
"options="       { yycolumn += yyleng; return OPTIONS; }
"checked"        { yycolumn += yyleng; return CHECKED; }

[ \t]*\"[^\"]+\"[ \t]* {
    yycolumn += yyleng;
    char *start = strchr(yytext, '\"');
    char *end = strrchr(yytext, '\"');
    int len = end - start - 1;
    char* temp = (char*)malloc(len + 1);
    strncpy(temp, start + 1, len);
    temp[len] = '\0';
    yylval.str = temp;
    return STRING;
}

[ \t]*[0-9]+[ \t]* {
    yycolumn += yyleng;
    char *num = yytext;
    // Skip leading whitespace
    while(*num && isspace(*num)) num++;
    // Get the numeric part
    char *numEnd = num;
    while(*numEnd && isdigit(*numEnd)) numEnd++;
    // Now num points to the start of digits and numEnd to the end
    yylval.num = atoi(num);
    return NUMBER_VAL;
}

[a-zA-Z_][a-zA-Z0-9_]* {
    yycolumn += yyleng;
    yylval.str = strdup(yytext);
    return IDENTIFIER;
}

"{"             { yycolumn += yyleng; return LBRACE; }
"}"             { yycolumn += yyleng; return RBRACE; }
";"             { yycolumn += yyleng; return SEMICOLON; }
","             { yycolumn += yyleng; return COMMA; }

[ \t]+          { yycolumn += yyleng; }  // skip whitespace
[\r\n]+         { yycolumn = 1; }        // reset column on newline

"/*"            { BEGIN(COMMENT); }
<COMMENT>"*/"   { BEGIN(INITIAL); }
<COMMENT>\r\n   { yycolumn = 1; }
<COMMENT>\n|\r  { yycolumn = 1; }
<COMMENT>.      { yycolumn++; }

"//"            {
    yycolumn += 2;
    int c;
    while ((c = input()) != '\n' && c != 0) yycolumn++;
    if (c == '\n') yycolumn = 1;
}

.               {
    fprintf(stderr, "Unknown character '%s' at line %d, column %d\n",
            yytext, yylineno, yycolumn);
    yycolumn += yyleng;
    return yytext[0];
}

%%

int yywrap() { return 1; }
