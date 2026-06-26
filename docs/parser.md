# Componente: Parser (Analisador Sintático)

[◄ Voltar ao índice](README.md)

Este documento descreve o **Analisador Sintático**, gerado pelo CUP a partir de
`Parser.cup`. Cobre a gramática (BNF/EBNF), as regras de produção, a precedência, as
ações semânticas e a tabela de símbolos, a árvore de derivação e o tratamento de erros.

> Referência: **Roteiro08** para a gramática completa, com observações sobre o
> **Roteiro09** (escopos e precedência). Veja a evolução completa em
> [evolucao-roteiros.md](evolucao-roteiros.md).

---

## 1. Estratégia de análise

- **Tipo:** analisador **LALR(1)**, *bottom-up* (*shift/reduce*), gerado pelo CUP.
- **Entrada:** tokens fornecidos pelo `Scanner` via `next_token()`.
- **Modelo de tradução:** **dirigida por sintaxe** — as ações (em `{: ... :}`) são
  executadas durante as **reduções**, avaliando expressões e populando a tabela de
  símbolos.

---

## 2. Símbolos da gramática (Roteiro08)

### Terminais

```
SOMA SUB MULT DIV MOD PTVIRG ABRE_PARENT FECHA_PARENT
PTO ABRE_COLCH FECHA_COLCH IF ELSE WHILE VIRG IGUAL
ABRE_CHAVE FECHA_CHAVE INT FLOAT
NUM (Double)   IDENT (String)
```

### Não-terminais

| Não-terminal | Tipo de valor | Papel |
|--------------|---------------|-------|
| `program` | — | Símbolo inicial. |
| `list`, `unit` | — | Sequência de declarações/instruções. |
| `varDecl`, `varDecl_aux` | — | Declaração de variáveis (com lista por vírgula). |
| `statement` | — | Instrução (atribuição, expressão, `if`/`else`/`while`). |
| `type` | `String` | Tipo (`"int"` ou `"float"`). |
| `expr`, `term`, `factor`, `designator` | `Double` | Expressões aritméticas / referências a variáveis. |

---

## 3. Gramática em BNF/EBNF

A gramática abaixo corresponde ao `Parser.cup` do **Roteiro08** (sem as ações
semânticas, para legibilidade):

```bnf
<program>     ::= <list>

<list>        ::= <list> <unit>
                | <unit>

<unit>        ::= <varDecl> ";"
                | <statement>

<varDecl>     ::= <type> IDENT <varDecl_aux>

<varDecl_aux> ::= "," IDENT <varDecl_aux>
                | ε

<type>        ::= "int"
                | "float"

<statement>   ::= <designator> "=" <expr> ";"
                | <expr> ";"
                | "if" "(" <expr> ")" "{" <statement> "}"
                | "if" "(" <expr> ")" "{" <statement> "}" "else" "{" <statement> "}"
                | "while" "(" <expr> ")" "{" <statement> "}"

<expr>        ::= <expr> "+" <term>
                | <expr> "-" <term>
                | <term>

<term>        ::= <term> "*" <factor>
                | <term> "/" <factor>
                | <term> "%" <factor>
                | <factor>

<factor>      ::= "(" <expr> ")"
                | NUM
                | "-" <factor>
                | <designator>

<designator>  ::= IDENT
                | <designator> "." IDENT
                | <designator> "[" <expr> "]"
```

Em **EBNF** (forma condensada das partes repetitivas):

```ebnf
program     = { unit } ;
unit        = ( varDecl ";" ) | statement ;
varDecl     = type IDENT { "," IDENT } ;
type        = "int" | "float" ;
statement   = ( designator "=" expr ";" )
            | ( expr ";" )
            | ( "if" "(" expr ")" "{" statement "}" [ "else" "{" statement "}" ] )
            | ( "while" "(" expr ")" "{" statement "}" ) ;
expr        = term { ( "+" | "-" ) term } ;
term        = factor { ( "*" | "/" | "%" ) factor } ;
factor      = ( "(" expr ")" ) | NUM | ( "-" factor ) | designator ;
designator  = IDENT { ( "." IDENT ) | ( "[" expr "]" ) } ;
```

---

## 4. Regras de produção com ações semânticas

As ações entre `{: ... :}` são código Java executado na redução. `RESULT` é o valor
atribuído ao não-terminal do lado esquerdo; rótulos como `e`, `t`, `f` capturam valores
dos símbolos do lado direito.

### 4.1 Programa e declarações

```cup
program ::= list {: System.out.println("Compilação concluída."); :};

list ::= list unit | unit;
unit ::= varDecl PTVIRG | statement;

varDecl     ::= type:t IDENT:id {: adicionarVariavel(id, t); :} varDecl_aux;
varDecl_aux ::= VIRG IDENT:id {: adicionarVariavel(id, "herdeiro"); :} varDecl_aux | ;
type        ::= INT {: RESULT = "int"; :} | FLOAT {: RESULT = "float"; :};
```

