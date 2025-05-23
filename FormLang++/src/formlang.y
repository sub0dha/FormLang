%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>
#include <errno.h>
#include <direct.h>

extern int yycolumn;
void write_output(const char* format, ...);
char* validate_constraints(const char* field_type, const char* constraints);


void yyerror(const char *s);
int yylex();
%}

%union {
    char* str;  // For strings (labels, identifiers, patterns)
    int num;    // For numeric values (min, max, rows, cols)
}

%token <str> STRING IDENTIFIER DATE_STRING
%token <num> NUMBER_VAL
%token FORM TEXT TEXTAREA EMAIL PASSWORD NUMBER DATE CHECKBOX RADIO DROPDOWN FILEFIELD SUBMIT
%token REQUIRED PATTERN DEFAULT ROWS COLS MIN MAX ACCEPT OPTIONS CHECKED OPTION
%type <str> radio_options radio_option
%token LBRACE RBRACE SEMICOLON COMMA

%type <str> form fields field constraints constraint
%type <str> text_constraints textarea_constraints number_constraints
%type <str> email_constraints date_constraints checkbox_constraints
%type <str> radio_constraints dropdown_constraints password_constraints
%type <str> file_constraints

%%

form     : FORM STRING LBRACE fields RBRACE {
    write_output("<!DOCTYPE html>\n");
    write_output("<html>\n<head>\n");
    write_output("<title>%s</title>\n", $2);    write_output("<style>\n");
    write_output(".form-group { margin-bottom: 1rem; text-align: center; }\n");
    write_output(".form-container { max-width: 600px; margin: 2rem auto; padding: 2rem; box-shadow: 0 0 10px rgba(0,0,0,0.1); }\n");
    write_output("label { display: block; margin-bottom: .5rem; }\n");
    write_output("input, select, textarea { width: 100%; padding: 0.5rem; margin-bottom: 1rem; }\n");
    write_output("button { background: #007bff; color: white; padding: 0.5rem 2rem; border: none; border-radius: 4px; cursor: pointer; }\n");
    write_output("button:hover { background: #0056b3; }\n");
    write_output(".radio-group { display: inline-block; text-align: left; }\n");
    write_output("fieldset { border: 1px solid #ddd; padding: 1rem; margin-bottom: 1rem; }\n");
    write_output("legend { padding: 0 0.5rem; }\n");
    write_output(".radio-option { margin: 0.5rem 0; }\n");
    write_output("</style>\n");    write_output("</head>\n<body>\n");
    write_output("<div class=\"form-container\">\n");
    write_output("<form method=\"post\" enctype=\"multipart/form-data\">\n");
    write_output("<h2>%s</h2>\n", $2);    write_output("%s", $4);
    write_output("</form>\n</div>\n</body>\n</html>\n");
    free($2); free($4);
};

fields   : fields field {
    char* result = malloc(strlen($1) + strlen($2) + 1);
    strcpy(result, $1);
    strcat(result, $2);
    free($1); free($2);
    $$ = result;
}
| /* empty */ { $$ = strdup(""); };

