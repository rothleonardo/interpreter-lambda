module Lexer where

import Data.Char (isAlpha, isAlphaNum, isDigit, isSpace)

-- Tokens: cada "palavra" que o interpretador vai receber de entrada
data Token
  = TokNum Int
  | TokBool Bool
  | TokVar String
  | -- operadores
    TokSum
  | TokSub
  | TokMult
  | TokDiv
  | TokEqual
  | TokNotEqual
  | TokLess
  | TokGreater
  | TokLessEq
  | TokGreaterEq
  | TokAnd
  | TokOr
  | TokNot
  | -- palavras reservadas
    TokIf
  | TokThen
  | TokElse
  | TokLet
  | TokIn
  | TokTInt
  | TokTBool
  | -- símbolos
    TokAssign
  | TokLambda
  | TokColon
  | TokArrow
  | TokComma
  | TokDot
  | TokOpenPar
  | TokClosePar
  deriving (Show, Eq)

-- Operadores binários
data Op
  = Sum
  | Sub
  | Mult
  | Div
  | Equal
  | NotEqual
  | Less
  | Greater
  | LessEq
  | GreaterEq
  | And
  | Or
  deriving (Show, Eq)

-- AST
data Expr
  = Num Int
  | Boolean Bool
  | Var String
  | BinOp Op Expr Expr
  | Not Expr -- !e
  | If Expr Expr Expr
  | Lam String Ty Expr
  | App Expr Expr
  | Let String Expr Expr
  | Tuple [Expr]
  | Proj Expr Int
  deriving (Show, Eq)

-- Tipos da linguagem
data Ty
  = TInt
  | TBool
  | TFun Ty Ty
  | TTuple [Ty]
  deriving (Show, Eq)

lexer :: String -> [Token]
lexer [] = []
-- ignora comentários
lexer ('-' : '-' : cs) = lexer (dropWhile (/= '\n') cs)
lexer ('-' : '>' : cs) = TokArrow : lexer cs
lexer ('=' : '=' : cs) = TokEqual : lexer cs
lexer ('!' : '=' : cs) = TokNotEqual : lexer cs
lexer ('<' : '=' : cs) = TokLessEq : lexer cs
lexer ('>' : '=' : cs) = TokGreaterEq : lexer cs
lexer ('&' : '&' : cs) = TokAnd : lexer cs
lexer ('|' : '|' : cs) = TokOr : lexer cs
lexer ('+' : cs) = TokSum : lexer cs
lexer ('-' : cs) = TokSub : lexer cs
lexer ('*' : cs) = TokMult : lexer cs
lexer ('/' : cs) = TokDiv : lexer cs
lexer ('<' : cs) = TokLess : lexer cs
lexer ('>' : cs) = TokGreater : lexer cs
lexer ('!' : cs) = TokNot : lexer cs
lexer ('=' : cs) = TokAssign : lexer cs
lexer ('\\' : cs) = TokLambda : lexer cs
lexer (':' : cs) = TokColon : lexer cs
lexer (',' : cs) = TokComma : lexer cs
lexer ('.' : cs) = TokDot : lexer cs
lexer ('(' : cs) = TokOpenPar : lexer cs
lexer (')' : cs) = TokClosePar : lexer cs
lexer (c : cs)
  | isSpace c = lexer cs
  | isDigit c = lexNum (c : cs)
  | isAlpha c = lexWord (c : cs)
  | otherwise = error ("Erro léxico: caractere inválido '" ++ [c] ++ "'")

-- Lê dígitos consecutivos e forma um número
lexNum :: String -> [Token]
lexNum cs =
  let (digits, rest) = span isDigit cs
   in TokNum (read digits) : lexer rest

-- Decide se é palavra reservada ou nome de variável
lexWord :: String -> [Token]
lexWord cs =
  let (word, rest) = span isAlphaNum cs
   in keyword word : lexer rest

keyword :: String -> Token
keyword "true" = TokBool True
keyword "false" = TokBool False
keyword "if" = TokIf
keyword "then" = TokThen
keyword "else" = TokElse
keyword "let" = TokLet
keyword "in" = TokIn
keyword "Int" = TokTInt
keyword "Bool" = TokTBool
keyword name = TokVar name
