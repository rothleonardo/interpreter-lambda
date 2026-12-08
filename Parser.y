{
module Parser where
import Lexer
}

%name parser
%tokentype { Token }
%error { parseError }

%token
    num       { TokNum $$ }
    bool      { TokBool $$ }
    var       { TokVar $$ }
    '+'       { TokSum }
    '-'       { TokSub }
    '*'       { TokMult }
    '/'       { TokDiv }
    '=='      { TokEqual }
    '!='      { TokNotEqual }
    '<'       { TokLess }
    '>'       { TokGreater }
    '<='      { TokLessEq }
    '>='      { TokGreaterEq }
    '&&'      { TokAnd }
    '||'      { TokOr }
    '!'       { TokNot }
    if        { TokIf }
    then      { TokThen }
    else      { TokElse }
    let       { TokLet }
    in        { TokIn }
    Int       { TokTInt }
    Bool      { TokTBool }
    '='       { TokAssign }
    '\\'      { TokLambda }
    ':'       { TokColon }
    '->'      { TokArrow }
    ','       { TokComma }
    '.'       { TokDot }
    '('       { TokOpenPar }
    ')'       { TokClosePar }

-- precedência dos operadores
%right '||'
%right '&&'
%nonassoc '==' '!=' '<' '>' '<=' '>='
%left '+' '-'
%left '*' '/'
%right '!'

%%

-- para lambda, let e if, o corpo vai até o fim da expressão
Exp : '\\' var ':' TypeAtom '->' Exp   { Lam $2 $4 $6 }
    | let var '=' Exp in Exp           { Let $2 $4 $6 }
    | if Exp then Exp else Exp         { If $2 $4 $6 }
    | OpExp                            { $1 }

OpExp : OpExp '||' OpExp   { BinOp Or $1 $3 }
      | OpExp '&&' OpExp   { BinOp And $1 $3 }
      | OpExp '==' OpExp   { BinOp Equal $1 $3 }
      | OpExp '!=' OpExp   { BinOp NotEqual $1 $3 }
      | OpExp '<' OpExp    { BinOp Less $1 $3 }
      | OpExp '>' OpExp    { BinOp Greater $1 $3 }
      | OpExp '<=' OpExp   { BinOp LessEq $1 $3 }
      | OpExp '>=' OpExp   { BinOp GreaterEq $1 $3 }
      | OpExp '+' OpExp    { BinOp Sum $1 $3 }
      | OpExp '-' OpExp    { BinOp Sub $1 $3 }
      | OpExp '*' OpExp    { BinOp Mult $1 $3 }
      | OpExp '/' OpExp    { BinOp Div $1 $3 }
      | '!' OpExp          { Not $2 }
      | AppExp             { $1 }

-- f a b lido como (f a) b
AppExp : AppExp Atom       { App $1 $2 }
       | Atom              { $1 }

Atom : num                       { Num $1 }
     | bool                      { Boolean $1 }
     | var                       { Var $1 }
     | '(' Exp ')'               { $2 }
     | '(' Exp ',' Exps ')'      { Tuple ($2 : $4) }
     | Atom '.' num              { Proj $1 $3 }

-- para um ou mais elementos separados por vírgula
Exps : Exp                 { [$1] }
     | Exp ',' Exps        { $1 : $3 }

-- tipos: Int -> Int -> Int é lido como Int -> (Int -> Int)
Type : TypeAtom              { $1 }
     | TypeAtom '->' Type    { TFun $1 $3 }

TypeAtom : Int                       { TInt }
         | Bool                      { TBool }
         | '(' Type ')'              { $2 }
         | '(' Type ',' Types ')'    { TTuple ($2 : $4) }

Types : Type               { [$1] }
      | Type ',' Types     { $1 : $3 }

{
parseError :: [Token] -> a
parseError [] = error "Erro sintático: fim inesperado do programa"
parseError (t : _) = error ("Erro sintático no token " ++ show t)
}
