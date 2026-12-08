module Main where

import Interpreter
import Lexer
import Parser
import TypeChecker

main :: IO ()
main = getContents >>= putStrLn . pretty . eval . typecheck . parser . lexer
