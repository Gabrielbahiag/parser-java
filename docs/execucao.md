# Passo a Passo de Execução (Walkthrough)

[◄ Voltar ao índice](README.md)

Este documento mostra como compilar e executar o compilador e, ao final, rastreia uma
entrada concreta da etapa de tokens até a saída.

---

## 1. Pré-requisitos

| Requisito | Detalhe |
|-----------|---------|
| **JDK (Java)** | É necessário ter o `javac` e o `java` instalados. O build usa `%JAVA_HOME%\bin\javac.exe`, então a variável de ambiente **`JAVA_HOME`** deve apontar para a pasta do JDK. |
| **Sistema operacional** | O build automatizado (`compilar.bat`) é para **Windows**. Em Linux/macOS, use o passo manual da Seção 5. |
| **Dependências (JARs)** | **Já incluídas** em cada pasta `RoteiroNN/bin/` — não há download externo: `jflex-full-1.9.1.jar`, `java-cup-11b.jar`, `java-cup-11b-runtime.jar`. |

Verificação rápida:

```bat
echo %JAVA_HOME%
"%JAVA_HOME%\bin\javac" -version
```

---

## 2. Arquivos envolvidos no build

| Arquivo | Papel |
|---------|-------|
| `Scanner.flex` | Especificação léxica (entrada do JFlex). |
| `Parser.cup` | Gramática + ações (entrada do CUP). |
| `jflex.bat` | Wrapper: `java -Xmx128m -jar jflex-full-1.9.1.jar %*`. |
| `jcup.bat` | Wrapper: `java -jar java-cup-11b.jar %*`. |
| `compilar.bat` | Orquestra todo o build (ver abaixo). |
| `Main.java`, `TabelaSimbolos.java` | Código de apoio compilado junto. |

---

## 3. O que o `compilar.bat` faz

O script executa **quatro etapas** (sempre dentro da pasta do roteiro):

```mermaid
flowchart LR
    A["1. Limpar<br/>del *.class"] --> B["2. CUP<br/>jcup Parser.cup<br/>→ parser.java, sym.java"]
    B --> C["3. JFlex<br/>jflex Scanner.flex<br/>→ Scanner.java"]
    C --> D["4. javac<br/>compila *.java<br/>com o runtime do CUP"]
```

Conteúdo essencial de `compilar.bat`:

```bat
echo [1/4] Apagando binarios antigos...
del *.class 2>nul

echo [2/4] Executando o JCup...
call "%SCRIPT_DIR%jcup.bat" "%SCRIPT_DIR%Parser.cup"

echo [3/4] Executando o JFlex...
call "%SCRIPT_DIR%jflex.bat" "%SCRIPT_DIR%Scanner.flex"

echo [4/4] Compilando as classes Java...
"%JAVA_HOME%\bin\javac.exe" -cp ".;%SCRIPT_DIR%java-cup-11b-runtime.jar" !SOURCE_FILES!
```

> ⚠️ A ordem importa: o **CUP roda antes do JFlex**, porque o JFlex (`Scanner.flex`)
> referencia as constantes de `sym.java`, que são geradas pelo CUP.

---

## 4. Como executar (Windows)

```bat
:: 1) Entre na pasta do roteiro desejado (ex.: o de referência, Roteiro08)
cd Roteiro08\bin

:: 2) Gere e compile tudo
compilar.bat

:: 3) Rode o compilador (ele lê o arquivo teste.txt da pasta atual)
"%JAVA_HOME%\bin\java" -cp ".;java-cup-11b-runtime.jar" Main
```

> `Main` lê **`teste.txt` da pasta atual** (caminho fixo no código:
> `new FileReader("teste.txt")`). Para testar outra entrada, edite/troque o `teste.txt`.

---

## 5. Como executar (Linux/macOS — passo manual)

Sem o `.bat`, execute os mesmos passos manualmente (ajuste o separador de classpath para
`:`):

```bash
cd Roteiro08/bin

# 1) Gerar parser.java e sym.java (CUP)
java -jar java-cup-11b.jar Parser.cup

# 2) Gerar Scanner.java (JFlex)
java -jar jflex-full-1.9.1.jar Scanner.flex

# 3) Compilar
javac -cp ".:java-cup-11b-runtime.jar" *.java

# 4) Executar
java -cp ".:java-cup-11b-runtime.jar" Main
```

---

## 6. Exemplo concreto rastreado

Vamos rastrear a **primeira linha** do `teste.txt` da linha de base / Roteiro01:

```
2 + 4 * 7 + 3;
```

### Passo 6.1 — Análise léxica (tokens)

