module Main where

import Data.Array

main :: IO ()
main = do
  s <- getContents
  let ls = filter (not . null . words) (lines s)
      lastW l = last (words l)
      seed = lastW (ls !! 0)
      st = read (lastW (ls !! 1)) :: Int
      len = read (lastW (ls !! 2)) :: Int
      n = length seed
      arr = listArray (1, n) seed :: Array Int Char
      total k = n + k * (k + 1) `div` 2
      findK p = go 1 1000000000
        where
          go lo hi
            | lo >= hi = lo
            | otherwise =
                let m = (lo + hi) `div` 2
                in if total m >= p then go lo m else go (m + 1) hi
      charAt p
        | p <= n = arr ! p
        | otherwise =
            let k = findK p
                l0 = total (k - 1)
                j = p - l0
            in charAt (2 * k - j)
      solve b = map charAt [b .. b + len - 1]
  putStrLn (solve st)
  putStrLn (solve (st + 100000000000000))
