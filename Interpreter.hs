module Interpreter where

import Data.List (intercalate)
import Lexer

-- value = expressão que já foi calculada
isValue :: Expr -> Bool
isValue (Num _) = True
isValue (Boolean _) = True
isValue (Lam _ _ _) = True
isValue (Tuple es) = all isValue es
isValue _ = False

-- troca a variável x pelo valor v dentro de e
subst :: String -> Expr -> Expr -> Expr
subst x v (Var y) = if x == y then v else Var y
-- se o lambda declara outro x, o x de dentro é outro e não troca
subst x v (Lam y t body) =
  if x == y
    then Lam y t body
    else Lam y t (subst x v body)
-- o novo x do let só é válido depois do in
subst x v (Let y e1 e2) =
  if x == y
    then Let y (subst x v e1) e2
    else Let y (subst x v e1) (subst x v e2)
subst x v (BinOp op e1 e2) = BinOp op (subst x v e1) (subst x v e2)
subst x v (Not e) = Not (subst x v e)
subst x v (If c e1 e2) = If (subst x v c) (subst x v e1) (subst x v e2)
subst x v (App e1 e2) = App (subst x v e1) (subst x v e2)
subst x v (Tuple es) = Tuple (map (subst x v) es)
subst x v (Proj e i) = Proj (subst x v e) i
subst _ _ e = e

-- Um único passo de execução
step :: Expr -> Expr
-- param cedo quando o lado esquerdo já decide o resultado (and/or)
step (BinOp And (Boolean False) _) = Boolean False
step (BinOp And (Boolean True) e2) = e2
step (BinOp Or (Boolean True) _) = Boolean True
step (BinOp Or (Boolean False) e2) = e2
-- se não, calcula a esquerda, depois a direita, depois o resultado
step (BinOp op e1 e2)
  | not (isValue e1) = BinOp op (step e1) e2
  | not (isValue e2) = BinOp op e1 (step e2)
  | otherwise = calc op e1 e2
step (Not (Boolean b)) = Boolean (not b)
step (Not e) = Not (step e)
step (If (Boolean True) e1 _) = e1
step (If (Boolean False) _ e2) = e2
step (If c e1 e2) = If (step c) e1 e2
-- o argumento vira valor antes de entrar na função
step (App (Lam x _ body) v)
  | isValue v = subst x v body
step (App e1 e2)
  | not (isValue e1) = App (step e1) e2
  | otherwise = App e1 (step e2)
-- let segue a mesma regra
step (Let x e1 e2)
  | isValue e1 = subst x e1 e2
  | otherwise = Let x (step e1) e2
step (Tuple es) = Tuple (stepFirst es)
step (Proj (Tuple es) i)
  | isValue (Tuple es) = es !! i
step (Proj e i) = Proj (step e) i
step e = error ("Não há passo para: " ++ show e)

-- em tuplas, dá um passo no primeiro elemento que ainda não é valor
stepFirst :: [Expr] -> [Expr]
stepFirst [] = []
stepFirst (e : es) =
  if isValue e
    then e : stepFirst es
    else step e : es

-- calcula quando os dois lados já são valores
calc :: Op -> Expr -> Expr -> Expr
calc Sum (Num a) (Num b) = Num (a + b)
calc Sub (Num a) (Num b) = Num (a - b)
calc Mult (Num a) (Num b) = Num (a * b)
calc Div (Num _) (Num 0) = errorWithoutStackTrace "Erro de execução: divisão por zero"
calc Div (Num a) (Num b) = Num (a `div` b)
calc Equal (Num a) (Num b) = Boolean (a == b)
calc NotEqual (Num a) (Num b) = Boolean (a /= b)
calc Less (Num a) (Num b) = Boolean (a < b)
calc Greater (Num a) (Num b) = Boolean (a > b)
calc LessEq (Num a) (Num b) = Boolean (a <= b)
calc GreaterEq (Num a) (Num b) = Boolean (a >= b)
calc op _ _ = error ("Operandos inválidos para " ++ show op)

-- executa step by step até chegar a um valor
eval :: Expr -> Expr
eval e = if isValue e then e else eval (step e)

-- lista com os passos de execução
execute :: Expr -> [Expr]
execute e = if isValue e then [e] else e : execute (step e)

-- converte um valor para texto
pretty :: Expr -> String
pretty (Num n) = show n
pretty (Boolean True) = "true"
pretty (Boolean False) = "false"
pretty (Lam _ _ _) = "<função>"
pretty (Tuple es) = "(" ++ intercalate ", " (map pretty es) ++ ")"
pretty e = show e
