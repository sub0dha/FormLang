%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void yyerror(const char *s);
int yylex();

%}

%union {
    char* str;
    int num;
}

%token <str> STRING IDENTIFIER
%token <num> NUMBER_VAL
%token FORM TEXT EMAIL PASSWORD NUMBER CHECKBOX SUBMIT
%token REQUIRED MIN MAX
%token LBRACE RBRACE SEMICOLON

%%

form     : FORM STRING LBRACE fields RBRACE {
              printf("<form>\n");
              printf("<!-- Form: %s -->\n", $2);
              printf("%s", $4);
              printf("</form>\n");
          };

fields   : fields field {
              char* result = malloc(strlen($1) + strlen($2) + 1);
              strcpy(result, $1); strcat(result, $2);
              $$ = result;
          }
         | /* empty */ { $$ = strdup(""); };

field    : TEXT STRING IDENTIFIER constraints SEMICOLON {
              printf("<label>%s</label>\n", $2);
              printf("<input type=\"text\" name=\"%s\" %s>\n", $3, $4);
              $$ = strdup("");
          }
         | EMAIL STRING IDENTIFIER constraints SEMICOLON {
              printf("<label>%s</label>\n", $2);
              printf("<input type=\"email\" name=\"%s\" %s>\n", $3, $4);
              $$ = strdup("");
          }
         | PASSWORD STRING IDENTIFIER constraints SEMICOLON {
              printf("<label>%s</label>\n", $2);
              printf("<input type=\"password\" name=\"%s\" %s>\n", $3, $4);
              $$ = strdup("");
          }
         | NUMBER STRING IDENTIFIER constraints SEMICOLON {
              printf("<label>%s</label>\n", $2);
              printf("<input type=\"number\" name=\"%s\" %s>\n", $3, $4);
              $$ = strdup("");
          }
         | CHECKBOX STRING IDENTIFIER constraints SEMICOLON {
              printf("<label><input type=\"checkbox\" name=\"%s\" %s> %s</label>\n", $3, $4, $2);
              $$ = strdup("");
          }
         | SUBMIT STRING SEMICOLON {
              printf("<button type=\"submit\">%s</button>\n", $2);
              $$ = strdup("");
          };

constraints : constraint constraints {
                char* result = malloc(strlen($1) + strlen($2) + 2);
                strcpy(result, $1); strcat(result, " "); strcat(result, $2);
                $$ = result;
             }
            | /* empty */ { $$ = strdup(""); };

constraint  : REQUIRED     { $$ = strdup("required"); }
            | MIN NUMBER_VAL {
                char buffer[32];
                sprintf(buffer, "min=\"%d\"", $2);
                $$ = strdup(buffer);
              }
            | MAX NUMBER_VAL {
                char buffer[32];
                sprintf(buffer, "max=\"%d\"", $2);
                $$ = strdup(buffer);
              };

%%

void yyerror(const char *s) {
    fprintf(stderr, "Parse error: %s\n", s);
}
