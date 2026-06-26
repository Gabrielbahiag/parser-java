# Evolução do Projeto (Roteiro a Roteiro)

[◄ Voltar ao índice](README.md)

O projeto foi construído de forma **incremental**: cada `RoteiroNN` parte do anterior e
adiciona um recurso da linguagem ou da análise. Este documento registra **o que muda em
cada etapa**, usando as pastas `bin/`+`bin1/` (linha de base) e `Roteiro01`…`Roteiro09`
como referência.

> As pastas `bin/` e `bin1/` na raiz são **idênticas entre si** e correspondem à **linha
> de base** (mesmos `Scanner.flex`, `Parser.cup`, `Main.java` e `teste.txt` do
> Roteiro01).

---

## 1. Tabela comparativa

| Recurso | Base / R01 | R02 | R03 | R04–R06 | R07 | R08 | R09 |
|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Operadores aritméticos `+ - * / %` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Parênteses e `;` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Avaliação de expressões | ✅ (Integer) | ✅ (Double) | ✅ | ✅ | ✅ | ✅ | ✅ |
| `IDENT` (identificadores) | ❌ | ✅ | ✅ | ✅ | ✅ | ✅ | ⚠️ |
| `.` `[` `]` (designator/vetor) | ❌ | ✅ | ✅ | ✅ | ✅ | ✅ | ⚠️ |
| Palavra reservada `if` | ❌ | ✅ | ✅ | ✅ | ✅ | ✅ | ⚠️ |
| Tipos `int`/`float`, `varDecl`, `=`, `,`, `{ }` | ❌ | ❌ | ✅ | ✅ | ✅ | ✅ | ⚠️ |
| `TabelaSimbolos` (declara/verifica) | ❌ | ❌ | ✅ (HashMap) | ✅ | ✅ | ✅ | ✅ (pilha) |
| `if`/`else` | ❌ | ❌ | ❌ | ❌ | ✅ | ✅ | ✅ |
| `while` | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ | ✅ |
| Literais `float` (`3.14`) | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ | ❌ |
| Escopos aninhados (`entrar/sairEscopo`) | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Declarações `precedence` (CUP) | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Consistência Scanner ↔ Parser | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ⚠️ **bug** |

Legenda: ✅ presente · ❌ ausente · ⚠️ **presente no `Parser.cup` mas não no
`Scanner.flex`** do Roteiro09 (ver Seção 11).

---

## 2. Base / Roteiro01 — Calculadora aritmética

**Escopo:** uma calculadora que avalia expressões aritméticas inteiras terminadas em
`;`.

- **Tokens:** `+ - * / % ; ( )` e inteiros (`[0-9]+` → `NUM` como `Integer`).
- **Gramática:** `expr_list → expr_part → expr/term/factor`. Precedência pela estrutura.
- **Ação:** `expr_part ::= expr:e PTVIRG {: System.out.println("Resultado = " + e); :}`.
- **Sem** identificadores, sem tabela de símbolos.

```jflex
[0-9]+ { return new Symbol(sym.NUM, Integer.valueOf(yytext())); }
```

---

## 3. Roteiro02 — Identificadores, vetores e `if`

**Novidades:**

- Macros `letra`, `digito`, `IDENT` no `Scanner.flex`.
- Novos tokens: `.` (`PTO`), `[` (`ABRE_COLCH`), `]` (`FECHA_COLCH`), palavra reservada
  `if` (`IF`).
- Não-terminal `designator` (variáveis e acesso a vetor/campo).
- `expr/term/factor` passam a usar `Double`.
- **`parser code`** com `obterNovoIndice()`: recuperação **semântica interativa** —
  se um índice de vetor for negativo, pede um novo índice pelo teclado.

```cup
designator ::= IDENT {: RESULT = 1.0; :}            // sem tabela ainda: simula 1.0
   | designator PTO IDENT {: RESULT = 1.0; :}
   | designator ABRE_COLCH expr:e FECHA_COLCH {:
        if (e < 0) { int novo = parser.obterNovoIndice(); /* ... */ }
        RESULT = 1.0;
     :};
```

> Ainda **não há tabela de símbolos**: qualquer variável é "aceita" e simula valor
> `1.0`.

---

## 4. Roteiro03 — Tipos e Tabela de Símbolos

**Novidades (grande salto):**

- Introdução de **`TabelaSimbolos.java`** (HashMap plano nome → tipo).
- Estrutura de programa: `program → list → unit`, com `unit ::= varDecl PTVIRG | statement`.
- Tipos `int`/`float`; tokens `=` (`IGUAL`), `,` (`VIRG`), `{` (`ABRE_CHAVE`), `}`
  (`FECHA_CHAVE`), `int` (`INT`), `float` (`FLOAT`).
- Bloco **`action code`** com `adicionarVariavel(id, tipo)` e `checarVariavel(id)`.
- Declaração com lista: `int a, b, c;` via `varDecl_aux`.
- `designator` passa a chamar `checarVariavel` (uso de variável é validado).