field    : TEXT STRING IDENTIFIER text_constraints SEMICOLON {
    char buf[1024];
    snprintf(buf, sizeof(buf),
        "<div class=\"form-group\">\n"
        "  <label for=\"%s\">%s</label>\n"
        "  <input type=\"text\" id=\"%s\" name=\"%s\" %s>\n"
        "</div>\n",
        $3, $2, $3, $3, $4);
    $$ = strdup(buf);
    free($2); free($3); free($4);
}
| TEXTAREA STRING IDENTIFIER textarea_constraints SEMICOLON {
    char buf[1024];
    snprintf(buf, sizeof(buf),
        "<div class=\"form-group\">\n"
        "  <label for=\"%s\">%s</label>\n"
        "  <textarea id=\"%s\" name=\"%s\" %s></textarea>\n"
        "</div>\n",
        $3, $2, $3, $3, $4);
    $$ = strdup(buf);
    free($2); free($3); free($4);
}
| NUMBER STRING IDENTIFIER number_constraints SEMICOLON {
    char buf[1024];
    snprintf(buf, sizeof(buf),
        "<div class=\"form-group\">\n"
        "  <label for=\"%s\">%s</label>\n"
        "  <input type=\"number\" id=\"%s\" name=\"%s\" %s>\n"
        "</div>\n",
        $3, $2, $3, $3, $4);
    $$ = strdup(buf);
    free($2); free($3); free($4);
}
| EMAIL STRING IDENTIFIER email_constraints SEMICOLON {
    char buf[1024];
    snprintf(buf, sizeof(buf),
        "<div class=\"form-group\">\n"
        "  <label for=\"%s\">%s</label>\n"
        "  <input type=\"email\" id=\"%s\" name=\"%s\" %s>\n"
        "</div>\n",
        $3, $2, $3, $3, $4);
    $$ = strdup(buf);
    free($2); free($3); free($4);
}
| DATE STRING IDENTIFIER date_constraints SEMICOLON {
    char buf[1024];
    snprintf(buf, sizeof(buf),
        "<div class=\"form-group\">\n"
        "  <label for=\"%s\">%s</label>\n"
        "  <input type=\"date\" id=\"%s\" name=\"%s\" %s>\n"
        "</div>\n",
        $3, $2, $3, $3, $4);
    $$ = strdup(buf);
    free($2); free($3); free($4);
}
| CHECKBOX STRING IDENTIFIER checkbox_constraints SEMICOLON {
    char buf[1024];
    snprintf(buf, sizeof(buf),
        "<div class=\"form-group\">\n"
        "  <label>\n"
        "    <input type=\"checkbox\" id=\"%s\" name=\"%s\" %s>\n"
        "    %s\n"
        "  </label>\n"
        "</div>\n",
        $3, $3, $4, $2);
    $$ = strdup(buf);
    free($2); free($3); free($4);
}
| RADIO STRING IDENTIFIER radio_constraints LBRACE radio_options RBRACE {
    char buf[1024];
    snprintf(buf, sizeof(buf),
        "<div class=\"form-group\">\n"
        "  <fieldset>\n"
        "    <legend>%s</legend>\n"
        "    <div class=\"radio-group\" role=\"radiogroup\">\n"
        "%s"
        "    </div>\n"
        "  </fieldset>\n"
        "</div>\n",
        $2, $6);
    $$ = strdup(buf);
    free($2); free($3); free($4); free($6);
}
| DROPDOWN STRING IDENTIFIER dropdown_constraints SEMICOLON {
    char buf[1024];
    snprintf(buf, sizeof(buf),
        "<div class=\"form-group\">\n"
        "  <label for=\"%s\">%s</label>\n"
        "  <select id=\"%s\" name=\"%s\" required>%s</select>\n"
        "</div>\n",
        $3, $2, $3, $3, $4);
    $$ = strdup(buf);
    free($2); free($3); free($4);
}
| PASSWORD STRING IDENTIFIER password_constraints SEMICOLON {
    char buf[1024];
    snprintf(buf, sizeof(buf),
        "<div class=\"form-group\">\n"
        "  <label for=\"%s\">%s</label>\n"
        "  <input type=\"password\" id=\"%s\" name=\"%s\" %s>\n"
        "</div>\n",
        $3, $2, $3, $3, $4);
    $$ = strdup(buf);
    free($2); free($3); free($4);
}
| FILEFIELD STRING IDENTIFIER file_constraints SEMICOLON {
    char buf[1024];
    snprintf(buf, sizeof(buf),
        "<div class=\"form-group\">\n"
        "  <label for=\"%s\">%s</label>\n"
        "  <input type=\"file\" id=\"%s\" name=\"%s\" %s>\n"
        "</div>\n",
        $3, $2, $3, $3, $4);
    $$ = strdup(buf);
    free($2); free($3); free($4);
}
| SUBMIT STRING SEMICOLON {
    char buf[1024];
    snprintf(buf, sizeof(buf),
        "<div class=\"form-group\">\n"
        "  <button type=\"submit\">%s</button>\n"
        "</div>\n",
        $2);
    $$ = strdup(buf);
    free($2);
};

