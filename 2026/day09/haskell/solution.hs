module Main where

import Data.Array.Unboxed
import Data.Array.ST
import Control.Monad
import Control.Monad.ST
import Data.Word
import Data.Maybe (fromMaybe)

find' :: STUArray s Int Int -> Int -> ST s Int
find' par x = do
  p <- readArray par x
  if p == x then return x else do
    gp <- readArray par p
    writeArray par x gp
    find' par gp

main :: IO ()
main = do
  s <- getContents
  let ls = lines s
      h = length ls
      w = length (head ls)
      n = h * w
      g = listArray (0, n-1) (concat ls) :: UArray Int Char
      valid i = g ! i /= '#'
      inc i = let r = i `div` w; c = i `mod` w
              in [(0, 2*i) | c < w-1] ++ [(1, 2*i+1) | r < h-1]
                 ++ [(2, 2*(i-1)) | c > 0] ++ [(3, 2*(i-w)+1) | r > 0]
      other e = if even e then e `div` 2 + 1 else e `div` 2 + w
      total = length (filter valid [0..n-1])
      baseL = [ if ex then 0 else 2
              | e <- [0..2*n-1]
              , let i = e `div` 2
                    d = e `mod` 2
                    r = i `div` w
                    c = i `mod` w
                    ex = valid i && ((d == 0 && c < w-1 && valid (i+1)) || (d == 1 && r < h-1 && valid (i+w))) ]
      base = listArray (0, 2*n-1) baseL :: UArray Int Word8
      fixedDirs ch = case ch of
        '|' -> [1,3]; '-' -> [0,2]; 'F' -> [0,1]; '7' -> [1,2]
        'L' -> [0,3]; 'J' -> [2,3]; _ -> []
      ups = [ (e, if d `elem` ds then 1 else 2)
            | i <- [0..n-1], let ds = fixedDirs (g ! i), not (null ds), (d, e) <- inc i ]
      st0 = base // ups :: UArray Int Word8

      prop :: STUArray s Int Word8 -> [Int] -> ST s Bool
      prop _ [] = return True
      prop m (i:rest)
        | not (valid i) = prop m rest
        | otherwise = do
            sts <- forM (inc i) (\(_, e) -> do v <- readArray m e; return (e, v))
            let a = length [() | (_, 1) <- sts]
                unk = [e | (e, 0) <- sts]
                u = length unk
            if a > 2 || a + u < 2 then return False
            else if u > 0 && (a == 2 || a + u == 2) then do
              let v = if a == 2 then 2 else 1
              forM_ unk (\e -> writeArray m e v)
              prop m (concatMap (\e -> [e `div` 2, other e]) unk ++ rest)
            else prop m rest

      cyclePass :: STUArray s Int Word8 -> ST s Int
      cyclePass m = do
        par <- newListArray (0, n-1) [0..n-1] :: ST s (STUArray s Int Int)
        sz <- newArray (0, n-1) 1 :: ST s (STUArray s Int Int)
        okf <- foldM (\ok e -> if not ok then return False else do
                  st <- readArray m e
                  if st /= 1 then return True else do
                    ra <- find' par (e `div` 2)
                    rb <- find' par (other e)
                    if ra == rb then do
                      z <- readArray sz ra
                      return (z == total)
                    else do
                      za <- readArray sz ra
                      zb <- readArray sz rb
                      if za < zb then do writeArray par ra rb; writeArray sz rb (za+zb)
                      else do writeArray par rb ra; writeArray sz ra (za+zb)
                      return True) True [0..2*n-1]
        if not okf then return 0 else do
          (ch, u) <- foldM (\(ch, u) e -> do
                  st <- readArray m e
                  if st /= 0 then return (ch, u) else do
                    ra <- find' par (e `div` 2)
                    rb <- find' par (other e)
                    if ra == rb then do
                      z <- readArray sz ra
                      if z < total then do writeArray m e 2; return (True, u)
                      else return (ch, u+1)
                    else return (ch, u+1)) (False, 0 :: Int) [0..2*n-1]
          return (if ch then 1 else if u > 0 then 2 else 3)

      step :: Bool -> UArray Int Word8 -> Maybe (Int, Word8) -> Maybe (Bool, UArray Int Word8)
      step cyc st me = runST $ do
        m <- thaw st
        ok0 <- case me of
          Nothing -> prop m [0..n-1]
          Just (e, v) -> do
            writeArray m e v
            prop m [e `div` 2, other e]
        if not ok0 then return Nothing else
          if not cyc then do a <- freeze m; return (Just (False, a)) else
          let loop = do
                r <- cyclePass m
                case r of
                  0 -> return Nothing
                  1 -> do ok <- prop m [0..n-1]
                          if ok then loop else return Nothing
                  2 -> do a <- freeze m; return (Just (False, a))
                  _ -> do a <- freeze m; return (Just (True, a))
          in loop

      solveFrom :: UArray Int Word8 -> Maybe (UArray Int Word8)
      solveFrom st = case [e | (e, 0) <- assocs st] of
        [] -> Just st
        (e:_) -> tryE e 1 `orElse` tryE e 2
        where
          tryE e v = case step True st (Just (e, v)) of
            Nothing -> Nothing
            Just (True, a) -> Just a
            Just (False, a) -> solveFrom a
          orElse (Just x) _ = Just x
          orElse Nothing y = y

      f ds = case ds of
        [0,1] -> 5; [1,2] -> 7; [0,3] -> 11; [2,3] -> 13; [1,3] -> 2; [0,2] -> 3
        _ -> 0 :: Int
      cost arr = sum [ f ds * (1 + i `div` w + 1000 * (i `mod` w))
                     | i <- [0..n-1], valid i
                     , let ds = [d | (d, e) <- inc i, arr ! e == 1], length ds == 2 ]

      p1 = case step False st0 Nothing of
             Just (_, a) -> cost a
             Nothing -> 0
      p2 = case step True st0 Nothing of
             Nothing -> 0
             Just (True, a) -> cost a
             Just (False, a) -> maybe 0 cost (solveFrom a)
  print p1
  print (fromMaybe 0 (Just p2))
