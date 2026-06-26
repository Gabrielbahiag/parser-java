# Arquitetura do Sistema

[◄ Voltar ao índice](README.md)

Este documento descreve os módulos do compilador, suas responsabilidades, como se
comunicam, a estrutura de pastas do repositório e as principais decisões de design.

---

## 1. Visão de módulos

O compilador é construído sobre a cadeia **JFlex + CUP**. A maior parte do código é
**gerada automaticamente** a partir de duas especificações escritas à mão
(`Scanner.flex` e `Parser.cup`); o restante são classes de apoio (`TabelaSimbolos`,
`Main`) e os JARs das ferramentas.

```mermaid
flowchart TD
    subgraph Especificações["Especificações (escritas à mão)"]
        FLEX["Scanner.flex<br/>(regras léxicas / regex)"]
        CUP["Parser.cup<br/>(gramática + ações)"]
    end

    subgraph Geração["Geração de código"]
        JFLEX["JFlex<br/>jflex-full-1.9.1.jar"]
        JCUP["CUP<br/>java-cup-11b.jar"]
    end

    subgraph Gerados["Código gerado"]
        SCANNER["Scanner.java"]
        PARSER["parser.java"]
        SYM["sym.java<br/>(constantes de tokens)"]
    end

    subgraph Apoio["Classes de apoio (à mão)"]
        MAIN["Main.java"]
        TAB["TabelaSimbolos.java"]
    end

    FLEX --> JFLEX --> SCANNER
    CUP --> JCUP --> PARSER
    CUP --> JCUP --> SYM
    SYM -.constantes.-> SCANNER
    MAIN --> SCANNER
    MAIN --> PARSER
    PARSER --> TAB
    SCANNER -.runtime.-> RT["java-cup-11b-runtime.jar"]
    PARSER -.runtime.-> RT
```

### 1.1 Responsabilidades por módulo

| Módulo | Origem | Responsabilidade |
|--------|--------|------------------|
| `Scanner.flex` | Escrito à mão | Especificação léxica: macros (`letra`, `digito`, `IDENT`), regras de regex que mapeiam lexemas → tokens, descarte de espaços. |
| `Scanner.java` | Gerado pelo JFlex | Autômato finito que lê os caracteres, controla buffer e posição (linha/coluna) e devolve `Symbol`s ao parser. Implementa as duas camadas conceituais (Scanner + Léxico). |
| `Parser.cup` | Escrito à mão | Gramática (terminais, não-terminais, produções), precedência, e **ações semânticas** (avaliação de expressões, chamadas à `TabelaSimbolos`). |
| `parser.java` | Gerado pelo CUP | Analisador sintático **LALR(1)** (tabela de *shift/reduce*) que valida a sequência de tokens e dispara as ações. |
| `sym.java` | Gerado pelo CUP | Interface com as **constantes inteiras** de cada terminal (`sym.SOMA`, `sym.NUM`, …). É o "contrato" compartilhado entre Scanner e Parser. |
| `TabelaSimbolos.java` | Escrito à mão | Tabela de símbolos: declara variáveis com tipo, verifica uso, e (a partir do Roteiro 09) gerencia escopos via pilha. |
| `Main.java` | Escrito à mão | Ponto de entrada: abre `teste.txt`, instancia `Scanner` e `parser`, chama `parser.parse()` e trata exceções. |
| `*.jar` | Bibliotecas | `jflex-full-1.9.1.jar` e `java-cup-11b.jar` (geração); `java-cup-11b-runtime.jar` (execução: classes `Symbol`, `lr_parser`). |
| `compilar.bat`, `jflex.bat`, `jcup.bat` | Scripts | Automação de build no Windows. Veja [execucao.md](execucao.md). |

---

## 2. Como os módulos se comunicam

A comunicação entre o léxico e o sintático acontece por meio de objetos
`java_cup.runtime.Symbol`:

```mermaid
sequenceDiagram
    participant M as Main
    participant S as Scanner (léxico)
    participant P as parser (sintático)
    participant T as TabelaSimbolos

    M->>S: new Scanner(FileReader "teste.txt")
    M->>P: new parser(scanner)
    M->>P: parse()
    loop a cada token
        P->>S: next_token()
        S-->>P: Symbol(sym.XXX, valor)
    end
    P->>T: declarar(id, tipo) / verificar(id)
    T-->>P: ok ou Exception (erro semântico)
    P-->>M: fim (sucesso) ou Exception (erro sintático)
```

1. `Main` cria o `Scanner` (sobre o arquivo) e o `parser` (sobre o scanner).
2. O `parser` puxa tokens **sob demanda** chamando `next_token()` no scanner (modelo
   *pull*: o parser controla o ritmo).
3. Cada token é um `Symbol` que carrega a **constante do tipo** (de `sym.java`) e,
   quando aplicável, um **valor** (`Integer`/`Double` para `NUM`, `String` para
   `IDENT`).
4. Durante as reduções, o parser executa as **ações semânticas** definidas no
   `Parser.cup`, que chamam métodos estáticos de `TabelaSimbolos`.
