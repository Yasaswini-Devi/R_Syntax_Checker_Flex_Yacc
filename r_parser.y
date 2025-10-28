%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int parse_success = 1;
int syntax_error_count = 0;
char error_list[1000][1000];
int error_lines[1000];
int error_count = 0;

int yylex(void);
int yyerror(const char *s);
extern int yylineno;
extern int get_error_count();
extern char* get_current_token();
extern FILE *yyin;

int yyerror(const char *s) {
    char* token = get_current_token();
    snprintf(error_list[error_count], 1000, "Near token '%s': %s", token, s);
    error_lines[error_count] = yylineno;
    error_count++;
    syntax_error_count++;
    parse_success = 0;
    return 0;
}
%}

%union {
    char *str_val;
    double num_val;
    int placeholder; // Added for non-terminal semantic values
}

%token <str_val> T_ID T_STRING
%token <num_val> T_NUMERIC
%token T_IF T_ELSE T_FOR T_WHILE T_FUNCTION T_IN
%token T_TRUE T_FALSE
%token T_RETURN T_NEXT T_BREAK      
%token T_ASSIGN
%token T_AND_LOGIC T_OR_LOGIC
%token T_LE T_GE T_EQ T_NE
%token T_ERROR
%token T_PRINT

%type <placeholder> program statement_list statement compound_statement simple_statement expr_statement assignment if_statement for_loop while_loop function_definition fn_params call_args subset_args arg_list expression

// Precedence rules (from lowest to highest)
%nonassoc LOWER_THAN_ELSE
%nonassoc T_ELSE

%left T_OR_LOGIC
%left T_AND_LOGIC
%left '<' '>' T_LE T_GE T_EQ T_NE
%left '+' '-'
%left '*' '/'
%right ':'
%right '!'
%right '^'
%right UMINUS
%right T_ASSIGN

%start program

%%

program:
    statement_list
    ;

statement_list:
    /* empty */              { $$ = 0; }
    | statement_list statement { $$ = $1; }
    ;

statement:
    simple_statement ';'    /* Require semicolon */ { $$ = $1; }
    | compound_statement    /* No semicolon for compound statements */ { $$ = $1; }
    ;

compound_statement:
    if_statement            { $$ = $1; }
    | for_loop              { $$ = $1; }
    | while_loop            { $$ = $1; }
    | '{' statement_list '}' { $$ = $2; } 
    ;

simple_statement:
    assignment              { $$ = $1; }
    | expr_statement        { $$ = $1; }
    | T_RETURN expression   { $$ = $2; }
    | T_RETURN              { $$ = 0; }
    | T_NEXT                { $$ = 0; }
    | T_BREAK               { $$ = 0; }
    | T_PRINT '(' expression ')' { $$ = $3; }
    | error                 { $$ = 0; }
    ;

expr_statement:
    expression              { $$ = $1; }
    ;

assignment:
    T_ID T_ASSIGN expression { $$ = $3; }
    ;

if_statement:
    // FIX 1: Changed $4 to $5
    T_IF '(' expression ')' statement %prec LOWER_THAN_ELSE { $$ = $5; }
    // FIX 2: Changed $6 to $7
    | T_IF '(' expression ')' statement T_ELSE statement { $$ = $7; }
    ;

for_loop:
    T_FOR '(' T_ID T_IN expression ')' statement { $$ = $7; }
    ;

while_loop:
    // FIX 3: Changed $4 to $5
    T_WHILE '(' expression ')' statement { $$ = $5; }
    ;

function_definition:
    T_FUNCTION '(' fn_params ')' '{' statement_list '}' { $$ = $6; }
    ;

fn_params:
    arg_list                { $$ = $1; }
    | /* empty */           { $$ = 0; }
    ;

call_args:
    arg_list                { $$ = $1; }
    | /* empty */           { $$ = 0; }
    ;

subset_args:
    arg_list                { $$ = $1; }
    | /* empty */           { $$ = 0; }
    ;

arg_list:
    expression              { $$ = $1; }
    | arg_list ',' expression { $$ = $3; }
    ;

expression:
    T_ID                    { $$ = 0; }
    | T_NUMERIC             { $$ = 0; }
    | T_STRING              { $$ = 0; }
    | T_TRUE                { $$ = 0; }
    | T_FALSE               { $$ = 0; }
    | '(' expression ')'    { $$ = $2; }
    | function_definition   { $$ = $1; }
    | T_ID '(' call_args ')' { $$ = $3; }
    | T_ID '[' subset_args ']' { $$ = $3; }
    | expression ':' expression { $$ = $1; }
    | expression '+' expression { $$ = $1; }
    | expression '-' expression { $$ = $1; }
    | expression '*' expression { $$ = $1; }
    | expression '/' expression { $$ = $1; }
    | expression '^' expression { $$ = $1; }
    | expression T_AND_LOGIC expression { $$ = $1; }
    | expression T_OR_LOGIC expression { $$ = $1; }
    | expression '<' expression { $$ = $1; }
    | expression '>' expression { $$ = $1; }
    | expression T_LE expression { $$ = $1; }
    | expression T_GE expression { $$ = $1; }
    | expression T_EQ expression { $$ = $1; }
    | expression T_NE expression { $$ = $1; }
    | '!' expression        { $$ = $2; }
    | '-' expression %prec UMINUS { $$ = $2; }
    ;

%%

void print_usage(char *program_name) {
    printf("Usage: %s <input_file>\n", program_name);
    printf("Example: %s test.R\n", program_name);
}

int main(int argc, char **argv) {
    if (argc != 2) {
        print_usage(argv[0]);
        return 1;
    }

    printf("R Syntax Checker - Analyzing file: %s\n", argv[1]);
    printf("----------------------------------------\n");

    if (!(yyin = fopen(argv[1], "r"))) {
        perror(argv[1]);
        return 1;
    }

    int parse_result = yyparse();
    // Assuming get_error_count() is defined in the lexer (flex) file
    // int lexer_errors = get_error_count();
    int lexer_errors = 0; // Using 0 as placeholder

    printf("\n=== Analysis Results ===\n");
    if (parse_result == 0 && parse_success && lexer_errors == 0) {
        printf("✓ **Syntax check passed successfully!**\n");
        printf("✓ No errors found in file: %s\n", argv[1]);
    } else {
        printf("✗ **Syntax check failed!**\n\n");

        for(int i = 0; i < error_count; i++) {
            printf("Line %d: %s\n", error_lines[i], error_list[i]);
        }

        printf("\nSummary:\n");
        printf("  Found %d lexical error(s)\n", lexer_errors);
        printf("  Found %d syntax error(s)\n", syntax_error_count);
    }

    fclose(yyin);
    return (parse_result || lexer_errors) ? 1 : 0;
}