O scanner descarta os espaços e emite a seguinte sequência de tokens:

| Ordem | Lexema | Token (`sym`) | Valor |
|-------|--------|---------------|-------|
| 1 | `2` | `NUM` | `2` |
| 2 | `+` | `SOMA` | — |
| 3 | `4` | `NUM` | `4` |
| 4 | `*` | `MULT` | — |
| 5 | `7` | `NUM` | `7` |
| 6 | `+` | `SOMA` | — |
| 7 | `3` | `NUM` | `3` |
| 8 | `;` | `PTVIRG` | — |

### Passo 6.2 — Análise sintática + avaliação (árvore de derivação)

Aplicando a gramática de expressões (com `*` de maior precedência que `+`, e `+`
associativo à esquerda):

```
           expr (= 33)
          /   |    \
      expr   SOMA   term
     (=30)          (=3)
     /  |   \         |
  expr SOMA term    factor
  (=2)       (=28)    |
   |        / | \    NUM(3)
 term   term * factor
 (=2)  (=4)     (=7)
   |     |        |
factor factor   NUM(7)
   |     |
 NUM(2) NUM(4)
```

Reduções e cálculos (de baixo para cima):

1. `4 * 7` → `term = 28`
2. `2 + 28` → `expr = 30`
3. `30 + 3` → `expr = 33`
4. `expr PTVIRG` → dispara a ação `expr_part`.

### Passo 6.3 — Saída no console

Na linha de base/Roteiro01, a ação é
`expr_part ::= expr:e PTVIRG {: System.out.println("Resultado = " + e); :}`, então a
primeira linha produz:

```
Resultado = 33
```

Processando o `teste.txt` completo da base:

```
2 + 4 * 7 + 3;     →  Resultado = 33
12 / 3 / 4;        →  Resultado = 1     (inteiro: (12/3)/4 = 4/4 = 1)
4 + 8 / 3;         →  Resultado = 6     (inteiro: 4 + (8/3) = 4 + 2 = 6)
(4 + 8) / 3;       →  Resultado = 4     ((12)/3 = 4)
12 / 4 / 2;        →  Resultado = 1     (((12/4)/2) = (3/2) = 1)
```

> Os valores acima usam **aritmética inteira** (`NUM` é `Integer` na base/Roteiro01).
> A partir do Roteiro03, `NUM` é `Double` e divisões passam a produzir frações
> (ex.: `8 / 3 = 2.666...`). Veja [evolucao-roteiros.md](evolucao-roteiros.md).

### Passo 6.4 — Exemplo com variáveis (Roteiro08)

Para o `teste.txt` do Roteiro08:

```
int x;
x = 5;
while (x) {
    x = 4;
}
```

Saída **real** (validada executando o Roteiro08):

```
Semantica: Variavel 'x' do tipo int declarada.
Atribuicao realizada: 1.0 = 5.0
Atribuicao realizada: 1.0 = 4.0
Estrutura WHILE processada.
Compilação concluída.
Arquivo sem erros de sintaxe!
```

> ⚠️ Observe o `1.0` no lado esquerdo da atribuição (`1.0 = 5.0`). Isso acontece porque
> o `statement` imprime o **valor** do `designator` (`d`), e a ação
> `designator ::= IDENT:id {: checarVariavel(id); RESULT = 1.0; :}` sempre retorna
> `1.0` — o **nome** da variável não é propagado. É a limitação L9 (ver
> [limitacoes-e-referencias.md](limitacoes-e-referencias.md)). Os valores `5.0`/`4.0`
> aparecem com casa decimal porque `NUM` é `Double`.

---

## 7. Problemas comuns

| Sintoma | Causa provável | Solução |
|---------|----------------|---------|
| `O arquivo 'teste.txt' nao foi encontrado` | Executou `Main` fora da pasta `bin` do roteiro. | Rode a partir da pasta que contém `teste.txt`. |
| Erro de compilação sobre `sym.XXX` | Terminal usado no `Scanner.flex` não declarado no `Parser.cup`. | Declare o terminal no `Parser.cup` e recompile. |
| `JAVA_HOME` não reconhecido | Variável não definida. | Defina `JAVA_HOME` apontando para o JDK. |
| Análise para no meio do arquivo | Caractere inválido caiu na regra `[^]` (retorna `EOF`). | Remova o caractere não suportado (ver [analisador-lexico.md](analisador-lexico.md#tratamento-de-erros-léxicos)). |

---

## Próximo documento

- [evolucao-roteiros.md](evolucao-roteiros.md) — o que muda em cada roteiro.
- [testes.md](testes.md) — casos de teste válidos e inválidos.
