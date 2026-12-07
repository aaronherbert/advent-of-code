#!/bin/bash
mapfile -t lines
declare -A px py
re_at='^([A-Z]+) is at ([-+]?[0-9]+),([-+]?[0-9]+)$'
re_from='^([A-Z]+) is ([-+]?[0-9]+),([-+]?[0-9]+) from ([A-Z]+)$'
re_btw='^([A-Z]+) is between ([A-Z]+) and ([A-Z]+)$'

num() {
  local v=$1 s=""
  if [[ $v == [-+]* ]]; then s=${v:0:1}; v=${v:1}; fi
  [[ $s == + ]] && s=""
  R=$(( ${s}10#$v ))
}

pending=()
for l in "${lines[@]}"; do
  l=${l%$'\r'}
  if [[ $l =~ $re_at ]]; then
    n=${BASH_REMATCH[1]}
    num "${BASH_REMATCH[2]}"; px[$n]=$R
    num "${BASH_REMATCH[3]}"; py[$n]=$R
  elif [[ $l =~ $re_from || $l =~ $re_btw ]]; then
    pending+=("$l")
  fi
done

changed=1
while (( changed )); do
  changed=0
  np=()
  for l in "${pending[@]}"; do
    if [[ $l =~ $re_from ]]; then
      t=${BASH_REMATCH[1]}; s=${BASH_REMATCH[4]}
      num "${BASH_REMATCH[2]}"; dx=$R
      num "${BASH_REMATCH[3]}"; dy=$R
      if [[ -v px[$t] && -v px[$s] ]]; then
        continue
      elif [[ -v px[$s] ]]; then
        px[$t]=$(( px[$s] + dx )); py[$t]=$(( py[$s] + dy )); changed=1
      elif [[ -v px[$t] ]]; then
        px[$s]=$(( px[$t] - dx )); py[$s]=$(( py[$t] - dy )); changed=1
      else
        np+=("$l")
      fi
    elif [[ $l =~ $re_btw ]]; then
      t=${BASH_REMATCH[1]}; a=${BASH_REMATCH[2]}; b=${BASH_REMATCH[3]}
      if [[ -v px[$t] && -v px[$a] && -v px[$b] ]]; then
        continue
      elif [[ -v px[$a] && -v px[$b] ]]; then
        px[$t]=$(( (px[$a] + px[$b]) / 2 )); py[$t]=$(( (py[$a] + py[$b]) / 2 )); changed=1
      elif [[ -v px[$t] && -v px[$a] ]]; then
        px[$b]=$(( 2*px[$t] - px[$a] )); py[$b]=$(( 2*py[$t] - py[$a] )); changed=1
      elif [[ -v px[$t] && -v px[$b] ]]; then
        px[$a]=$(( 2*px[$t] - px[$b] )); py[$a]=$(( 2*py[$t] - py[$b] )); changed=1
      else
        np+=("$l")
      fi
    fi
  done
  pending=("${np[@]}")
done

echo "${px[SHOVEL]},${py[SHOVEL]}"
echo "${px[X]},${py[X]}"
