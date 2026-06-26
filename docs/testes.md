# Testes e Validação

[◄ Voltar ao índice](README.md)

Este documento reúne casos de teste (entradas **válidas** e **inválidas**) e os
resultados esperados. O projeto **não possui suíte automatizada** (não há JUnit nem
*scripts* de teste); a validação é feita **manualmente**, trocando o conteúdo de
`teste.txt` e executando o `Main`.

> Pré-requisitos e comandos de execução: ver [execucao.md](execucao.md).

---

## 1. Como rodar um teste

1. Edite o `teste.txt` da pasta do roteiro (ex.: `Roteiro08/bin/teste.txt`) com a
   entrada desejada.
2. Compile e execute:
   ```bat
   compilar.bat
   "%JAVA_HOME%\bin\java" -cp ".;java-cup-11b-runtime.jar" Main
   ```
3. Compare a saída do console com o **resultado esperado** das tabelas abaixo.

---

## 2. Entradas de exemplo do repositório

### 2.1 `teste.txt` da base / Roteiro01 (calculadora inteira)

```
2 + 4 * 7 + 3;
12 / 3 / 4;
4 + 8 / 3;
(4 + 8) / 3;
12 / 4 / 2;
```

**Saída real (validada executando o Roteiro01 — aritmética inteira):**

```
Resultado = 33
Resultado = 1
Resultado = 6
Resultado = 4
Resultado = 1
Arquivo sem erros de sintaxe!
```

| Entrada | Cálculo | Resultado |
|---------|---------|-----------|
| `2 + 4 * 7 + 3;` | `2 + (4*7) + 3` | `33` |
| `12 / 3 / 4;` | `(12/3)/4 = 4/4` | `1` |
| `4 + 8 / 3;` | `4 + (8/3) = 4 + 2` | `6` |
| `(4 + 8) / 3;` | `12/3` | `4` |
| `12 / 4 / 2;` | `(12/4)/2 = 3/2` | `1` |

> Atenção: na base/Roteiro01 a divisão é **inteira**. A partir do Roteiro03 (`NUM`
> `Double`), `8 / 3` resultaria em `2.6666...`.

### 2.2 `teste.txt` do Roteiro08 (variáveis e `while`)

```
int x;
x = 5;
while (x) {
    x = 4;
}
```

**Saída real (validada executando o Roteiro08):**

```
Semantica: Variavel 'x' do tipo int declarada.
Atribuicao realizada: 1.0 = 5.0
Atribuicao realizada: 1.0 = 4.0
Estrutura WHILE processada.
Compilação concluída.
Arquivo sem erros de sintaxe!
```

> O `1.0` no lado esquerdo (`1.0 = 5.0`) é esperado: o `designator` retorna sempre
> `1.0` em vez do nome da variável (limitação L9 em
> [limitacoes-e-referencias.md](limitacoes-e-referencias.md)).

---

## 3. Casos de teste sugeridos

### 3.1 Entradas **válidas**

| # | Entrada | O que valida | Saída/efeito esperado |
|---|---------|--------------|-----------------------|
| V1 | `7 + 3;` | Expressão simples | `Resultado = 10` (base) / `Expressao processada: 10.0` (R08) |
| V2 | `(1 + 2) * 3;` | Precedência com parênteses | `9` |
| V3 | `int a;` | Declaração de variável | `Semantica: Variavel 'a' do tipo int declarada.` |
| V4 | `int a, b, c;` | Lista de declarações | Declara `a`, `b`, `c` (b e c como `"herdeiro"` — ver nota) |
| V5 | `int a; a = 2 + 3;` | Declaração + uso | Declara `a`; `Atribuicao realizada: 1.0 = 5.0` (lado esquerdo `1.0` — limitação L9) |
| V6 | `int x; if (x) { x = 1; }` (R07+) | Estrutura `if` | `Estrutura IF processada.` |
| V7 | `int x; if (x) { x = 1; } else { x = 2; }` (R07+) | `if`/`else` | `Estrutura IF-ELSE processada.` |
| V8 | `int x; while (x) { x = 0; }` (R08+) | Laço `while` | `Estrutura WHILE processada.` |
| V9 | `3.14 + 1.0;` (R08+) | Literal `float` | Avalia para `4.14` |

> **Nota (V4):** por uma limitação das ações, apenas a primeira variável recebe o tipo
> real; as seguintes são registradas com o tipo literal `"herdeiro"`. Ver
> [limitacoes-e-referencias.md](limitacoes-e-referencias.md).

### 3.2 Entradas **inválidas**

| # | Entrada | Tipo de erro | Comportamento esperado |
|---|---------|--------------|------------------------|
| I1 | `2 + ;` | Sintático (falta operando) | `Erro de sintaxe: ...` e encerra |
| I2 | `2 + 3` (sem `;`) | Sintático (falta `;`) | `Erro de sintaxe: ...` |
| I3 | `(2 + 3;` | Sintático (parêntese não fechado) | `Erro de sintaxe: ...` |
| I4 | `a = 5;` (sem declarar `a`) | Semântico (não declarada) | `ERRO SEMANTICO: Variavel 'a' nao declarada!` (parsing continua) |
| I5 | `int a; int a;` | Semântico (duplicada) | `ERRO SEMANTICO: Variavel 'a' ja declarada!` |
| I6 | `2 @ 3;` | Léxico (caractere inválido) | A regra `[^]` retorna `EOF` → análise **encerra** ao chegar no `@` |
| I7 | `vetor[-1];` (R02) | Semântico (índice negativo) | Pede novo índice via teclado (`obterNovoIndice()`) |

> **Diferença importante (I4/I5 vs I1–I3):** erros **semânticos** apenas imprimem a
> mensagem e **continuam** o *parsing*; erros **sintáticos** lançam exceção e
> **encerram**. Ver [parser.md](parser.md#8-tratamento-de-erros-sintáticos).

---

## 4. Matriz de cobertura por roteiro

Qual roteiro suporta cada caso (use o roteiro indicado ou superior):

| Caso | Roteiro mínimo |
|------|----------------|
| Expressões (V1, V2, I1–I3) | Base / R01 |
| Designator/vetor, `if` token, índice negativo (V?, I7) | R02 |
| Declaração e uso de variáveis (V3–V5, I4, I5) | R03 |
| `if` completo (V6) | R07 |
| `if`/`else` (V7) | R07 |
| `while` (V8) e literais `float` (V9) | R08 |
| Escopos aninhados | R09 (após corrigir o `Scanner.flex` — ver limitações) |

---

## 5. Observações sobre validação

- A saída exata (texto das mensagens) **varia entre roteiros** — confira o `Parser.cup`
  do roteiro que está testando.
- Como o caminho do arquivo é fixo (`teste.txt`), só é possível testar **uma entrada por
  execução**.
- Não há *asserts* automáticos: a conferência é **visual**, comparando o console com as
  tabelas acima.

---

## Próximo documento

- [limitacoes-e-referencias.md](limitacoes-e-referencias.md) — limitações conhecidas e
  trabalhos futuros.
