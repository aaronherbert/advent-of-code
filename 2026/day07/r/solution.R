lines <- trimws(readLines(file('stdin')))
lines <- lines[nzchar(lines)]
pos <- new.env()
rules <- list()
for (l in lines) {
  m <- regmatches(l, regexec("^(\\S+) is at ([+-]?[0-9]+),([+-]?[0-9]+)$", l))[[1]]
  if (length(m) > 0) {
    assign(m[2], c(as.numeric(m[3]), as.numeric(m[4])), envir = pos)
    next
  }
  m <- regmatches(l, regexec("^(\\S+) is between (\\S+) and (\\S+)$", l))[[1]]
  if (length(m) > 0) {
    rules[[length(rules) + 1]] <- list(t = "b", n = m[2], a = m[3], b = m[4])
    next
  }
  m <- regmatches(l, regexec("^(\\S+) is ([+-]?[0-9]+),([+-]?[0-9]+) from (\\S+)$", l))[[1]]
  if (length(m) > 0) {
    rules[[length(rules) + 1]] <- list(t = "f", n = m[2],
      d = c(as.numeric(m[3]), as.numeric(m[4])), a = m[5])
  }
}
has <- function(k) exists(k, envir = pos, inherits = FALSE)
repeat {
  progress <- FALSE
  for (r in rules) {
    if (r$t == "f") {
      hn <- has(r$n); ha <- has(r$a)
      if (ha && !hn) {
        assign(r$n, get(r$a, envir = pos) + r$d, envir = pos); progress <- TRUE
      } else if (hn && !ha) {
        assign(r$a, get(r$n, envir = pos) - r$d, envir = pos); progress <- TRUE
      }
    } else {
      hn <- has(r$n); ha <- has(r$a); hb <- has(r$b)
      if (ha && hb && !hn) {
        assign(r$n, (get(r$a, envir = pos) + get(r$b, envir = pos)) / 2, envir = pos); progress <- TRUE
      } else if (hn && ha && !hb) {
        assign(r$b, 2 * get(r$n, envir = pos) - get(r$a, envir = pos), envir = pos); progress <- TRUE
      } else if (hn && hb && !ha) {
        assign(r$a, 2 * get(r$n, envir = pos) - get(r$b, envir = pos), envir = pos); progress <- TRUE
      }
    }
  }
  if (!progress) break
}

# Remaining unknowns: solve linear system
unk <- character(0)
for (r in rules) {
  for (nm in c(r$n, r$a, r$b)) if (!is.null(nm) && !has(nm)) unk <- c(unk, nm)
}
unk <- unique(unk)
if (length(unk) > 0) {
  nu <- length(unk)
  idx <- setNames(seq_len(nu), unk)
  res <- list()
  for (cc in 1:2) {
    rows <- list()
    for (r in rules) {
      row <- numeric(nu + 1)
      add <- function(nm, coef) {
        if (has(nm)) row[nu + 1] <<- row[nu + 1] - coef * get(nm, envir = pos)[cc]
        else row[idx[[nm]]] <<- row[idx[[nm]]] + coef
      }
      if (r$t == "f") {
        add(r$n, 1); add(r$a, -1); row[nu + 1] <- row[nu + 1] + r$d[cc]
      } else {
        add(r$n, 2); add(r$a, -1); add(r$b, -1)
      }
      if (any(abs(row[1:nu]) > 0)) rows[[length(rows) + 1]] <- row
    }
    M <- do.call(rbind, rows)
    rr <- 1
    for (col in 1:nu) {
      if (rr > nrow(M)) break
      p <- rr - 1 + which.max(abs(M[rr:nrow(M), col]))
      if (abs(M[p, col]) < 1e-9) next
      if (p != rr) { tmp <- M[p, ]; M[p, ] <- M[rr, ]; M[rr, ] <- tmp }
      M[rr, ] <- M[rr, ] / M[rr, col]
      f <- M[, col]; f[rr] <- 0
      M <- M - outer(f, M[rr, ])
      rr <- rr + 1
    }
    vals <- rep(NA_real_, nu)
    for (i in seq_len(nrow(M))) {
      nz <- which(abs(M[i, 1:nu]) > 1e-9)
      if (length(nz) == 1) vals[nz] <- M[i, nu + 1] / M[i, nz]
    }
    res[[cc]] <- vals
  }
  for (j in seq_len(nu)) {
    if (!is.na(res[[1]][j]) && !is.na(res[[2]][j]))
      assign(unk[j], c(res[[1]][j], res[[2]][j]), envir = pos)
  }
}

fmt <- function(n) {
  if (!has(n)) return("-")
  p <- round(get(n, envir = pos))
  paste0(format(p[1], scientific = FALSE), ",", format(p[2], scientific = FALSE))
}
cat(fmt("SHOVEL"), "\n", sep = "")
cat(fmt("X"), "\n", sep = "")
