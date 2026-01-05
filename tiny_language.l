%option noyywrap yylineno

%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <unistd.h>

#include "y.tab.h" 

static int column = 0;

static void count_col(void){
    column += yyleng;
} 

static void newLine(void){ 
    column = 0;
}

static void error(const char* msg, const char* lexeme, int line, int column_start){
    if(lexeme && lexeme[0] != '\0')
        fprintf(stderr, "Error at line %d, column %d: %s \"%s\"\n", line, column_start, msg, lexeme);
    else
        fprintf(stderr, "Error at line %d, column %d: %s\n", line, column_start, msg);
    exit(1);
}

extern void yyerror(const char *s);
%}

Digit [0-9]
LETTER [A-Za-z]
NUMBER {Digit}+
WHITESPACE [ \t\r]+
COMMENT "--".*

%%

{COMMENT}      { count_col(); }
{WHITESPACE}   { count_col(); }
\n             { newLine(); }

"program"      { count_col(); return PROGRAM; }
"beginprogram" { count_col(); return BEGIN_PROGRAM; }
"endprogram"   { count_col(); return END_PROGRAM; }
"integer"      { count_col(); return INTEGER; }
"array"        { count_col(); return ARRAY; }
"of"           { count_col(); return OF; }
"if"           { count_col(); return IF; }
"then"         { count_col(); return THEN; }
"endif"        { count_col(); return ENDIF; }
"else"         { count_col(); return ELSE; }
"while"        { count_col(); return WHILE; }
"loop"         { count_col(); return LOOP; }
"endloop"      { count_col(); return ENDLOOP; }
"read"         { count_col(); return READ; }
"write"        { count_col(); return WRITE; }
"and"          { count_col(); return AND; }
"or"           { count_col(); return OR; }
"not"          { count_col(); return NOT; }
"true"         { count_col(); return TRUE; }
"false"        { count_col(); return FALSE; }

"+"            { count_col(); return ADD; }
"-"            { count_col(); return SUB; }
"*"            { count_col(); return MULT; }
"/"            { count_col(); return DIV; }

"="            { count_col(); return EQ; }
"<>"           { count_col(); return NEQ; }
"<"            { count_col(); return LT; }
">"            { count_col(); return GT; }
"<="           { count_col(); return LTE; }
">="           { count_col(); return GTE; }

";"            { count_col(); return SEMICOLON; }
":"            { count_col(); return COLON; }
","            { count_col(); return COMMA; }
"("            { count_col(); return L_PAREN; }
")"            { count_col(); return R_PAREN; }
":="           { count_col(); return ASSIGN; }

{NUMBER}       { 
    count_col(); 
    return NUMBER; 
}

{Digit}({LETTER}|{Digit}|_)* { 
    error("identifier must begin with a letter", yytext, yylineno, column); 
    count_col();
     _exit(1); 
}

{LETTER}({LETTER}|{Digit}|_)*_ {
    int sc = column; 
    if (yyleng <= 8) {
        error("identifier cannot end with an underscore", yytext, yylineno, sc);
         _exit(1);
    } else {
        error("identifier length exceeds 8 characters", yytext, yylineno, sc);
         _exit(1);
    }
}

_({LETTER}|{Digit}|_)* {
    error("identifier must begin with a letter", yytext, yylineno, column);
     _exit(1);
}

{LETTER}({LETTER}|{Digit}|_)* {
    if(yyleng > 8) {
        error("identifier length exceeds 8 characters", yytext, yylineno, column);
         _exit(1);
    }
    count_col();
    return IDENT;
}

. { 
    fprintf(stderr, "Error at line %d, column %d: unrecognized symbol \"%s\"\n", yylineno, column, yytext); 
    _exit(1); 
}

%%


