# Limitações Conhecidas, Trabalhos Futuros e Referências

[◄ Voltar ao índice](README.md)

---

## 1. Limitações conhecidas

| # | Limitação | Onde | Impacto |
|---|-----------|------|---------|
| L1 | **`Scanner.flex` do Roteiro09 regredido** — usa apenas os tokens da linha de base, mas o `Parser.cup` espera a linguagem completa (variáveis, blocos, `if`/`while`). | `Roteiro09/bin/Scanner.flex` | O Roteiro09, como está, **não tokeniza** sua própria linguagem. Usar o **Roteiro08** como referência ou aplicar a correção (Seção 2). |
| L2 | **Erro léxico vira `EOF`** — a regra `[^]` retorna `sym.EOF` para qualquer caractere inválido, encerrando a análise sem diagnóstico. | Todos os `Scanner.flex` | Um caractere como `@`/`#` interrompe a análise silenciosamente. |
| L3 | **AST não materializada** — usa-se tradução dirigida por sintaxe; não há árvore de dados reutilizável. | `Parser.cup` (todos) | Inviabiliza fases posteriores (otimização, geração de código) sem refatoração. |
| L4 | **Sem comentários** na linguagem-fonte. | `Scanner.flex` (todos) | Comentários no código causam erro léxico (L2). |
| L5 | **Recuperação de erro sintático ausente** — sem produções `error` do CUP; o primeiro erro encerra a análise. | `Parser.cup`/`Main.java` | Não reporta múltiplos erros em uma única execução. |
| L6 | **Declaração múltipla usa tipo `"herdeiro"`** — em `int a, b, c;`, apenas `a` recebe `int`; `b` e `c` recebem o literal `"herdeiro"` em vez do tipo real. | `varDecl_aux` no `Parser.cup` | Tipo incorreto na tabela de símbolos para variáveis em lista. |
| L7 | **Caminho de entrada fixo** — `Main` lê sempre `teste.txt` da pasta atual. | `Main.java` (todos) | Não aceita arquivo por argumento de linha de comando. |
| L8 | **Build oficial só Windows** — `compilar.bat`, `jflex.bat`, `jcup.bat`. | Scripts | Linux/macOS exige o passo manual (ver [execucao.md](execucao.md#5-como-executar-linuxmacos--passo-manual)). |
| L9 | **Valores de variáveis não são avaliados** — `designator` sempre retorna `1.0`; a tabela guarda apenas **tipos**, não valores. | `Parser.cup` (todos) | Expressões com variáveis não refletem o valor real atribuído. |
| L10 | **Escopo só no Roteiro09** — nos Roteiros 03–08 a tabela é um `HashMap` global; redeclarar um nome em outro bloco gera erro de duplicação. | `TabelaSimbolos.java` | Sem isolamento de blocos antes do R09. |
| L11 | **`recuperação` semântica interativa bloqueante** — `obterNovoIndice()` (Roteiro02) lê do teclado, travando execução não interativa/automatizada. | `Parser.cup` (R02) | Inviável em pipelines/testes automáticos. |

---

## 2. Correção recomendada para o Roteiro09 (L1)

Substituir o `Scanner.flex` do Roteiro09 pelo do Roteiro08 (que já contém todos os
tokens da linguagem completa e é consistente com a gramática avançada do Roteiro09):

```bat
:: a partir da raiz do repositório
copy Roteiro08\bin\Scanner.flex Roteiro09\bin\Scanner.flex
cd Roteiro09\bin
compilar.bat
```

> Após isso, o Roteiro09 passa a tokenizar a linguagem completa **e** exercitar os
> escopos aninhados e as declarações `precedence` que são as novidades do roteiro.

---

## 3. Trabalhos futuros

- **Diagnóstico léxico real** (resolver L2): trocar `[^] { return EOF; }` por uma regra
  que imprima `linha:coluna` e o caractere ofensor (usando `yyline`, `yycolumn`,
  `yytext()`) e **continue** a análise.
- **Recuperação sintática** (resolver L5): adicionar produções `error` do CUP para
  sincronizar em `;`/`}` e reportar múltiplos erros.
- **Construção de AST explícita** (resolver L3): criar classes de nós (`No`, `NoExpr`,
  `NoIf`, …) e retorná-las nas ações, separando análise de avaliação.
- **Verificação de tipos**: comparar tipos em expressões/atribuições, usando os tipos já
  guardados na `TabelaSimbolos`.
- **Corrigir herança de tipo em listas** (resolver L6): propagar o tipo `t` para todas
  as variáveis de `varDecl_aux`.
- **Suporte a comentários** (resolver L4): adicionar regras léxicas para `//` e `/* */`.
- **Entrada por argumento** (resolver L7): `Main` aceitar o caminho do arquivo via
  `args[0]`.
- **Build multiplataforma** (resolver L8): script `Makefile`/`build.sh` ou `Gradle`.
- **Testes automatizados**: suíte (JUnit ou script) comparando saída esperada por caso.

---

## 4. Referências

### Ferramentas usadas no projeto

- **JFlex** — gerador de analisadores léxicos para Java.
  <https://jflex.de/> · Manual: <https://jflex.de/manual.html>
  (versão usada: `jflex-full-1.9.1.jar`)
- **CUP (Construction of Useful Parsers)** — gerador de analisadores sintáticos LALR
  para Java.
  <http://www2.cs.tum.edu/projects/cup/> · Manual:
  <http://www2.cs.tum.edu/projects/cup/docs.php>
  (versão usada: `java-cup-11b`)

### Bibliografia de compiladores

- AHO, A. V.; LAM, M. S.; SETHI, R.; ULLMAN, J. D. **Compiladores: Princípios, Técnicas
  e Ferramentas** (o "Livro do Dragão"). 2ª ed. Pearson.
- APPEL, A. W. **Modern Compiler Implementation in Java**. Cambridge University Press.
- GRUNE, D. et al. **Modern Compiler Design**. Springer.

### Conceitos relacionados

- Análise léxica e autômatos finitos / expressões regulares.
- Análise sintática *bottom-up* LALR(1); precedência e associatividade.
- Tradução dirigida por sintaxe e tabelas de símbolos / escopos.
- Problema do **`dangling else`** e sua resolução por precedência.

---

[◄ Voltar ao índice](README.md)
