lines <- readLines(file('stdin'))
lines <- lines[nzchar(trimws(lines))]
getv <- function(pat) {
  l <- lines[grepl(pat, lines, ignore.case = TRUE)][1]
  trimws(sub("^[^:]*:", "", l))
}
seed <- getv("seed")
start <- as.numeric(getv("start"))
len <- as.numeric(getv("length"))
sl <- nchar(seed)
chars <- strsplit(seed, "")[[1]]

Lf <- function(n) sl + n * (n + 1) / 2

charAt <- function(p) {
  while (p > sl) {
    d <- p - sl
    n <- ceiling((-1 + sqrt(1 + 8 * d)) / 2)
    while (n > 0 && Lf(n - 1) >= p) n <- n - 1
    while (Lf(n) < p) n <- n + 1
    k <- p - Lf(n - 1)
    p <- 2 * n - k
  }
  chars[p]
}

solve <- function(s) {
  out <- character(len)
  for (i in seq_len(len)) out[i] <- charAt(s + i - 1)
  paste(out, collapse = "")
}

cat(solve(start), "\n", sep = "")
cat(solve(start + 1e14), "\n", sep = "")
