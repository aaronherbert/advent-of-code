con <- file('stdin')
lines <- readLines(con)
close(con)
lines <- lines[nzchar(lines)]
fr <- integer(0); to <- integer(0)
parts <- strsplit(lines, "-", fixed = TRUE)
fl <- vector("list", length(lines)); tl <- vector("list", length(lines))
for (i in seq_along(parts)) {
  a <- as.integer(parts[[i]][1])
  b <- as.integer(strsplit(parts[[i]][2], ",", fixed = TRUE)[[1]])
  fl[[i]] <- rep(a, length(b)); tl[[i]] <- b
}
f <- unlist(fl); t <- unlist(tl)
ef <- c(f, t); et <- c(t, f)
mx <- max(ef)
key <- unique(ef * (mx + 1) + et)
ef <- as.integer(key %/% (mx + 1)); et <- as.integer(key %% (mx + 1))
o <- order(ef); ef <- ef[o]; et <- et[o]
deg <- tabulate(ef, mx)
start <- c(0, cumsum(deg))
nodes <- which(deg > 0)
N <- as.integer(round(sqrt(length(nodes))))
bfs <- function(s) {
  dist <- rep(-1L, mx)
  q <- integer(length(nodes)); q[1] <- s; dist[s] <- 0L
  h <- 1; tl <- 1
  while (h <= tl) {
    u <- q[h]; h <- h + 1
    if (deg[u] > 0) {
      nb <- et[(start[u] + 1):(start[u] + deg[u])]
      nb <- nb[dist[nb] < 0]
      if (length(nb)) {
        dist[nb] <- dist[u] + 1L
        q[(tl + 1):(tl + length(nb))] <- nb
        tl <- tl + length(nb)
      }
    }
  }
  dist
}
corners <- which(deg == 2)
c0 <- corners[1]
d0 <- bfs(c0)
c1 <- corners[d0[corners] == N - 1][1]
d1 <- bfs(c1)
x <- (d0 - d1 + (N - 1)) / 2
y <- (d0 + d1 - (N - 1)) / 2
mid <- (N - 1) / 2
ans1 <- which(deg > 0 & x == mid & y == mid)
cat(ans1[1], "\n", sep = "")
tg <- list(c(47, 30), c(29, 59), c(56, 35))
Ms <- list()
for (s1 in c(-1, 1)) for (s2 in c(-1, 1)) {
  Ms[[length(Ms) + 1]] <- c(s1, 0, 0, s2)
  Ms[[length(Ms) + 1]] <- c(0, s1, s2, 0)
}
res <- "-"
for (M in Ms) {
  tr <- function(id) c(M[1] * x[id] + M[2] * y[id], M[3] * x[id] + M[4] * y[id])
  off <- tg[[1]] - tr(1)
  ok <- all(tr(2) + off == tg[[2]]) && all(tr(3) + off == tg[[3]])
  if (ok) {
    p <- tr(2026) + off
    res <- sprintf("%.0f,%.0f", p[1], p[2])
    break
  }
}
cat(res, "\n", sep = "")
