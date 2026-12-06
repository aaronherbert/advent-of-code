#!/bin/bash
declare -A adj edge X Y dA dB seen
ids=()
while IFS= read -r line; do
  line=${line%$'\r'}
  [[ -z $line ]] && continue
  a=${line%%-*}
  rest=${line#*-}
  IFS=, read -ra nbs <<< "$rest"
  for b in "${nbs[@]}"; do
    if [[ -z ${edge[$a,$b]} ]]; then
      edge[$a,$b]=1; edge[$b,$a]=1
      if [[ -z ${seen[$a]} ]]; then seen[$a]=1; ids+=("$a"); fi
      if [[ -z ${seen[$b]} ]]; then seen[$b]=1; ids+=("$b"); fi
      adj[$a]+=" $b"
      adj[$b]+=" $a"
    fi
  done
done

N=${#ids[@]}
corners=()
for id in "${ids[@]}"; do
  set -- ${adj[$id]}
  if (( $# == 2 )); then corners+=("$id"); fi
done

src=${corners[0]}
q=("$src"); dA[$src]=0; h=0
while (( h < ${#q[@]} )); do
  u=${q[h]}; ((h++))
  for v in ${adj[$u]}; do
    if [[ -z ${dA[$v]} ]]; then dA[$v]=$(( dA[$u]+1 )); q+=("$v"); fi
  done
done
n=1
while (( n*n < N )); do ((n++)); done
m=$((n-1))
B=
for c in "${corners[@]}"; do
  if (( dA[$c] == m )); then B=$c; break; fi
done
q=("$B"); dB[$B]=0; h=0
while (( h < ${#q[@]} )); do
  u=${q[h]}; ((h++))
  for v in ${adj[$u]}; do
    if [[ -z ${dB[$v]} ]]; then dB[$v]=$(( dB[$u]+1 )); q+=("$v"); fi
  done
done
for id in "${ids[@]}"; do
  x=$(( (dA[$id]-dB[$id]+m)/2 ))
  X[$id]=$x; Y[$id]=$(( dA[$id]-x ))
done

c=$((m/2))
for id in "${ids[@]}"; do
  if (( X[$id]==c && Y[$id]==c )); then echo "$id"; break; fi
done

dirs=("1 0" "0 1" "-1 0" "0 -1")
found=
for d in "${dirs[@]}"; do
  read -r ux uy <<< "$d"
  for s in 1 -1; do
    vx=$(( -s*uy )); vy=$(( s*ux ))
    tx=$(( 47 - X[1]*ux - Y[1]*vx ))
    ty=$(( 30 - X[1]*uy - Y[1]*vy ))
    ok=1
    for spec in "2 29 59" "3 56 35"; do
      read -r i px py <<< "$spec"
      cx=$(( tx + X[$i]*ux + Y[$i]*vx ))
      cy=$(( ty + X[$i]*uy + Y[$i]*vy ))
      (( cx==px && cy==py )) || ok=0
    done
    if (( ok )); then
      rx=$(( tx + X[2026]*ux + Y[2026]*vx ))
      ry=$(( ty + X[2026]*uy + Y[2026]*vy ))
      echo "$rx,$ry"
      found=1
      break 2
    fi
  done
done
if [[ -z $found ]]; then echo "-"; fi
exit 0