```cup
varDecl ::= type:t IDENT:id {: adicionarVariavel(id, t); :} varDecl_aux;
type    ::= INT {: RESULT = "int"; :} | FLOAT {: RESULT = "float"; :};
designator ::= IDENT:id {: checarVariavel(id); RESULT = 1.0; :} | ... ;
```

---

## 5. Roteiro04, 05, 06 — Iterações de consolidação

O **`Parser.cup` destes três roteiros é essencialmente idêntico ao do Roteiro03**
(mesma gramática e mesmas ações). Representam iterações de ajuste/consolidação do
Scanner e da `TabelaSimbolos` (ainda HashMap plano). O `statement` cobre atribuição,
expressão e o `if` simples:

```cup
statement ::= designator:d IGUAL expr:e PTVIRG
            | expr:e PTVIRG
            | IF ABRE_PARENT expr FECHA_PARENT ABRE_CHAVE statement FECHA_CHAVE;
```

> Roteiro04 contém também um backup `Scanner.java~` (artefato de editor, sem relevância
> funcional).

---

## 6. Roteiro07 — `if`/`else`

**Novidades:**

- Adição da regra **`if`/`else`** ao `statement`.
- Mensagens de confirmação por instrução: `"Atribuicao ok"`, `"Exp ok"`, `"IF ok"`,
  `"IF-ELSE ok"`.

```cup
statement ::= designator:d IGUAL expr:e PTVIRG {: System.out.println("Atribuicao ok"); :}
            | expr:e PTVIRG {: System.out.println("Exp ok"); :}
            | IF ABRE_PARENT expr FECHA_PARENT ABRE_CHAVE statement FECHA_CHAVE {: System.out.println("IF ok"); :}
            | IF ABRE_PARENT expr FECHA_PARENT ABRE_CHAVE statement FECHA_CHAVE
              ELSE ABRE_CHAVE statement FECHA_CHAVE {: System.out.println("IF-ELSE ok"); :};
```

> A `TabelaSimbolos` ainda é o **HashMap plano** (sem escopos).

---

## 7. Roteiro08 — `while` e literais `float` (versão de referência) ⭐

**Novidades:**

- Adição da regra **`while`**.
- **Scanner completo e consistente**: todas as palavras reservadas (`if`, `else`,
  `while`, `int`, `float`), `IDENT`, e a regra de **literal float** `[0-9]+"."[0-9]+`;
  `NUM` é `Double`.
- Mensagens descritivas: `"Estrutura IF processada."`, `"Estrutura WHILE processada."`,
  `"Compilação concluída."`.

```jflex
{IDENT}          { return new Symbol(sym.IDENT, yytext()); }
[0-9]+"."[0-9]+  { return new Symbol(sym.NUM, Double.valueOf(yytext())); }
[0-9]+           { return new Symbol(sym.NUM, Double.valueOf(yytext())); }
```

> ⭐ Esta é a **última versão completa e internamente consistente** — recomendada como
> referência para entender a linguagem e para executar.

---

## 8. Roteiro09 — Escopos e precedência (com ressalva) ⚠️

**Novidades no `Parser.cup`:**

- **`TabelaSimbolos` com pilha de `HashMap`** (escopos aninhados): `entrarEscopo()` /
  `sairEscopo()`.
- As ações de `if`/`else`/`while` chamam `entrarEscopo()`/`sairEscopo()` ao abrir/fechar
  blocos.
- **Declarações `precedence`** explícitas (resolvem `dangling else` e formalizam
  precedência de operadores):

```cup
precedence nonassoc IF;
precedence nonassoc ELSE;
precedence left SOMA, SUB;
precedence left MULT, DIV, MOD;
```

### ⚠️ Inconsistência conhecida do Roteiro09

O **`Scanner.flex` do Roteiro09 foi revertido para o conjunto de tokens da linha de
base** (apenas `+ - * / % ; ( )` e inteiros) — **sem** `IDENT`, `if`, `else`, `while`,
`int`, `float`, `{`, `}`, `,`, `=`, `.`, `[`, `]`.

Como o `Parser.cup` do Roteiro09 **usa** todos esses terminais, há duas consequências:

1. O `Scanner.flex` não tokeniza a linguagem que o parser espera — entradas com
   variáveis/blocos não seriam reconhecidas (cairiam na regra `[^]` → `EOF`).
2. (Possível) erro de compilação/geração por terminais declarados e não usados no
   scanner, dependendo da configuração.

**Correção sugerida:** copiar o `Scanner.flex` **do Roteiro08** para o Roteiro09 (que já
contém todos os tokens necessários e é consistente com a gramática avançada). Veja
[limitacoes-e-referencias.md](limitacoes-e-referencias.md).

---

## 9. Linha do tempo (resumo visual)

```
Base/R01 ─► R02 ─► R03 ─► R04─R06 ─► R07 ─► R08 ─► R09
  calc.    + id    + tab.   (consol.)  + if   + while  + escopos
  inteira  + if    + tipos             /else  + float  + precedence
           + vetor + varDecl                  ⭐ ref.   ⚠️ scanner
                                                         regredido
```

---

## Próximo documento

- [testes.md](testes.md) — casos de teste e resultados esperados.
- [limitacoes-e-referencias.md](limitacoes-e-referencias.md) — limitações e correções.
