# Componente: Scanner (leitura de caracteres)

[◄ Voltar ao índice](README.md)

Este documento descreve a **camada Scanner** — a parte responsável por ler o fluxo de
caracteres da entrada, controlar o buffer e a posição (linha/coluna) e fornecer
caracteres ao reconhecimento de tokens.

> **Nota conceitual:** neste projeto, o "Scanner" e o "Analisador Léxico" são a **mesma
> classe `Scanner.java`**, gerada pelo JFlex a partir de `Scanner.flex`. Aqui tratamos
> apenas da camada de **leitura/posição**; o **reconhecimento de tokens** (regras de
> regex, palavras reservadas, erros léxicos) está em
> [analisador-lexico.md](analisador-lexico.md).

---

## 1. Entradas e saídas

| | Descrição |
|---|---|
| **Entrada** | Um `java.io.Reader` (concretamente um `FileReader` sobre `teste.txt`), criado em `Main.java`. |
| **Saída** | Objetos `java_cup.runtime.Symbol`, devolvidos um a um ao parser pelo método `next_token()`. |
| **Consumidor** | O `parser` (gerado pelo CUP), que chama `next_token()` sob demanda. |

Trecho de `Main.java` que conecta a entrada ao scanner:

```java
FileReader in = new FileReader("teste.txt");   // fluxo de caracteres
Scanner scanner = new Scanner(in);             // camada Scanner/Léxico (gerada)
parser parser = new parser(scanner);           // parser consome do scanner
parser.parse();
```

---

## 2. Configuração do scanner (diretivas JFlex)

O cabeçalho de `Scanner.flex` define como a classe gerada se comporta:

```jflex
import java_cup.runtime.Symbol;

%%

%class Scanner      // nome da classe gerada: Scanner.java
%cup                // modo de integração com CUP (retorna Symbol; expõe next_token())
%unicode            // reconhece a entrada como Unicode
%line               // habilita o contador de linha (yyline, base 0)
%column             // habilita o contador de coluna (yycolumn, base 0)
```

| Diretiva | Efeito |
|----------|--------|
| `%class Scanner` | A classe gerada se chama `Scanner` (usada por `Main`). |
| `%cup` | Gera o método `next_token()` retornando `Symbol`, compatível com o parser do CUP. |
| `%unicode` | O autômato trabalha sobre o conjunto Unicode (em vez de apenas ASCII). |
| `%line` | Mantém `yyline` — número da linha atual (começando em 0). |
| `%column` | Mantém `yycolumn` — número da coluna atual (começando em 0). |

---

## 3. Controle de buffer

O **buffer de leitura é gerenciado internamente pelo código gerado pelo JFlex** — o
autor não escreve esse controle à mão. O JFlex lê blocos de caracteres do `Reader`
para um buffer interno e aplica o autômato com a estratégia de **maior correspondência**
(*longest match*): a cada ponto, escolhe a regra que casa com o maior prefixo possível
da entrada restante.

Consequências práticas dessa estratégia neste projeto:

- `123` é lido como **um único** token `NUM` (e não três tokens de um dígito).
- `if` casa com a palavra reservada `IF`, mas `ifx` casa com `IDENT` (porque o
  *longest match* prefere o lexema maior). Por isso a **ordem** das regras importa —
  veja [analisador-lexico.md](analisador-lexico.md#palavras-reservadas).
- No Roteiro 08, `3.14` é capturado pela regra de literal float
  `[0-9]+"."[0-9]+` antes de a regra de inteiro `[0-9]+` ser tentada isoladamente.

---

## 4. Controle de posição (linha e coluna)

Com `%line` e `%column`, a classe gerada mantém, durante toda a varredura:

- `yyline` — índice da **linha** corrente (base 0);
- `yycolumn` — índice da **coluna** corrente (base 0);
- `yytext()` — o **lexema** (texto) que casou com a regra atual.

Essas informações ficam disponíveis dentro das ações das regras léxicas. No projeto,
elas são usadas na regra de caractere inválido (linha de base):

```jflex
[^]   { return new Symbol(sym.EOF, yyline, yycolumn, yytext()); }
```

Aqui, ao encontrar **qualquer caractere não previsto**, o scanner cria um `Symbol`
anexando a posição (`yyline`, `yycolumn`) e o texto. Veja a discussão sobre esse
comportamento em [analisador-lexico.md](analisador-lexico.md#tratamento-de-erros-léxicos).

---

## 5. Casos de borda

| Caso | Comportamento |
|------|---------------|
| **Espaços, tabs** | Descartados por regras explícitas (`" "`, `\t`) que não retornam token. |
| **Quebras de linha** | `\n`, `\r`, `\r\n` são descartadas (não geram token), mas `%line` atualiza o contador de linha. |
| **Fim de arquivo (EOF)** | Em `%cup`, o JFlex sinaliza o fim devolvendo o símbolo de EOF padrão ao parser, que então conclui (ou falha) o *parsing*. |
| **Caractere inválido** | A regra `[^]` (qualquer caractere) captura o que sobrou e, neste projeto, retorna `sym.EOF` — encerrando a análise. Ver limitação em [analisador-lexico.md](analisador-lexico.md#tratamento-de-erros-léxicos). |
| **Entrada vazia** | Nenhuma regra dispara; o scanner sinaliza EOF imediatamente e o parser decide se a gramática aceita vazio (não aceita: `program ::= list` exige ao menos uma `unit`). |

---

## 6. Diferenças entre versões (resumo)

A camada de **descarte de espaços** varia ligeiramente entre os roteiros, sem mudar o
comportamento essencial:

| Versão | Regras de espaço em branco |
|--------|----------------------------|
| Base / Roteiro01–03, 09 | Regras separadas: `" "`, `\n\|\r\|\r\n`, `\t` (cada uma descarta). |
| Roteiro08 | Uma única regra combinada: `" " \| \n \| \r \| \r\n \| \t { }`. |

Para o detalhamento completo da evolução, veja
[evolucao-roteiros.md](evolucao-roteiros.md).

---

## Próximo documento

- [analisador-lexico.md](analisador-lexico.md) — a tabela de tokens e o reconhecimento
  de lexemas.