- `varDecl` declara a **primeira** variável com seu tipo real (`int`/`float`).
- `varDecl_aux` trata `int a, b, c;` — as variáveis subsequentes são declaradas com o
  tipo literal `"herdeiro"` (limitação: não herdam de fato o tipo real `t`; ver
  [limitacoes-e-referencias.md](limitacoes-e-referencias.md)).

### 4.2 Instruções

```cup
statement ::= designator:d IGUAL expr:e PTVIRG
              {: System.out.println("Atribuicao realizada: " + d + " = " + e); :}
            | expr:e PTVIRG
              {: System.out.println("Expressao processada: " + e); :}
            | IF ABRE_PARENT expr FECHA_PARENT ABRE_CHAVE statement FECHA_CHAVE
              {: System.out.println("Estrutura IF processada."); :}
            | IF ABRE_PARENT expr FECHA_PARENT ABRE_CHAVE statement FECHA_CHAVE
              ELSE ABRE_CHAVE statement FECHA_CHAVE
              {: System.out.println("Estrutura IF-ELSE processada."); :}
            | WHILE ABRE_PARENT expr FECHA_PARENT ABRE_CHAVE statement FECHA_CHAVE
              {: System.out.println("Estrutura WHILE processada."); :};
```

### 4.3 Expressões (avaliação aritmética)

```cup
expr ::= expr:e SOMA term:t {: RESULT = e + t; :}
       | expr:e SUB term:t  {: RESULT = e - t; :}
       | term:t             {: RESULT = t; :};

term ::= term:t MULT factor:f {: RESULT = t * f; :}
       | term:t DIV factor:f  {: RESULT = t / f; :}
       | term:t MOD factor:f  {: RESULT = t % f; :}
       | factor:f             {: RESULT = f; :};

factor ::= ABRE_PARENT expr:e FECHA_PARENT {: RESULT = e; :}
         | NUM:n                           {: RESULT = n; :}
         | SUB factor:f                    {: RESULT = -f; :}
         | designator:d                    {: RESULT = d; :};
```

> O parser **calcula o valor** das expressões aritméticas durante a análise (uma mini
> calculadora embutida). Para variáveis, o `designator` retorna o valor simbólico
> `1.0` (não há armazenamento de valores de variáveis — apenas de tipos).

### 4.4 Designadores (referências a variáveis/vetores)

```cup
designator ::= IDENT:id
               {: checarVariavel(id); RESULT = 1.0; :}
             | designator:d PTO IDENT:id
               {: checarVariavel(id); RESULT = 1.0; :}
             | designator:d ABRE_COLCH expr:e FECHA_COLCH
               {: RESULT = 1.0; :};
```

Cada uso de identificador dispara `checarVariavel(id)`, que valida na tabela de
símbolos se a variável foi declarada.

---

## 5. Precedência e associatividade

### 5.1 Por estrutura da gramática (todos os roteiros)

A precedência é codificada nas **camadas** `expr` → `term` → `factor`:

| Nível | Não-terminal | Operadores | Precedência |
|-------|--------------|------------|-------------|
| 1 (menor) | `expr` | `+` `-` | mais baixa |
| 2 | `term` | `*` `/` `%` | média |
| 3 (maior) | `factor` | `( )`, unário `-`, `NUM`, `designator` | mais alta |

A **recursão à esquerda** (`expr ::= expr SOMA term`) garante **associatividade à
esquerda**: `12 / 3 / 4` é interpretado como `(12 / 3) / 4`.

### 5.2 Por declarações `precedence` (Roteiro09)

O Roteiro 09 adiciona declarações explícitas, principalmente para resolver o
**`dangling else`** (a qual `if` um `else` pertence) e formalizar a precedência:

```cup
precedence nonassoc IF;
precedence nonassoc ELSE;
precedence left SOMA, SUB;
precedence left MULT, DIV, MOD;
```

---

## 6. Tabela de símbolos

A análise semântica de variáveis é centralizada na classe `TabelaSimbolos`, chamada
pelas ações via os métodos auxiliares declarados no bloco `action code` do
`Parser.cup`:

```cup
action code {:
    public void adicionarVariavel(String id, String tipo) {
        try { TabelaSimbolos.declarar(id, tipo); }
        catch (Exception e) { System.err.println(e.getMessage()); }
    }
    public void checarVariavel(String id) {
        try { TabelaSimbolos.verificar(id); }
        catch (Exception e) { System.err.println(e.getMessage()); }
    }
:}
```

### 6.1 Versão plana (Roteiro03–08)