text_constraints: constraints {
    $$ = validate_constraints("text", $1);
};

radio_options : radio_options radio_option {
    char* result = malloc(strlen($1) + strlen($2) + 1);
    strcpy(result, $1);
    strcat(result, $2);
    free($1); free($2);
    $$ = result;
}
| /* empty */ { $$ = strdup(""); };

radio_option : OPTION STRING IDENTIFIER constraints SEMICOLON {
    char buf[1024];
    char *checked = strstr($4, "checked") ? " checked" : "";
    char *required = strstr($4, "required") ? " required" : "";
    snprintf(buf, sizeof(buf),
        "      <div class=\"radio-option\">\n"
        "        <input type=\"radio\" id=\"%s_%s\" name=\"%s\" value=\"%s\"%s%s>\n"
        "        <label for=\"%s_%s\">%s</label>\n"
        "      </div>\n",
        $3, $2, $3, $2, checked, required,
        $3, $2, $2);
    $$ = strdup(buf);
    free($2); free($3); free($4);
};

textarea_constraints: constraints {
    char *result = validate_constraints("textarea", $1);
    char rows[32] = "", cols[32] = "";

    if (strstr(result, "rows=")) {
        sscanf(strstr(result, "rows="), "rows=%[^ ]", rows);
    }
    if (strstr(result, "cols=")) {
        sscanf(strstr(result, "cols="), "cols=%[^ ]", cols);
    }

    $$ = result;
};

number_constraints: constraints {
    $$ = validate_constraints("number", $1);
};

email_constraints: constraints {
    $$ = validate_constraints("email", $1);
};

date_constraints: constraints {
    $$ = validate_constraints("date", $1);
};

checkbox_constraints: constraints {
    $$ = validate_constraints("checkbox", $1);
};

radio_constraints: constraints {
    $$ = validate_constraints("radio", $1);
};

dropdown_constraints: constraints {
    $$ = validate_constraints("dropdown", $1);
};

password_constraints: constraints {
    $$ = validate_constraints("password", $1);
};

file_constraints: constraints {
    $$ = validate_constraints("file", $1);
};

constraints: constraint constraints {
    char* result = malloc(strlen($1) + strlen($2) + 2);
    strcpy(result, $1);
    strcat(result, " ");
    strcat(result, $2);
    free($1); free($2);
    $$ = result;
}
| /* empty */ { $$ = strdup(""); };

constraint: REQUIRED {
    $$ = strdup("required");
}
| PATTERN STRING {
    char buf[256];
    snprintf(buf, sizeof(buf), "pattern=\"%s\"", $2);
    free($2);
    $$ = strdup(buf);
}
| DEFAULT STRING {
    char buf[256];
    snprintf(buf, sizeof(buf), "value=\"%s\"", $2);
    free($2);
    $$ = strdup(buf);
}
| MIN NUMBER_VAL {
    char buf[32];
    snprintf(buf, sizeof(buf), "min=\"%d\"", $2);
    $$ = strdup(buf);
}
| MIN DATE_STRING {
    char buf[256];
    snprintf(buf, sizeof(buf), "min=\"%s\"", $2);
    free($2);
    $$ = strdup(buf);
}
| MAX DATE_STRING {
    char buf[256];
    snprintf(buf, sizeof(buf), "max=\"%s\"", $2);
    free($2);
    $$ = strdup(buf);
}
| MAX NUMBER_VAL {
    char buf[32];
    snprintf(buf, sizeof(buf), "max=\"%d\"", $2);
    $$ = strdup(buf);
}
| ROWS NUMBER_VAL {
    char buf[32];
    snprintf(buf, sizeof(buf), "rows=\"%d\"", $2);
    $$ = strdup(buf);
}
| COLS NUMBER_VAL {
    char buf[32];
    snprintf(buf, sizeof(buf), "cols=\"%d\"", $2);
    $$ = strdup(buf);
}
| ACCEPT STRING {
    char buf[256];
    snprintf(buf, sizeof(buf), "accept=\"%s\"", $2);
    free($2);
    $$ = strdup(buf);
}
| OPTIONS STRING {
    char *str = strdup($2);
    char *token;
    char buf[1024] = "";
    char temp[256];

    token = strtok(str, ",");
    while (token != NULL) {
        char *trimmed = token;
        while (*trimmed == ' ') trimmed++;
        char *end = trimmed + strlen(trimmed) - 1;
        while (end > trimmed && *end == ' ') end--;
        *(end + 1) = '\0';

        snprintf(temp, sizeof(temp),
            "<option value=\"%s\">%s</option>\n",
            trimmed, trimmed);
        strcat(buf, temp);
        token = strtok(NULL, ",");
    }
    free(str);
    free($2);
    $$ = strdup(buf);
}
| CHECKED {
    $$ = strdup("checked");
};

