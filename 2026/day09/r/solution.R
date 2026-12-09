con <- file("stdin")
lines <- readLines(con)
close(con)
lines <- lines[nchar(lines) > 0]
H <- length(lines)
W <- max(nchar(lines))
W2 <- W + 2
n <- (H + 2) * W2
options(expressions = 500000)

sm <- c(3L, 12L, 10L, 6L, 9L, 5L)   # | - F 7 L J
base <- c(2, 3, 5, 7, 11, 13)
dbits <- c(1L, 2L, 4L, 8L)          # U D L R
off <- c(-W2, W2, -1L, 1L)
opp <- c(2L, 1L, 4L, 3L)
shapeHas <- matrix(FALSE, 6, 4)
for (k in 1:6) for (d in 1:4) shapeHas[k, d] <- bitwAnd(sm[k], dbits[d]) > 0
kbit <- 2L^(0:5)

connT <- matrix(FALSE, 65, 4)
notT <- matrix(FALSE, 65, 4)
for (s in 0:63) {
  for (k in 1:6) if (bitwAnd(s, kbit[k]) > 0) {
    for (d in 1:4) {
      if (shapeHas[k, d]) connT[s + 1, d] <- TRUE else notT[s + 1, d] <- TRUE
    }
  }
}
connT[65, ] <- FALSE
notT[65, ] <- TRUE
detT <- logical(65)
detT[c(1, 2, 4, 8, 16, 32) + 1] <- TRUE
mskOf <- integer(65)
for (k in 1:6) mskOf[kbit[k] + 1] <- sm[k]
bitIdx <- integer(16)
bitIdx[c(1, 2, 4, 8)] <- 1:4

ps0 <- rep(64L, n)
chmap <- c("|" = 1L, "-" = 2L, "F" = 3L, "7" = 4L, "L" = 5L, "J" = 6L)
for (r in 1:H) {
  ch <- strsplit(lines[r], "")[[1]]
  for (c in seq_along(ch)) {
    idx <- r * W2 + c + 1
    x <- ch[c]
    if (x == "#") ps0[idx] <- 64L
    else if (x == ".") ps0[idx] <- 63L
    else ps0[idx] <- kbit[chmap[x]]
  }
}
total <- sum(ps0 != 64L)

prop <- function(ps, stack) {
  inq <- logical(n)
  inq[stack] <- TRUE
  while (length(stack)) {
    i <- stack[length(stack)]
    stack <- stack[-length(stack)]
    inq[i] <- FALSE
    old <- ps[i]
    nb <- i + off
    rows <- ps[nb] + 1L
    nc <- connT[cbind(rows, opp)]
    nn <- notT[cbind(rows, opp)]
    new <- 0L
    for (k in 1:6) {
      if (bitwAnd(old, kbit[k]) > 0L) {
        if (all(ifelse(shapeHas[k, ], nc, nn))) new <- new + kbit[k]
      }
    }
    if (new != old) {
      ps[i] <- new
      if (new == 0L) return(NULL)
      nb <- nb[ps[nb] != 64L & !inq[nb]]
      if (length(nb)) {
        stack <- c(stack, nb)
        inq[nb] <- TRUE
      }
    }
  }
  ps
}

cycOK <- function(ps) {
  det <- detT[ps + 1L]
  msk <- mskOf[ps + 1L]
  vis <- logical(n)
  for (s in which(det)) {
    if (vis[s]) next
    cur <- s
    m <- msk[s]
    d <- if (bitwAnd(m, 1L)) 1L else if (bitwAnd(m, 2L)) 2L else if (bitwAnd(m, 4L)) 3L else 4L
    len <- 1L
    repeat {
      vis[cur] <- TRUE
      nxt <- cur + off[d]
      if (nxt == s) {
        if (len < total) return(FALSE)
        break
      }
      if (!det[nxt] || vis[nxt]) break
      came <- dbits[opp[d]]
      rem <- bitwAnd(msk[nxt], 15L - came)
      d <- bitIdx[rem]
      cur <- nxt
      len <- len + 1L
    }
  }
  TRUE
}

dfs <- function(ps) {
  if (!cycOK(ps)) return(NULL)
  und <- which(ps != 64L & !detT[ps + 1L])
  if (length(und) == 0) return(ps)
  i <- und[1]
  for (k in 1:6) {
    if (bitwAnd(ps[i], kbit[k]) > 0L) {
      p2 <- ps
      p2[i] <- kbit[k]
      nb <- i + off
      nb <- nb[p2[nb] != 64L]
      r <- prop(p2, c(i, nb))
      if (!is.null(r)) {
        res <- dfs(r)
        if (!is.null(res)) return(res)
      }
    }
  }
  NULL
}

score <- function(ps) {
  idx <- which(ps != 64L & detT[ps + 1L])
  if (length(idx) == 0) return(0)
  k <- log2(ps[idx]) + 1
  i0 <- idx - 1
  pr <- i0 %/% W2
  pc <- i0 %% W2
  fac <- 1 + (pr - 1) + 1000 * (pc - 1)
  sum(base[k] * fac)
}

st <- which(ps0 != 64L)
p1 <- prop(ps0, st)
if (is.null(p1)) {
  cat("0\n-\n")
} else {
  cat(sprintf("%.0f", score(p1)), "\n", sep = "")
  res <- dfs(p1)
  if (is.null(res)) cat("-\n") else cat(sprintf("%.0f", score(res)), "\n", sep = "")
}