```java
public class TabelaSimbolos {
    private static HashMap<String, String> simbolos = new HashMap<>();

    public static void declarar(String nome, String tipo) throws Exception {
        if (simbolos.containsKey(nome))
            throw new Exception("ERRO SEMANTICO: Variavel '" + nome + "' ja declarada!");
        simbolos.put(nome, tipo);
        System.out.println("Semantica: Variavel '" + nome + "' do tipo " + tipo + " declarada.");
    }
    public static void verificar(String nome) throws Exception {
        if (!simbolos.containsKey(nome))
            throw new Exception("ERRO SEMANTICO: Variavel '" + nome + "' nao declarada!");
    }
}
```

- `declarar` — registra a variável; lança erro se **já existir** (duplicação).
- `verificar` — confirma que a variável **foi declarada** antes do uso.

### 6.2 Versão com escopos (Roteiro09)

O Roteiro 09 substitui o `HashMap` plano por uma **pilha de `HashMap`**, modelando
escopos aninhados:

```java
public class TabelaSimbolos {
    private static Stack<HashMap<String, String>> pilhas = new Stack<>();
    static { pilhas.push(new HashMap<>()); }              // escopo global

    public static void entrarEscopo() { pilhas.push(new HashMap<>()); }
    public static void sairEscopo()   { if (pilhas.size() > 1) pilhas.pop(); }

    public static void declarar(String nome, String tipo) throws Exception {
        if (pilhas.peek().containsKey(nome))
            throw new Exception("Erro: Variável '" + nome + "' duplicada!");
        pilhas.peek().put(nome, tipo);
    }
    public static void verificar(String nome) throws Exception {
        for (int i = pilhas.size() - 1; i >= 0; i--)
            if (pilhas.get(i).containsKey(nome)) return;   // busca do topo p/ a base
        throw new Exception("Erro: Variável '" + nome + "' não declarada!");
    }
}
```

No `Parser.cup` do Roteiro 09, as ações chamam `entrarEscopo()` ao abrir um bloco
`{ ... }` de `if`/`else`/`while` e `sairEscopo()` ao fechá-lo — permitindo redeclarar um
nome em um escopo interno e impedindo o vazamento de variáveis locais.

---

## 7. Árvore sintática (AST)

> ⚠️ **Importante:** este projeto **não materializa uma AST** (árvore de sintaxe
> abstrata) como estrutura de dados em memória. O CUP executa **tradução dirigida por
> sintaxe**: à medida que reduz as produções, ele avalia/imprime e atualiza a tabela de
> símbolos. A "árvore" existe apenas **implicitamente**, como a **árvore de derivação**
> percorrida pelo analisador.

Árvore de **derivação** (conceitual) para a expressão `2 + 4 * 7`:

```
            expr
          /  |   \
       expr SOMA  term
        |        /  |   \
      term    term MULT factor
        |       |        |
     factor  factor     NUM(7)
        |       |
     NUM(2)   NUM(4)
```

Essa estrutura mostra que `4 * 7` é agrupado **antes** da soma (precedência de `*`
sobre `+`), resultando em `2 + (4 * 7) = 30`.

Construir uma AST explícita (classes de nós reutilizáveis) é um **trabalho futuro** —
ver [limitacoes-e-referencias.md](limitacoes-e-referencias.md).

---

## 8. Tratamento de erros sintáticos

| Tipo de erro | Como é tratado |
|--------------|----------------|
| **Erro sintático** (token inesperado) | O parser do CUP lança uma exceção, capturada pelo `try/catch` de `Main.java`, que imprime `"Erro de sintaxe: ..."`. **Não há recuperação** — a análise termina. |
| **Erro semântico** (variável não declarada/duplicada) | A ação chama `TabelaSimbolos`, que lança `Exception`; o método auxiliar captura e imprime a mensagem em `System.err`, **sem interromper** o *parsing*. |
| **Recuperação interativa (Roteiro02)** | Caso especial: índice de vetor negativo dispara `obterNovoIndice()`, que pede um novo índice via teclado (`System.in`). É uma recuperação **semântica** pontual, não sintática. |

> O projeto **não usa produções `error` do CUP** (mecanismo padrão de recuperação
> sintática com sincronização). Adicioná-las é um trabalho futuro recomendado.

Trecho de `Main.java`:

```java
try {
    parser.parse();
    System.out.println("Arquivo sem erros de sintaxe!");
} catch (FileNotFoundException e) {
    System.out.println("Erro: O arquivo 'teste.txt' nao foi encontrado na raiz da pasta.");
} catch (Exception e) {
    System.out.println("Erro de sintaxe: " + e);
}
```

---

## Próximo documento

- [execucao.md](execucao.md) — como compilar e executar, com um exemplo rastreado de
  ponta a ponta.
