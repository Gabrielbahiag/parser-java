# Componente: Analisador Léxico

[◄ Voltar ao índice](README.md)

Este documento descreve a **camada de Análise Léxica** — o reconhecimento de lexemas e
a geração de tokens a partir das regras de expressão regular definidas em
`Scanner.flex`. A leitura de caracteres e o controle de posição estão em
[scanner.md](scanner.md).

> A descrição abaixo usa como referência o **Roteiro08** (versão completa e
> consistente). As diferenças entre roteiros estão em
> [evolucao-roteiros.md](evolucao-roteiros.md).

---

## 1. O que é um token aqui

Cada lexema reconhecido vira um `java_cup.runtime.Symbol`, construído com:

- uma **constante de tipo** definida em `sym.java` (ex.: `sym.SOMA`, `sym.NUM`), e
- opcionalmente um **valor** (atributo) — por exemplo, o valor numérico de um `NUM` ou
  o texto de um `IDENT`.

```jflex
"+"        { return new Symbol(sym.SOMA); }                  // token sem valor
{IDENT}    { return new Symbol(sym.IDENT, yytext()); }       // token com valor String
[0-9]+     { return new Symbol(sym.NUM, Double.valueOf(yytext())); } // valor Double
```

---

## 2. Macros (definições léxicas)

A partir do Roteiro 02, o `Scanner.flex` define **macros** reutilizáveis:

```jflex
letra  = [a-zA-Z]
digito = [0-9]
IDENT  = {letra}({letra}|{digito})*
```

| Macro | Expressão regular | Significado |
|-------|-------------------|-------------|
| `letra` | `[a-zA-Z]` | Uma letra maiúscula ou minúscula. |
| `digito` | `[0-9]` | Um dígito decimal. |
| `IDENT` | `letra (letra \| digito)*` | Identificador: começa por letra, seguido de letras/dígitos. |

---

## 3. Tabela de tokens (Roteiro08)

### 3.1 Operadores e pontuação

| Lexema | Token (`sym`) | Categoria |
|--------|---------------|-----------|
| `+` | `SOMA` | Operador aritmético |
| `-` | `SUB` | Operador aritmético (binário e unário) |
| `*` | `MULT` | Operador aritmético |
| `/` | `DIV` | Operador aritmético |
| `%` | `MOD` | Operador aritmético (resto) |
| `=` | `IGUAL` | Atribuição |
| `;` | `PTVIRG` | Fim de instrução |
| `,` | `VIRG` | Separador de identificadores |
| `.` | `PTO` | Acesso a campo (designator) |
| `(` | `ABRE_PARENT` | Delimitador |
| `)` | `FECHA_PARENT` | Delimitador |
| `[` | `ABRE_COLCH` | Índice de vetor |
| `]` | `FECHA_COLCH` | Índice de vetor |
| `{` | `ABRE_CHAVE` | Início de bloco |
| `}` | `FECHA_CHAVE` | Fim de bloco |

### 3.2 Palavras reservadas

| Lexema | Token (`sym`) | Uso |
|--------|---------------|-----|
| `int` | `INT` | Tipo inteiro |
| `float` | `FLOAT` | Tipo de ponto flutuante |
| `if` | `IF` | Condicional |
| `else` | `ELSE` | Alternativa do condicional |
| `while` | `WHILE` | Laço |

### 3.3 Literais e identificadores

| Lexema (regex) | Token (`sym`) | Valor associado |
|----------------|---------------|-----------------|
| `{IDENT}` | `IDENT` | `String` (o texto, via `yytext()`) |
| `[0-9]+"."[0-9]+` | `NUM` | `Double` (literal de ponto flutuante) |
| `[0-9]+` | `NUM` | `Double` (literal inteiro, convertido para Double) |

> Nas versões iniciais (base, Roteiro01), `NUM` carregava `Integer`. A partir do
> Roteiro03 o tipo passa a ser `Double` no parser, e o Roteiro08 adiciona a regra de
> literal float `[0-9]+"."[0-9]+`.

---

## 4. Espaços, quebras de linha e comentários

