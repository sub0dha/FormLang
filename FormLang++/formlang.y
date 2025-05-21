%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yycolumn;

void yyerror(const char *s);
int yylex();
%}

%union {
    char* str;  // To store string values for labels, identifiers, etc.
    int num;    // To store numeric values (like MIN, MAX)
}

%token <str> STRING IDENTIFIER
%token <num> NUMBER_VAL
%token FORM TEXT EMAIL PASSWORD NUMBER CHECKBOX RADIO SUBMIT
%token REQUIRED MIN MAX
%token LBRACE RBRACE SEMICOLON

%type <str> form fields field constraints constraint

%%

form     : FORM STRING LBRACE fields RBRACE {
                printf("<!DOCTYPE html>\n");
                printf("<html>\n<head>\n<title>%s</title>\n</head>\n<body>\n", $2);
                printf("<form>\n");
                printf("<!-- Form: %s -->\n", $2);  // $2 is STRING
                printf("%s", $4);  // $4 is fields (str)
                printf("</form>\n");
                printf("</body>\n</html>");
                free($2); free($4);
          };

fields   : fields field {
              char* result = malloc(strlen($1) + strlen($2) + 1);  // $1 and $2 are strings
              strcpy(result, $1); strcat(result, $2);
              $$ = result;  // $$ is also a string
          }
         | /* empty */ { $$ = strdup(""); };

field    : TEXT STRING IDENTIFIER constraints SEMICOLON {
                char buf[1024];
                snprintf(buf, sizeof(buf),
                    "<label for=\"%s\">%s</label>\n"
                    "<input type=\"text\" id=\"%s\" name=\"%s\" %s><br>\n",
                    $3, $2, $3, $3, $4);
                $$ = strdup(buf);  // $$ is a string containing the HTML
          }

         | EMAIL STRING IDENTIFIER constraints SEMICOLON {
                char buf[1024];
                snprintf(buf, sizeof(buf),
                    "<label for=\"%s\">%s</label>\n"
                    "<input type=\"email\" id=\"%s\" name=\"%s\" %s><br>\n",
                    $3, $2, $3, $3, $4);
                $$ = strdup(buf);  // $$ is a string containing the HTML
          }
         | PASSWORD STRING IDENTIFIER constraints SEMICOLON {
                char buf[1024];
                snprintf(buf, sizeof(buf),
                    "<label for=\"%s\">%s</label>\n"
                    "<input type=\"password\" id=\"%s\" name=\"%s\" %s><br>\n",
                    $3, $2, $3, $3, $4);
                $$ = strdup(buf);  // $$ is a string containing the HTML
          }
         | NUMBER STRING IDENTIFIER constraints SEMICOLON {
                char buf[1024];
                snprintf(buf, sizeof(buf),
                    "<label for=\"%s\">%s</label>\n"
                    "<input type=\"number\" id=\"%s\" name=\"%s\" %s><br>\n",
                    $3, $2, $3, $3, $4);
                $$ = strdup(buf);  // $$ is a string containing the HTML
          }
         | CHECKBOX STRING IDENTIFIER constraints SEMICOLON {
                char buf[1024];
                snprintf(buf, sizeof(buf),
                    "<label><input type=\"checkbox\" name=\"%s\" %s> %s</label><br>\n",
                    $3, $4, $2);
                $$ = strdup(buf);  // $$ is a string containing the HTML
          }

         | RADIO STRING IDENTIFIER constraints SEMICOLON {
            char buf[1024];
            snprintf(buf, sizeof(buf),
                "<label><input type=\"radio\" name=\"%s\" %s> %s</label><br>\n",
                $3, $4, $2);
            $$ = strdup(buf);
         }

         | SUBMIT STRING SEMICOLON {
                char buf[1024];
                snprintf(buf, sizeof(buf),
                    "<button type=\"submit\">%s</button>\n", $2);
                $$ = strdup(buf);
          }
         | SUBMIT STRING IDENTIFIER constraints SEMICOLON {
                char buf[1024];
                snprintf(buf, sizeof(buf),
                    "<button type=\"submit\" name=\"%s\" %s>%s</button><br>\n", $3, $4, $2);
                $$ = strdup(buf);  // $$ is a string containing the HTML
          };

constraints : constraint constraints {
                char* result = malloc(strlen($1) + strlen($2) + 2);  // $1 and $2 are strings
                strcpy(result, $1); strcat(result, " "); strcat(result, $2);
                $$ = result;  // $$ is a string
             }
            | /* empty */ { $$ = strdup(""); };

constraint  : REQUIRED     { $$ = strdup("required"); }  // $$ is a string
            | MIN NUMBER_VAL {
                char buffer[32];
                sprintf(buffer, "min=\"%d\"", $2);  // $2 is NUM (NUMBER_VAL)
                $$ = strdup(buffer);  // $$ is a string
              }
            | MAX NUMBER_VAL {
                char buffer[32];
                sprintf(buffer, "max=\"%d\"", $2);  // $2 is NUM (NUMBER_VAL)
                $$ = strdup(buffer);  // $$ is a string
              };

%%

void yyerror(const char *s) {
    extern int yylineno;
    extern char *yytext;
    fprintf(stderr, "Syntax error at line %d, column %d: : %s near '%s'\n", yylineno, yycolumn - strlen(yytext), s, yytext);
}


int main() {
    return yyparse();
}
