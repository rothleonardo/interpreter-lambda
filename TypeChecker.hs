module TypeChecker where

import Lexer

-- contexto, lista de variáveis com seu tipo
type Ctx = [(String, Ty)]

-- devolve o tipo da expressão ou uma mensagem de erro
typeof :: Ctx -> Expr -> Either String Ty
typeof _ (Num _) = Right TInt
typeof _ (Boolean _) = Right TBool
typeof ctx (Var x) =
  case lookup x ctx of
    Just t -> Right t
    Nothing -> Left ("Variável não declarada: " ++ x)
typeof ctx (BinOp op e1 e2) = do
  t1 <- typeof ctx e1
  t2 <- typeof ctx e2
  let (tArg, tRes) = opType op
  if t1 == tArg && t2 == tArg
    then Right tRes
    else Left (show op ++ " exige dois operandos do tipo " ++ show tArg)
typeof ctx (Not e) = do
  t <- typeof ctx e
  if t == TBool
    then Right TBool
    else Left "'!' exige um booleano"
typeof ctx (If c e1 e2) = do
  tc <- typeof ctx c
  t1 <- typeof ctx e1
  t2 <- typeof ctx e2
  if tc /= TBool
    then Left "a condição do 'if' deve ser booleana"
    else
      if t1 /= t2
        then Left "os ramos do 'if' devem ter o mesmo tipo"
        else Right t1
typeof ctx (Lam x t body) = do
  tBody <- typeof ((x, t) : ctx) body
  Right (TFun t tBody)
typeof ctx (App e1 e2) = do
  tf <- typeof ctx e1
  ta <- typeof ctx e2
  case tf of
    TFun tIn tOut ->
      if tIn == ta
        then Right tOut
        else Left ("argumento do tipo errado. Esperado: " ++ show tIn ++ " Recebido: " ++ show ta)
    _ -> Left "tentativa de aplicar algo que não é função"
typeof ctx (Let x e1 e2) = do
  t1 <- typeof ctx e1
  typeof ((x, t1) : ctx) e2
-- o tipo da tupla é a tupla dos tipos dos elementos
typeof ctx (Tuple es) = do
  ts <- mapM (typeof ctx) es
  Right (TTuple ts)
typeof ctx (Proj e i) = do
  t <- typeof ctx e
  case t of
    TTuple ts ->
      if i < length ts
        then Right (ts !! i)
        else Left ("a tupla não tem a posição " ++ show i)
    _ -> Left "'.' só pode ser usado em tuplas"

-- tipo dos operandos e tipo do resultado de cada operador
opType :: Op -> (Ty, Ty)
opType Sum = (TInt, TInt)
opType Sub = (TInt, TInt)
opType Mult = (TInt, TInt)
opType Div = (TInt, TInt)
opType And = (TBool, TBool)
opType Or = (TBool, TBool)
opType _ = (TInt, TBool) -- comparações: ==, !=, <, >, <=, >=

typecheck :: Expr -> Expr
typecheck e =
  case typeof [] e of
    Right _ -> e
    Left err -> errorWithoutStackTrace ("Erro de tipo: " ++ err)
