import java_cup.runtime.Symbol;
%%
%class Scanner
%cup
%unicode
%line
%column

letra  = [a-zA-Z]
digito = [0-9]
IDENT  = {letra}({letra}|{digito})*

%%
" " | \n | \r | \r\n | \t { }
"+" { return new Symbol(sym.SOMA); }
"-" { return new Symbol(sym.SUB); }
"*" { return new Symbol(sym.MULT); }
"/" { return new Symbol(sym.DIV); }
"%" { return new Symbol(sym.MOD); }
";" { return new Symbol(sym.PTVIRG); }
"(" { return new Symbol(sym.ABRE_PARENT); }
")" { return new Symbol(sym.FECHA_PARENT); }
"." { return new Symbol(sym.PTO); }
"[" { return new Symbol(sym.ABRE_COLCH); }
"]" { return new Symbol(sym.FECHA_COLCH); }
"{" { return new Symbol(sym.ABRE_CHAVE); }
"}" { return new Symbol(sym.FECHA_CHAVE); }
"," { return new Symbol(sym.VIRG); }
"=" { return new Symbol(sym.IGUAL); }
"if" { return new Symbol(sym.IF); }
"else" { return new Symbol(sym.ELSE); }
"while" { return new Symbol(sym.WHILE); }
"int" { return new Symbol(sym.INT); }
"float" { return new Symbol(sym.FLOAT); }
{IDENT} { return new Symbol(sym.IDENT, yytext()); }
[0-9]+"."[0-9]+ { return new Symbol(sym.NUM, Double.valueOf(yytext())); }
[0-9]+ { return new Symbol(sym.NUM, Double.valueOf(yytext())); }
[^] { return new Symbol(sym.EOF); }