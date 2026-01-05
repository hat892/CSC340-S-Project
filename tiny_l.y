%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yylex();
extern int yylineno;

void yyerror(const char *s);
%}

%token PROGRAM BEGIN_PROGRAM END_PROGRAM INTEGER ARRAY OF
%token IF THEN ENDIF ELSE WHILE LOOP ENDLOOP
%token READ WRITE AND OR NOT TRUE FALSE
%token SUB ADD MULT DIV EQ NEQ LT GT LTE GTE
%token SEMICOLON COLON COMMA L_PAREN R_PAREN ASSIGN
%token IDENT NUMBER

%start program

%left OR
%left AND
%left EQ NEQ LT LTE GT GTE
%left ADD SUB
%left MULT DIV
%right NOT
%right UMINUS

%%

program:
    PROGRAM IDENT SEMICOLON decl_list BEGIN_PROGRAM stmt_list END_PROGRAM
        { printf("program -> PROGRAM IDENT SEMICOLON decl_list BEGIN_PROGRAM stmt_list END_PROGRAM\n"); }
    ;

decl_list:
      decl_list decl
        { printf("decl_list -> decl_list decl\n"); }
    | /* empty */
        { printf("decl_list -> empty\n"); }
    ;


decl:
      IDENT COLON array_type SEMICOLON
        { printf("decl -> IDENT COLON array_type SEMICOLON\n"); }
    | IDENT COLON simple_type SEMICOLON
        { printf("decl -> IDENT COLON simple_type SEMICOLON\n"); }
    | ident_list COLON simple_type SEMICOLON
        { printf("decl -> ident_list COLON simple_type SEMICOLON\n"); }
    | IDENT error SEMICOLON
     {
       yyerror("Invalid declaration"); 
        yyerrok; }


    ;



array_type:
      ARRAY L_PAREN NUMBER R_PAREN OF INTEGER
        { printf("array_type -> ARRAY ( NUMBER ) OF INTEGER\n"); }
    ;

simple_type:
      INTEGER
        { printf("simple_type -> INTEGER\n"); }
    ;

ident_list:
      IDENT COMMA IDENT
        { printf("ident_list -> IDENT COMMA IDENT\n"); }
    | ident_list COMMA IDENT
        { printf("ident_list -> ident_list COMMA IDENT\n"); }
    ;


stmt_list:
      stmt_list stmt
        { printf("stmt_list -> stmt_list stmt\n"); }
    | stmt
        { printf("stmt_list -> stmt\n"); }
    ;

stmt:
      assign_stmt
        { printf("stmt -> assign_stmt\n"); }
    | if_stmt
        { printf("stmt -> if_stmt\n"); }
    | while_stmt
        { printf("stmt -> while_stmt\n"); }
    | read_stmt
        { printf("stmt -> read_stmt\n"); }
    | write_stmt
        { printf("stmt -> write_stmt\n"); }
   
;

assign_stmt:
      IDENT ASSIGN expr SEMICOLON
        { printf("assign_stmt -> IDENT ASSIGN expr SEMICOLON\n"); }
    | array_access ASSIGN expr SEMICOLON
        { printf("assign_stmt -> array_access ASSIGN expr SEMICOLON\n"); }
    | IDENT error NUMBER SEMICOLON
        {
            yyerror("':=' expected");
            yyerrok;
        }
    ;

array_access:
      IDENT L_PAREN expr R_PAREN
        { printf("array_access -> IDENT ( expr )\n"); }
    ;

if_stmt:
      IF bool_expr THEN stmt_list ENDIF SEMICOLON
        { printf("if_stmt -> IF bool_expr THEN stmt_list ENDIF SEMICOLON\n"); }
    | IF bool_expr THEN stmt_list ELSE stmt_list ENDIF SEMICOLON
        { printf("if_stmt -> IF bool_expr THEN stmt_list ELSE stmt_list ENDIF SEMICOLON\n"); }
    ;

while_stmt:
      WHILE bool_expr LOOP stmt_list ENDLOOP SEMICOLON
        { printf("while_stmt -> WHILE bool_expr LOOP stmt_list ENDLOOP SEMICOLON\n"); }
    ;

read_stmt:
      READ read_list SEMICOLON
        { printf("read_stmt -> READ read_list SEMICOLON\n"); }
    ;

read_list:
      IDENT
        { printf("read_list -> IDENT\n"); }
    | read_list COMMA IDENT
        { printf("read_list -> read_list COMMA IDENT\n"); }
    ;

write_stmt:
      WRITE write_list SEMICOLON
        { printf("write_stmt -> WRITE write_list SEMICOLON\n"); }
    ;

write_list:
      IDENT
        { printf("write_list -> IDENT\n"); }
    | write_list COMMA IDENT
        { printf("write_list -> write_list COMMA IDENT\n"); }
    ;

bool_expr:
      bool_expr OR bool_factor
        { printf("bool_expr -> bool_expr OR bool_factor\n"); }
    | bool_expr AND bool_factor
        { printf("bool_expr -> bool_expr AND bool_factor\n"); }
    | NOT bool_expr %prec NOT
        { printf("bool_expr -> NOT bool_expr\n"); }
    | bool_factor
        { printf("bool_expr -> bool_factor\n"); }
    ;

bool_factor:
      TRUE
        { printf("bool_factor -> TRUE\n"); }
    | FALSE
        { printf("bool_factor -> FALSE\n"); }
    | expr relop expr
        { printf("bool_factor -> expr relop expr\n"); }
    ;

relop:
      EQ
        { printf("relop -> EQ\n"); }
    | NEQ
        { printf("relop -> NEQ\n"); }
    | LT
        { printf("relop -> LT\n"); }
    | GT
        { printf("relop -> GT\n"); }
    | LTE
        { printf("relop -> LTE\n"); }
    | GTE
        { printf("relop -> GTE\n"); }
    ;

expr:
      expr ADD factor
        { printf("expr -> expr ADD factor\n"); }
    | expr SUB factor
        { printf("expr -> expr SUB factor\n"); }
    | expr MULT factor
        { printf("expr -> expr MULT factor\n"); }
    | expr DIV factor
        { printf("expr -> expr DIV factor\n"); }
    | SUB factor %prec UMINUS
        { printf("expr -> SUB factor\n"); }
    | factor
        { printf("expr -> factor\n"); }
    ;

factor:
      NUMBER
        { printf("factor -> NUMBER\n"); }
    | IDENT
        { printf("factor -> IDENT\n"); }
    | array_access
        { printf("factor -> array_access\n"); }
    | L_PAREN expr R_PAREN
        { printf("factor -> ( expr )\n"); }
    ;
%%

void yyerror(const char *s) {
    fprintf(stderr, "Syntax error at line %d: %s\n", yylineno, s);
}

int main(void) {
    yyparse();
    return 0;
}
