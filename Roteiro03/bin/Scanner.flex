import java_cup.runtime.Symbol;

%%

%class Scanner
%cup
%unicode
%line
%column

/* Definições de Macros */
letra  = [a-zA-Z]
digito = [0-9]
IDENT  = {letra}({letra}|{digito})*

%%

/* Ignorar espaços em branco */
" "          { /* despreza */ }
\n|\r|\r\n   { /* despreza */ }
\t           { /* despreza */ }

/* Operadores Aritméticos */
"+"          { return new Symbol(sym.SOMA); }
"-"          { return new Symbol(sym.SUB); }
"*"          { return new Symbol(sym.MULT); }
"/"          { return new Symbol(sym.DIV); }
"%"          { return new Symbol(sym.MOD); }
";"          { return new Symbol(sym.PTVIRG); }
"("          { return new Symbol(sym.ABRE_PARENT); }
")"          { return new Symbol(sym.FECHA_PARENT); }
"."          { return new Symbol(sym.PTO); }
"["          { return new Symbol(sym.ABRE_COLCH); }
"]"          { return new Symbol(sym.FECHA_COLCH); }
","          { return new Symbol(sym.VIRG); }

/* KEY WORDS */
"if"         { return new Symbol(sym.IF); }
"int"        { return new Symbol(sym.INT); }
"float"      { return new Symbol(sym.FLOAT); }

/* Identificadores e Números */
{IDENT}      { return new Symbol(sym.IDENT, yytext()); }
[0-9]+       { return new Symbol(sym.NUM, Integer.valueOf(yytext())); }

[^]          { return new Symbol(sym.EOF, yyline, yycolumn, yytext()); }