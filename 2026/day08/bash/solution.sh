#!/bin/bash
mapfile -t lines
seed=""
start=""
plen=""
for l in "${lines[@]}"; do
  [[ -z "${l// /}" ]] && continue
  l="${l%"${l##*[![:space:]]}"}"
  tok="${l##*[: ]}"
  if [[ -z "$seed" ]]; then seed="$tok"
  elif [[ -z "$start" ]]; then start="$tok"
  elif [[ -z "$plen" ]]; then plen="$tok"
  fi
done
len0=${#seed}

solve() {
  local s=$1 out="" i p lo hi mid n k
  for ((i = 0; i < plen; i++)); do
    p=$((s + i))
    while ((p > len0)); do
      lo=1
      hi=30000000
      while ((lo < hi)); do
        mid=$(((lo + hi) / 2))
        if ((len0 + mid * (mid + 1) / 2 >= p)); then hi=$mid; else lo=$((mid + 1)); fi
      done
      n=$lo
      k=$((p - len0 - (n - 1) * n / 2))
      p=$((2 * n - k))
    done
    out+="${seed:p-1:1}"
  done
  echo "$out"
}

solve "$start"
solve $((start + 100000000000000))