%%

void yyerror(const char *s) {
    extern int yylineno;
    extern char *yytext;
    fprintf(stderr, "Syntax error at line %d, column %d: %s near '%s'\n",
            yylineno, yycolumn - strlen(yytext), s, yytext);
}

void write_output(const char* format, ...) {
    va_list args;
    va_start(args, format);
    vprintf(format, args);  // Write to stdout instead
    fflush(stdout);  // Force flush after each write
    va_end(args);
}

char* validate_constraints(const char* field_type, const char* constraints) {
    char* result = strdup(constraints);

    // Common valid constraints for all fields
    int required_valid = 1;

    // Field-specific constraint validation
    if (strcmp(field_type, "text") == 0) {
        // Text fields: required, pattern, default
        if (strstr(constraints, "rows=") || strstr(constraints, "cols=")) {
            fprintf(stderr, "Warning: 'rows' and 'cols' constraints are not valid for text fields\n");
        }
        if (strstr(constraints, "checked")) {
            fprintf(stderr, "Warning: 'checked' constraint is not valid for text fields\n");
        }
        if (strstr(constraints, "min=") || strstr(constraints, "max=")) {
            fprintf(stderr, "Warning: 'min' and 'max' constraints are not valid for text fields\n");
        }
    } else if (strcmp(field_type, "textarea") == 0) {
        // Textarea fields: required, rows, cols
        if (strstr(constraints, "checked")) {
            fprintf(stderr, "Warning: 'checked' constraint is not valid for textarea fields\n");
        }
        if (strstr(constraints, "min=") || strstr(constraints, "max=")) {
            fprintf(stderr, "Warning: 'min' and 'max' constraints are not valid for textarea fields\n");
        }
    } else if (strcmp(field_type, "number") == 0) {
        // Number fields: required, min, max
        if (strstr(constraints, "rows=") || strstr(constraints, "cols=")) {
            fprintf(stderr, "Warning: 'rows' and 'cols' constraints are not valid for number fields\n");
        }
        if (strstr(constraints, "checked")) {
            fprintf(stderr, "Warning: 'checked' constraint is not valid for number fields\n");
        }
    } else if (strcmp(field_type, "checkbox") == 0) {
        // Checkbox fields: required, checked
        if (strstr(constraints, "rows=") || strstr(constraints, "cols=")) {
            fprintf(stderr, "Warning: 'rows' and 'cols' constraints are not valid for checkbox fields\n");
        }
        if (strstr(constraints, "min=") || strstr(constraints, "max=")) {
            fprintf(stderr, "Warning: 'min' and 'max' constraints are not valid for checkbox fields\n");
        }
    } else if (strcmp(field_type, "radio") == 0) {
        // Radio fields: required
        if (strstr(constraints, "rows=") || strstr(constraints, "cols=")) {
            fprintf(stderr, "Warning: 'rows' and 'cols' constraints are not valid for radio fields\n");
        }
        if (strstr(constraints, "min=") || strstr(constraints, "max=")) {
            fprintf(stderr, "Warning: 'min' and 'max' constraints are not valid for radio fields\n");
        }
    }

    return result;
}

int main() {
    return yyparse();
}