```jflex
" " | \n | \r | \r\n | \t   { }   // descartados — não geram token
```

- **Espaços e tabulações** são ignorados.
- **Quebras de linha** (`\n`, `\r`, `\r\n`) são ignoradas (mas atualizam o contador de
  linha — ver [scanner.md](scanner.md#4-controle-de-posição-linha-e-coluna)).
- **Comentários:** ⚠️ a linguagem **não possui** sintaxe de comentários — não há regra
  léxica para `//`, `/* */` ou similar. Inserir um comentário no código-fonte cairia na
  regra de caractere inválido. Listado em
  [limitacoes-e-referencias.md](limitacoes-e-referencias.md).

---

## 5. Palavras reservadas vs. identificadores (ordem importa)

Palavras reservadas como `if`, `else`, `while`, `int`, `float` também casariam com a
macro `{IDENT}`. A desambiguação se dá por **duas regras do JFlex** combinadas:

1. **Maior correspondência** (*longest match*): `ifx` casa inteiro com `{IDENT}`,
   porque é um lexema maior que `if`.
2. **Ordem das regras** para empates de tamanho: as regras de palavras reservadas
   aparecem **antes** da regra `{IDENT}` no arquivo. Assim, para o lexema exato `if`,
   vence a regra `"if"` (declarada primeiro).

```jflex
"if"     { return new Symbol(sym.IF); }      // ← deve vir ANTES
"int"    { return new Symbol(sym.INT); }
"float"  { return new Symbol(sym.FLOAT); }
{IDENT}  { return new Symbol(sym.IDENT, yytext()); }  // ← depois
```

| Entrada | Token resultante | Motivo |
|---------|------------------|--------|
| `if` | `IF` | Casa exatamente a regra de palavra reservada (declarada antes). |
| `ifx` | `IDENT` (`"ifx"`) | *Longest match* prefere o lexema maior. |
| `int1` | `IDENT` (`"int1"`) | Idem. |

---

## 6. Tratamento de erros léxicos

A última regra captura **qualquer caractere** não reconhecido pelas regras anteriores:

```jflex
[^]   { return new Symbol(sym.EOF); }                          // Roteiro08
[^]   { return new Symbol(sym.EOF, yyline, yycolumn, yytext()); } // base/Roteiro01–03,09
```

> ⚠️ **Comportamento real (e limitação):** em vez de emitir uma mensagem de "erro
> léxico" e tentar recuperação, o scanner trata o caractere inválido **retornando
> `sym.EOF`**. Na prática, isso faz o parser interpretar como fim de entrada — a
> análise é **encerrada** ao encontrar o primeiro caractere desconhecido (por exemplo,
> `@` ou `#`). As versões base/iniciais ao menos **anexam a posição e o texto** ao
> `Symbol` (`yyline`, `yycolumn`, `yytext()`), o que poderia ser usado para um
> diagnóstico — mas o `Main` atual não imprime esses dados.

Esse é um ponto explícito de **trabalho futuro**: substituir por uma regra que reporte
`linha:coluna` e o caractere ofensor, sem encerrar prematuramente. Veja
[limitacoes-e-referencias.md](limitacoes-e-referencias.md).

---

## 7. Relação com `sym.java`

`sym.java` é **gerado pelo CUP** a partir dos `terminal` declarados em `Parser.cup`. Ele
contém uma constante inteira para cada terminal:

```java
public class sym {
    public static final int SOMA = 2;
    public static final int NUM  = 8;
    public static final int IDENT = 9;
    // ... etc. (valores ilustrativos)
    public static final int EOF  = 0;
}
```

É o **contrato compartilhado**: o `Scanner.flex` referencia `sym.SOMA`, `sym.NUM`, …, e
o parser usa as mesmas constantes para casar os tokens com a gramática. Por isso, **todo
terminal usado no scanner precisa estar declarado no `Parser.cup`** — caso contrário a
compilação falha (a constante não existirá em `sym.java`).

---

## Próximo documento

- [parser.md](parser.md) — a gramática que consome esses tokens.
