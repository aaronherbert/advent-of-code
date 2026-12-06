module Main (main) where

import qualified Data.IntMap.Strict as M
import Data.Ratio
import Data.List (sort, nub)

type G = M.IntMap [Int]

bfs :: G -> Int -> M.IntMap Int
bfs g s = go (M.singleton s 0) [s] 0
  where
    go dist [] _ = dist
    go dist fr d =
      let (dist', nxt) = foldl step (dist, []) fr
          step (ds, acc) u = foldl (\(ds2, a2) v -> if M.member v ds2 then (ds2, a2) else (M.insert v (d+1) ds2, v:a2)) (ds, acc) (M.findWithDefault [] u g)
      in go dist' nxt (d+1)

main :: IO ()
main = do
  s <- getContents
  let conv c = if c == '-' || c == ',' then ' ' else c
      rows = [map read (words (map conv l)) :: [Int] | l <- lines s, not (null (words l))]
      edges = concat [[(a,b),(b,a)] | (a:bs) <- rows, b <- bs]
      g = M.map nub (M.fromListWith (++) [(a,[b]) | (a,b) <- edges])
      cnt = M.size g
      n = head [k | k <- [1..], k*k >= cnt]
      corners = sort [k | (k,v) <- M.toList g, length v == 2]
      a = head corners
      dA = bfs g a
      b = head [c | c <- corners, M.lookup c dA == Just (n-1)]
      dB = bfs g b
      coord v = let da = dA M.! v; db = dB M.! v
                    x = (da - db + n - 1) `div` 2
                in (x, da - x)
      m = (n-1) `div` 2
      mid = head [v | v <- M.keys g, coord v == (m,m)]
      r :: Int -> Rational
      r = fromIntegral
      pt v = let (x,y) = coord v in (r x, r y)
      (x1,y1) = pt 1
      (x2,y2) = pt 2
      (x3,y3) = pt 3
      (px,py) = pt 2026
      (ux,uy) = (x2-x1, y2-y1)
      (vx,vy) = (x3-x1, y3-y1)
      (wx,wy) = (px-x1, py-y1)
      det = ux*vy - uy*vx
      al = (wx*vy - wy*vx) / det
      be = (ux*wy - uy*wx) / det
      (q1x,q1y) = (47,30) :: (Rational,Rational)
      (ax,ay) = (29-47, 59-30)
      (bx,by) = (56-47, 35-30)
      rx = q1x + al*ax + be*bx
      ry = q1y + al*ay + be*by
      sh q = if denominator q == 1 then show (numerator q) else show (numerator q) ++ "/" ++ show (denominator q)
  print mid
  putStrLn (sh rx ++ "," ++ sh ry)
