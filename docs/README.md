# Compilador Didático — Scanner, Analisador Léxico e Parser

> Documentação completa do projeto de compilador desenvolvido na disciplina de
> **Compiladores**. O projeto recebe um código-fonte escrito em uma mini-linguagem
> imperativa, divide-o em *tokens* e valida sua estrutura sintática (com checagens
> semânticas básicas).

---

## Identificação

| Campo | Valor |
|-------|-------|
| **Projeto** | Compilador didático (Scanner + Analisador Léxico + Parser) |
| **Disciplina** | Compiladores |
| **Linguagem de implementação** | Java |
| **Ferramentas** | [JFlex](https://jflex.de/) (gerador léxico) · [CUP](http://www2.cs.tum.edu/projects/cup/) (gerador sintático) |

### Integrantes

- Gabriel Bahia
- Marlon Pagannoto
- Rodrigo Crizostimo
- Lucas Adriano
- João Carlos

### Professora

- Alessandra Cristina Gomes Magno

---

## Índice da documentação

| # | Documento | Conteúdo |
|---|-----------|----------|
| 1 | **Este arquivo** ([README.md](README.md)) | Capa, visão geral e escopo, fluxo geral |
| 2 | [arquitetura.md](arquitetura.md) | Módulos, responsabilidades, estrutura de pastas e decisões de design |
| 3 | [scanner.md](scanner.md) | Camada Scanner: leitura de caracteres, buffer, posição (linha/coluna), EOF |
| 4 | [analisador-lexico.md](analisador-lexico.md) | Tabela de tokens, expressões regulares, palavras reservadas, erros léxicos |
| 5 | [parser.md](parser.md) | Gramática (BNF/EBNF), produções, precedência, tabela de símbolos e erros sintáticos |
| 6 | [execucao.md](execucao.md) | Passo a passo de build/execução + exemplo concreto rastreado |
| 7 | [evolucao-roteiros.md](evolucao-roteiros.md) | Evolução do projeto, roteiro a roteiro (01 → 09) |
| 8 | [testes.md](testes.md) | Casos de teste (válidos e inválidos) e resultados esperados |
| 9 | [limitacoes-e-referencias.md](limitacoes-e-referencias.md) | Limitações conhecidas, trabalhos futuros e referências |

---

## Visão geral e escopo

### O que o projeto faz

O compilador lê um arquivo de texto (`teste.txt`) contendo o código-fonte da
mini-linguagem e executa as **fases iniciais de compilação**:

1. **Análise léxica** — converte o fluxo de caracteres em uma sequência de *tokens*
   (números, identificadores, operadores, palavras reservadas, pontuação).
2. **Análise sintática** — verifica se a sequência de tokens obedece à gramática da
   linguagem (expressões aritméticas, declarações de variáveis, atribuições e
   estruturas de controle `if`/`else`/`while`).
3. **Ações semânticas dirigidas por sintaxe** — durante a análise sintática, o
   compilador também:
   - avalia expressões aritméticas e imprime o resultado;
   - registra variáveis na **tabela de símbolos** (`TabelaSimbolos`) com seu tipo
     (`int`/`float`);
   - verifica se variáveis usadas foram previamente declaradas;
   - controla **escopos** aninhados (a partir do Roteiro 09).

A linguagem evolui ao longo de uma série de **roteiros incrementais** (`Roteiro01` …
`Roteiro09`), partindo de uma calculadora aritmética e chegando a uma mini-linguagem
imperativa. Veja [evolucao-roteiros.md](evolucao-roteiros.md).

> ⚠️ **Importante:** a *linguagem de implementação* do compilador é **Java**. A
> *linguagem-fonte* que o compilador analisa **não é Java** — é a mini-linguagem
> didática definida nos arquivos `Scanner.flex` (léxico) e `Parser.cup` (sintaxe).

### O que o projeto **não** faz (limites de escopo)

- ❌ **Não gera código** (sem geração de código intermediário, *assembly* ou bytecode).
- ❌ **Não constrói uma AST explícita** em memória. O CUP faz *tradução dirigida por
  sintaxe* (avalia/imprime durante o *parsing*) sem materializar uma árvore de dados.
  Veja a nota em [parser.md](parser.md).
- ❌ **Não faz análise semântica completa** — há apenas checagens pontuais (variável
  declarada/duplicada, escopo). Não há verificação de compatibilidade de tipos em
  expressões.
- ❌ **Não suporta comentários** na linguagem-fonte (não há regra léxica para eles).
- ❌ **Não tem recuperação de erros sintáticos robusta** — um erro de sintaxe lança
  uma exceção e encerra a análise (sem produções `error` do CUP).
- ❌ **Build oficial apenas para Windows** (`compilar.bat`). Veja
  [execucao.md](execucao.md) para o equivalente manual em outros sistemas.

---

## Fluxo geral de processamento

```mermaid
flowchart LR
    A["Código-fonte<br/>(teste.txt)"] --> B["Scanner<br/>(leitura de caracteres,<br/>buffer, linha/coluna)"]
    B --> C["Analisador Léxico<br/>(Scanner.flex → Scanner.java)<br/>gera tokens"]
    C --> D["Parser<br/>(Parser.cup → parser.java)<br/>valida a gramática"]
    D --> E["Ações semânticas<br/>(TabelaSimbolos,<br/>avaliação de expressões)"]
    E --> F["Saída no console<br/>(resultados, mensagens,<br/>erros léxicos/sintáticos)"]
```

Em versão ASCII (caso o Mermaid não seja renderizado):

```
 teste.txt ──► [ Scanner ] ──► [ Léxico ] ──► [ Parser ] ──► [ Semântica ] ──► Console
  (chars)        buffer          tokens        gramática      Tab.Símbolos      saída
                linha/coluna   (sym.NUM ...)   (expr/stmt)    (declara/verifica)
```

> **Observação sobre "Scanner" vs "Analisador Léxico":** neste projeto, ambas as fases
> são realizadas pela **mesma classe `Scanner.java`**, gerada automaticamente pelo
> JFlex a partir de `Scanner.flex`. Tratamos as duas como **camadas conceituais**: a
> camada *Scanner* cuida da leitura de caracteres, buffer e posição (linha/coluna,
> via diretivas `%line %column`), e a camada *Analisador Léxico* cuida do
> reconhecimento de lexemas e geração de tokens (as regras de expressão regular). Veja
> [scanner.md](scanner.md) e [analisador-lexico.md](analisador-lexico.md).

---

## Por onde começar

- Quer **rodar o projeto**? → [execucao.md](execucao.md)
- Quer **entender a arquitetura**? → [arquitetura.md](arquitetura.md)
- Quer **ver a evolução roteiro a roteiro**? → [evolucao-roteiros.md](evolucao-roteiros.md)
