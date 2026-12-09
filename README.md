# Interpretador de Cálculo Lambda Tipado com Tuplas

Trabalho final da disciplina de Linguagens de Programação (2026-2), Ciência da Computação, UFFS Campus Chapecó. Professor: Samuel da Silva Feitosa.

## Autores

- Niumar Girardi
- Leonardo Vitor Roth
- João Pedro Xavier

## Descrição

Este repositório contém um interpretador em Haskell para uma linguagem pequena baseada no cálculo lambda simplesmente tipado. Ele lê um programa, confere os tipos e, se não houver erro, executa a expressão e mostra o resultado.

Construido o lexer (`Lexer.hs`) e o parser é gerado pelo Happy a partir do `Parser.y`. Depois do parser, o `TypeChecker.hs` verifica os tipos e o `Interpreter.hs` executa a expressão usando semântica operacional small-step com call-by-value.

## Como compilar

É preciso ter o GHC e o Happy instalados. No Ubuntu/Debian:

```bash
sudo apt install ghc happy
```

Outra opção é instalar o GHC pelo [GHCup](https://www.haskell.org/ghcup/) e rodar `cabal install happy`. Nós usamos GHC 9.4.7 e Happy 1.20.1.1, em Linux.

Na raiz do repositório:

```bash
happy --ghc Parser.y
ghc -outputdir build -o interpreter Main.hs
```

O primeiro comando gera o `Parser.hs`. Como o arquivo gerado já está no repositório, ele só precisa ser executado quando o `Parser.y` for alterado. O segundo comando compila tudo e cria o executável `interpreter`; os arquivos intermediários ficam na pasta `build/`.

Se aparecer o erro `cannot decode byte sequence`, veja a seção de problemas comuns no final.

## Como executar

O interpretador lê o programa da entrada padrão e imprime o resultado:

```bash
./interpreter < examples/04_lambda.lc
# 12

echo '(\x : Int -> x * x) (2 + 4)' | ./interpreter
# 36
```

Também é possível rodar só `./interpreter`, digitar o programa e terminar com `Ctrl+D`.

Para rodar todos os exemplos e comparar com o resultado esperado (cada arquivo tem um comentário `-- esperado: ...`):

```bash
for f in examples/*.lc; do
  esperado=$(grep 'esperado:' "$f" | sed 's/.*esperado: //')
  obtido=$(./interpreter < "$f" 2>&1)
  [ "$obtido" = "$esperado" ] && echo "OK      $f" || echo "FALHOU  $f (esperado: $esperado, obtido: $obtido)"
done
```

## Informações adicionais

### Escrevendo programas

Um programa é uma única expressão e o valor dela é o que o interpretador imprime. Comentários começam com `--`. Um resumo da sintaxe:

```
-- aritmética (a divisão é inteira)
1 + 2 * 3 - 4 / 2

-- relacionais e booleanos
true && !(3 < 2) || 1 != 1

-- condicional
if 10 >= 5 then 10 * 10 else 0

-- função (o tipo do parâmetro é obrigatório) e aplicação
(\x : Int -> x + 1) 5

-- let
let y = 3 in y * y

-- função como parâmetro (o tipo função precisa de parênteses)
(\f : (Int -> Int) -> f (f 3)) (\n : Int -> n * 2)

-- tupla, projeção (começa em 0) e tipo tupla
let troca = \p : (Int, Bool) -> (p.1, p.0) in troca (7, true)
```

Os tipos são `Int`, `Bool`, `T1 -> T2` (associa à direita, então `Int -> Int -> Int` é `Int -> (Int -> Int)`) e `(T1, T2, ...)`.

Algumas regras que ajudam:

- Da menor para a maior precedência: `||`, `&&`, relacionais, `+ -`, `* /`, `!`, aplicação de função e projeção.
- Os relacionais não associam, então `1 < 2 < 3` é erro sintático.
- A aplicação associa à esquerda: `f a b` é `(f a) b`.
- O corpo de um lambda, de um `let` ou de um `if` vai até o fim da expressão.
- `&&` e `||` têm curto-circuito, e os argumentos de uma função são calculados antes da chamada.
- Para uma função com vários argumentos, dá para usar currying (`\x : Int -> \y : Int -> x + y`) ou receber uma tupla (`\p : (Int, Int) -> p.0 + p.1`).

Limitações da linguagem:

- Não existem números negativos literais. Em vez de `-3`, escreva `0 - 3`.
- Não existe recursão: o `let` não é recursivo e não há operador `fix`.
- Os operadores relacionais só funcionam com `Int`. Comparar dois `Bool` com `==` dá erro de tipo.
- Uma tupla precisa de pelo menos 2 elementos. `()` não existe e `(1)` é só o valor `1`.

### Sobre as tuplas

Escolhemos tuplas porque resolvem uma limitação concreta do cálculo lambda: uma função só devolve um valor, e com tuplas ela passa a poder devolver vários (o exemplo `08` troca os elementos de um par). A funcionalidade também mexe em todas as etapas do interpretador, do lexer até a execução, e tem uma regra de tipos interessante, já que o índice de `t.i` é verificado antes de o programa rodar. Além disso, tuplas são a base para estruturas como records e listas, caso o projeto evolua.

O que mudou em cada etapa:

- **Lexer:** novos tokens `TokComma` (`,`) e `TokDot` (`.`).
- **Parser:** regras para tupla (`'(' Exp ',' Exps ')'`), para projeção (`Atom '.' num`) e para o tipo tupla.
- **AST:** construtores `Tuple [Expr]` e `Proj Expr Int` em `Expr`, e `TTuple [Ty]` em `Ty`.
- **TypeChecker:** o tipo de uma tupla é um `TTuple` com o tipo de cada elemento. A projeção exige que a expressão seja uma tupla e que o índice exista.
- **Interpreter:** `isValue`, `subst`, `step` e `pretty` passaram a tratar tuplas. Os elementos são reduzidos da esquerda para a direita.

### Exemplos

A pasta `examples/` tem 10 programas:

```
01_aritmetica.lc        precedência dos operadores aritméticos
02_booleanos.lc         operadores relacionais e booleanos
03_condicional.lc       if then else
04_lambda.lc            função de ordem superior
05_let.lc               let com função de dois argumentos
06_tupla.lc             construção de tupla
07_tupla_projecao.lc    projeção t.i
08_tupla_parametro.lc   função que recebe e devolve tupla
09_tupla_aninhada.lc    tupla dentro de tupla, projeção encadeada
10_call_by_value.lc     argumento calculado antes da chamada
```

### Estrutura do repositório

```
Main.hs           liga todas as etapas
Lexer.hs          tokens, AST (Expr, Op, Ty) e análise léxica
Parser.y          gramática do Happy
Parser.hs         parser gerado pelo Happy (não editar à mão)
TypeChecker.hs    verificação de tipos
Interpreter.hs    isValue, subst, step, eval e pretty
examples/         programas de exemplo (.lc)
```

O fluxo completo está na última linha do `Main.hs`:

```haskell
main = getContents >>= putStrLn . pretty . eval . typecheck . parser . lexer
```

O `Interpreter.hs` também tem a função `execute`, que devolve todos os passos da redução de uma expressão. Ela é útil para depurar.

### Mensagens de erro

Cada etapa tem a própria mensagem. Elas saem na saída de erro, com o prefixo `interpreter:`.

```
1 @ 2     ->  Erro léxico: caractere inválido '@'
1 +       ->  Erro sintático: fim inesperado do programa
1 + true  ->  Erro de tipo: Sum exige dois operandos do tipo TInt
(1, 2).5  ->  Erro de tipo: a tupla não tem a posição 5
x + 1     ->  Erro de tipo: Variável não declarada: x
10 / 0    ->  Erro de execução: divisão por zero
```

### Problemas comuns

**`hGetContents: invalid argument (cannot decode byte sequence ...)`**: o código e os exemplos têm acentos em UTF-8. Se o terminal não estiver configurado para UTF-8, tanto o `happy` quanto o `interpreter` falham ao ler esses arquivos. Antes de compilar ou executar, rode:

```bash
export LC_ALL=C.UTF-8
```

Se esse locale não existir na sua máquina, use `pt_BR.UTF-8` ou `en_US.UTF-8`.

**`Permission denied` ou `command not found` ao rodar `./interpreter`**: compile o projeto primeiro e execute a partir da raiz do repositório.
