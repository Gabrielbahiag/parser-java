import java_cup.runtime.Symbol;

%%

%class Scanner
%cup
%unicode
%line
%column

%%

/* Ignorar espaços em branco e quebras de linha */
" "          { /* despreza */ }
\n|\r|\r\n   { /* despreza */ }
\t           { /* despreza */ }

/* Operadores e Símbolos do Roteiro 1 */
"+"          { return new Symbol(sym.SOMA); }
"-"          { return new Symbol(sym.SUB); }
"*"          { return new Symbol(sym.MULT); }
"/"          { return new Symbol(sym.DIV); }
"%"          { return new Symbol(sym.MOD); }
";"          { return new Symbol(sym.PTVIRG); }
"("          { return new Symbol(sym.ABRE_PARENT); }
")"          { return new Symbol(sym.FECHA_PARENT); }

/* Números inteiros */
[0-9]+       { return new Symbol(sym.NUM, Integer.valueOf(yytext())); }

/* Tratamento de caractere inválido */
[^]          { return new Symbol(sym.EOF, yyline, yycolumn, yytext()); }