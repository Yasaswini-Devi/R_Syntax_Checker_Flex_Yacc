%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "y.tab.h"
#define YY_NO_UNPUT

extern int yylineno;
extern int error_count;
char current_token[1000];
%}

%option noyywrap
%option yylineno

%%

[ \t\r]+    /* Skip whitespace */ ;

"if"        { strncpy(current_token, yytext, sizeof(current_token)); return T_IF; }
"else"      { strncpy(current_token, yytext, sizeof(current_token)); return T_ELSE; }
"for"       { strncpy(current_token, yytext, sizeof(current_token)); return T_FOR; }
"while"     { strncpy(current_token, yytext, sizeof(current_token)); return T_WHILE; }
"function"  { strncpy(current_token, yytext, sizeof(current_token)); return T_FUNCTION; }
"in"        { strncpy(current_token, yytext, sizeof(current_token)); return T_IN; }
"TRUE"      { 
    strncpy(current_token, yytext, sizeof(current_token)); 
    yylval.str_val = strdup(yytext);
    return T_TRUE; 
}
"FALSE"     { 
    strncpy(current_token, yytext, sizeof(current_token)); 
    yylval.str_val = strdup(yytext);
    return T_FALSE; 
}
"return"    { strncpy(current_token, yytext, sizeof(current_token)); return T_RETURN; }
"next"      { strncpy(current_token, yytext, sizeof(current_token)); return T_NEXT; }
"break"     { strncpy(current_token, yytext, sizeof(current_token)); return T_BREAK; }
"print"     { strncpy(current_token, yytext, sizeof(current_token)); return T_PRINT; }

"<-"        { strncpy(current_token, yytext, sizeof(current_token)); return T_ASSIGN; }
"="         { strncpy(current_token, yytext, sizeof(current_token)); return T_ASSIGN; }
"&&"        { strncpy(current_token, yytext, sizeof(current_token)); return T_AND_LOGIC; }
"||"        { strncpy(current_token, yytext, sizeof(current_token)); return T_OR_LOGIC; }
"<="        { strncpy(current_token, yytext, sizeof(current_token)); return T_LE; }
">="        { strncpy(current_token, yytext, sizeof(current_token)); return T_GE; }
"=="        { strncpy(current_token, yytext, sizeof(current_token)); return T_EQ; }
"!="        { strncpy(current_token, yytext, sizeof(current_token)); return T_NE; }

[a-zA-Z][a-zA-Z0-9._]* {
    strncpy(current_token, yytext, sizeof(current_token));
    yylval.str_val = strdup(yytext);
    return T_ID;
}

[0-9]+(\.[0-9]+)?([eE][+-]?[0-9]+)? {
    strncpy(current_token, yytext, sizeof(current_token));
    yylval.num_val = atof(yytext);
    return T_NUMERIC;
}

\"([^\\\"]|\\.)*\"  {
    strncpy(current_token, yytext, sizeof(current_token));
    yylval.str_val = strdup(yytext);
    return T_STRING;
}

\'([^\\\']|\\.)*\'  {
    strncpy(current_token, yytext, sizeof(current_token));
    yylval.str_val = strdup(yytext);
    return T_STRING;
}

"{"         { strncpy(current_token, yytext, sizeof(current_token)); return '{'; }
"}"         { strncpy(current_token, yytext, sizeof(current_token)); return '}'; }
"("         { strncpy(current_token, yytext, sizeof(current_token)); return '('; }
")"         { strncpy(current_token, yytext, sizeof(current_token)); return ')'; }
"["         { strncpy(current_token, yytext, sizeof(current_token)); return '['; }
"]"         { strncpy(current_token, yytext, sizeof(current_token)); return ']'; }
","         { strncpy(current_token, yytext, sizeof(current_token)); return ','; }
";"         { strncpy(current_token, yytext, sizeof(current_token)); return ';'; }
":"         { strncpy(current_token, yytext, sizeof(current_token)); return ':'; }
"+"         { strncpy(current_token, yytext, sizeof(current_token)); return '+'; }
"-"         { strncpy(current_token, yytext, sizeof(current_token)); return '-'; }
"*"         { strncpy(current_token, yytext, sizeof(current_token)); return '*'; }
"/"         { strncpy(current_token, yytext, sizeof(current_token)); return '/'; }
"^"         { strncpy(current_token, yytext, sizeof(current_token)); return '^'; }
"!"         { strncpy(current_token, yytext, sizeof(current_token)); return '!'; }
"<"         { strncpy(current_token, yytext, sizeof(current_token)); return '<'; }
">"         { strncpy(current_token, yytext, sizeof(current_token)); return '>'; }

#[^\n]*     ; /* Skip comments */
[\n]        ; /* Skip newlines */

.           {
    fprintf(stderr, "Lexical Error on line %d: Invalid character '%s'\n", 
            yylineno, yytext);
    error_count++;
}

%%

int get_error_count() {
    return error_count;
}

char* get_current_token() {
    return current_token;
}