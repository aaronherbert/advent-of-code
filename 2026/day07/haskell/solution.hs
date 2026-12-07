module Main where

import qualified Data.Map.Strict as M
import Data.List (foldl')
import Data.Ratio

type P = (Rational, Rational)

data R = At P | Off P String | Mid String String

rd :: String -> Rational
rd ('+':s) = fromInteger (read s)
rd ('-':s) = negate (fromInteger (read s))
rd s = fromInteger (read s)

pair :: String -> P
pair s = let (a, b) = break (== ',') s in (rd a, rd (drop 1 b))

parse :: [String] -> Maybe (String, R)
parse [n, "is", "at", c] = Just (n, At (pair c))
parse [n, "is", "between", a, "and", b] = Just (n, Mid a b)
parse [n, "is", o, "from", f] = Just (n, Off (pair o) f)
parse _ = Nothing

try :: M.Map String P -> R -> Maybe P
try _ (At p) = Just p
try m (Off (dx, dy) o) = do
  (x, y) <- M.lookup o m
  Just (x + dx, y + dy)
try m (Mid a b) = do
  (x1, y1) <- M.lookup a m
  (x2, y2) <- M.lookup b m
  Just ((x1 + x2) / 2, (y1 + y2) / 2)

step :: M.Map String P -> [(String, R)] -> (M.Map String P, [(String, R)])
step m rs = foldl' f (m, []) rs
  where
    f (mm, pend) (n, r)
      | M.member n mm = (mm, pend)
      | otherwise = case try mm r of
          Just p -> (M.insert n p mm, pend)
          Nothing -> (mm, (n, r) : pend)

solve :: M.Map String P -> [(String, R)] -> M.Map String P
solve m rs =
  let (m', rs') = step m rs
  in if M.size m' == M.size m then m' else solve m' rs'

num :: Rational -> String
num r
  | denominator r == 1 = show (numerator r)
  | otherwise = show (fromRational r :: Double)

fmt :: P -> String
fmt (x, y) = num x ++ "," ++ num y

main :: IO ()
main = do
  inp <- getContents
  let rules = [ x | l <- lines inp, Just x <- [parse (words l)] ]
      m = solve M.empty rules
  putStrLn (maybe "?" fmt (M.lookup "SHOVEL" m))
  putStrLn (maybe "?" fmt (M.lookup "X" m))
