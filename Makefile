# Makefile for NL2SQL Compiler Project on Windows

# Compiler
CC = gcc

# Flex and Bison
FLEX = win_flex
BISON = win_bison

# Output executable
TARGET = nl2sql.exe

# Source files
LEX_SRC = lex.l
YACC_SRC = yacc.y
MAIN_SRC = main.c

# Generated files
LEX_OUT = lex.yy.c
YACC_OUT = yacc.tab.c
YACC_HEADER = yacc.tab.h

# Flags (suppress Flex warnings)
CFLAGS = -Wall -Wno-unused-function

# Default target
all: $(TARGET)

# Build executable
$(TARGET): $(LEX_OUT) $(YACC_OUT) $(MAIN_SRC)
	$(CC) $(CFLAGS) $(MAIN_SRC) $(LEX_OUT) $(YACC_OUT) -o $(TARGET)

# Generate parser
$(YACC_OUT) $(YACC_HEADER): $(YACC_SRC)
	$(BISON) -d $(YACC_SRC)

# Generate lexer
$(LEX_OUT): $(LEX_SRC) $(YACC_HEADER)
	$(FLEX) $(LEX_SRC)

# Clean generated files
clean:
	del /Q $(LEX_OUT) $(YACC_OUT) $(YACC_HEADER) $(TARGET)