5. Erros semânticos são tratados como exceções capturadas (mensagem no `System.err`);
   erros sintáticos sobem como exceção até o `try/catch` do `Main`.

---

## 3. Estrutura de pastas do repositório

```
parser-main/
├── bin/                     # Linha de base (idêntica ao Roteiro01)
├── bin1/                    # Cópia da linha de base (idêntica a bin/)
├── Roteiro01/bin/           # Calculadora aritmética (versão inicial)
├── Roteiro02/bin/           # + identificadores, vetores, 'if'
├── Roteiro03/bin/           # + TabelaSimbolos, tipos int/float, varDecl
├── Roteiro04/bin/           #   iteração (mesma gramática do 03)
├── Roteiro05/bin/           #   iteração
├── Roteiro06/bin/           #   iteração
├── Roteiro07/bin/           # + if/else
├── Roteiro08/bin/           # + while, literais float (VERSÃO DE REFERÊNCIA)
├── Roteiro09/bin/           # + escopos e precedência (Scanner regredido — ver limitações)
└── docs/                    # Esta documentação
```

Cada pasta `RoteiroNN/bin/` é **autocontida** e contém o mesmo conjunto de arquivos:

```
RoteiroNN/bin/
├── Scanner.flex             # Especificação léxica
├── Parser.cup               # Gramática + ações
├── Main.java                # Ponto de entrada
├── TabelaSimbolos.java      # Tabela de símbolos (a partir do Roteiro03)
├── teste.txt                # Entrada de exemplo
├── compilar.bat            # Build (Windows)
├── jflex.bat / jcup.bat     # Wrappers das ferramentas
├── *.jar                    # JFlex e CUP (geração + runtime)
└── (gerados) Scanner.java, parser.java, sym.java, *.class
```

> Os arquivos `Scanner.java`, `parser.java`, `sym.java` e `*.class` são **artefatos
> gerados/compilados**. Eles podem aparecer versionados em alguns roteiros, mas são
> reproduzíveis a partir de `Scanner.flex` + `Parser.cup` via `compilar.bat`.

---

## 4. Decisões de design e justificativas

### 4.1 Por que JFlex + CUP (em vez de escrever tudo à mão)?

| Decisão | Justificativa |
|---------|---------------|
| Usar **JFlex** para o léxico | Permite descrever os tokens por **expressões regulares** e gera um autômato finito eficiente, com controle automático de linha/coluna (`%line %column`). Evita escrever e depurar o autômato manualmente. |
| Usar **CUP** para o sintático | Gera um analisador **LALR(1)** *bottom-up* a partir da gramática em notação próxima à BNF, com suporte a **ações semânticas** embutidas e declarações de **precedência**. |
| **Tradução dirigida por sintaxe** (em vez de AST explícita) | Para o escopo didático (avaliar expressões, validar declarações), executar ações durante as reduções é suficiente e mais simples. O custo é não ter uma árvore reaproveitável para fases posteriores — ver [parser.md](parser.md) e limitações. |

### 4.2 Estratégia de *parsing*: LALR(1) (bottom-up) vs. descendente recursivo

O CUP implementa um analisador **LALR(1)**, *bottom-up*. Isso difere de um
**descendente recursivo** (LL, *top-down*) em alguns pontos relevantes para este
projeto:

- A gramática de expressões usa **recursão à esquerda** (`expr ::= expr SOMA term`),
  que é natural em LALR mas problemática em descendente recursivo (exigiria
  refatoração para eliminar recursão à esquerda).
- A precedência/associatividade dos operadores é obtida pela **estrutura em camadas**
  da gramática (`expr` → `term` → `factor`) e, no Roteiro 09, também por declarações
  `precedence`.

### 4.3 Precedência e associatividade

Duas técnicas coexistem no projeto:

1. **Estrutura da gramática** (todos os roteiros): `factor` (maior precedência) é
   reduzido antes de `term` (`* / %`), que é reduzido antes de `expr` (`+ -`). A
   recursão à esquerda confere **associatividade à esquerda**.
2. **Declarações `precedence`** (Roteiro 09): resolvem conflitos *shift/reduce*
   explicitamente — incluindo o clássico problema do **`dangling else`** via
   `precedence nonassoc IF; precedence nonassoc ELSE;`.

### 4.4 Tabela de símbolos como classe estática

`TabelaSimbolos` usa **estado estático** (`static`), o que simplifica o acesso a partir
das ações do CUP, mas implica estado global compartilhado. A estrutura evolui de um
`HashMap` plano (Roteiro 03) para uma **pilha de `HashMap`** que modela escopos
aninhados (Roteiro 09). Veja [parser.md](parser.md#tabela-de-símbolos).

---

## Próximos documentos

- [scanner.md](scanner.md) — a camada de leitura de caracteres.
- [analisador-lexico.md](analisador-lexico.md) — o reconhecimento de tokens.
- [parser.md](parser.md) — a gramática e as ações semânticas.
