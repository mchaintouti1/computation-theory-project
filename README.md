This project implements a custom compiler front-end consisting of a lexical analyzer and a syntax analyzer for a small programming language.
Specifically, it includes:
A lexer written with Lex/Flex (mylexer.l) that tokenizes source code
A parser written with Yacc/Bison (myanalyzer.y) that performs syntax analysis based on a defined grammar
Supporting C source files (correct1.c, correct2.c) used as test inputs
Corresponding .la files that represent the expected lexical analysis output, used for validation and correctness checking
The analyzer reads source code, recognizes tokens, applies grammar rules, and verifies whether the input program is syntactically correct 
according to the language specification.
