#!/bin/bash
mapfile -t lines
while ((${#lines[@]} > 0)) && [ -z "${lines[${#lines[@]}-1]}" ]; do unset 'lines[${#lines[@]}-1]'; done
H=${#lines[@]}
W=${#lines[0]}
W2=$((W+2))
N=$(( (H+2)*W2 ))
off=(-$W2 $W2 -1 1)
opp=(1 0 3 2)
pc=(0 1 1 2 1 2 2 3 1 2 2 3 2 3 3 4)
declare -a val
val[3]=2; val[12]=3; val[10]=5; val[6]=7; val[9]=11; val[5]=13
declare -A tile=([\|]=3 [-]=12 [F]=10 [7]=6 [L]=9 [J]=5 [.]=15 [#]=0)
poss=(); on=(); endp=(); len=(); inq=()
total=0
for ((i=0;i<N;i++)); do poss[i]=0; on[i]=0; endp[i]=$i; len[i]=1; inq[i]=0; done
for ((r=0;r<H;r++)); do
  line=${lines[r]}
  for ((c=0;c<W;c++)); do
    ch=${line:c:1}
    idx=$(((r+1)*W2+c+1))
    poss[idx]=${tile[$ch]}
    if [ "$ch" != "#" ]; then total=$((total+1)); fi
  done
done
# symmetrize
for ((i=0;i<N;i++)); do
  p=${poss[i]}
  ((p==0)) && continue
  for d in 0 1 2 3; do
    b=$((1<<d))
    if ((p&b)); then
      j=$((i+off[d]))
      if (( !(poss[j] & (1<<opp[d])) )); then p=$((p&~b)); fi
    fi
  done
  poss[i]=$p
done

FAIL=0; LOOPS=0
tn=0; tarr=(); tval=()
q=(); qh=0

join() {
  local a=$1 b=$2 ea eb L d bit
  ea=${endp[a]}; eb=${endp[b]}
  if ((ea==b)); then
    if ((len[a] != total)); then FAIL=1; fi
    return
  fi
  L=$((len[ea]+len[eb]))
  tarr[tn]=$((2*N+ea)); tval[tn]=${endp[ea]}; ((tn++))
  tarr[tn]=$((2*N+eb)); tval[tn]=${endp[eb]}; ((tn++))
  tarr[tn]=$((3*N+ea)); tval[tn]=${len[ea]}; ((tn++))
  tarr[tn]=$((3*N+eb)); tval[tn]=${len[eb]}; ((tn++))
  endp[ea]=$eb; endp[eb]=$ea; len[ea]=$L; len[eb]=$L
  if ((L<total)); then
    for d in 0 1 2 3; do
      if ((ea+off[d]==eb)); then
        bit=$((1<<d))
        if (( (poss[ea]&bit) && !(on[ea]&bit) )); then
          setOff $ea $d
        fi
      fi
    done
  fi
}

setOn() {
  local i=$1 d=$2
  local j=$((i+off[d])) b=$((1<<d)) ob=$((1<<opp[d]))
  ((on[i]&b)) && return
  if (( !(poss[i]&b) )); then FAIL=1; return; fi
  tarr[tn]=$((N+i)); tval[tn]=${on[i]}; ((tn++))
  on[i]=$((on[i]|b))
  tarr[tn]=$((N+j)); tval[tn]=${on[j]}; ((tn++))
  on[j]=$((on[j]|ob))
  if ((inq[i]!=1)); then inq[i]=1; q+=("$i"); fi
  if ((inq[j]!=1)); then inq[j]=1; q+=("$j"); fi
  if ((LOOPS)); then join $i $j; fi
}

setOff() {
  local i=$1 d=$2
  local j=$((i+off[d])) b=$((1<<d)) ob=$((1<<opp[d]))
  if ((on[i]&b)); then FAIL=1; return; fi
  ((poss[i]&b)) || return
  tarr[tn]=$i; tval[tn]=${poss[i]}; ((tn++))
  poss[i]=$((poss[i]&~b))
  tarr[tn]=$j; tval[tn]=${poss[j]}; ((tn++))
  poss[j]=$((poss[j]&~ob))
  if ((inq[i]!=1)); then inq[i]=1; q+=("$i"); fi
  if ((inq[j]!=1)); then inq[j]=1; q+=("$j"); fi
}

propagate() {
  local i p o d b k
  while ((qh < ${#q[@]})); do
    i=${q[qh]}; ((qh++)); inq[i]=0
    p=${poss[i]}; o=${on[i]}
    if ((pc[p]<2 || pc[o]>2)); then FAIL=1; break; fi
    if ((p!=o)); then
      if ((pc[p]==2)); then
        for d in 0 1 2 3; do
          b=$((1<<d))
          if ((p&~o&b)); then setOn $i $d; ((FAIL)) && break 2; fi
        done
      elif ((pc[o]==2)); then
        for d in 0 1 2 3; do
          b=$((1<<d))
          if ((p&~o&b)); then setOff $i $d; ((FAIL)) && break 2; fi
        done
      fi
    fi
  done
  if ((FAIL)); then
    for ((k=qh;k<${#q[@]};k++)); do inq[${q[k]}]=0; done
  fi
  q=(); qh=0
}

undo() {
  local mk=$1 k v kind idx
  while ((tn>mk)); do
    ((tn--))
    k=${tarr[tn]}; v=${tval[tn]}
    kind=$((k/N)); idx=$((k%N))
    case $kind in
      0) poss[idx]=$v;;
      1) on[idx]=$v;;
      2) endp[idx]=$v;;
      3) len[idx]=$v;;
    esac
  done
}

sumup() {
  local r c i p s=0
  for ((r=0;r<H;r++)); do
    for ((c=0;c<W;c++)); do
      i=$(((r+1)*W2+c+1)); p=${poss[i]}
      if ((pc[p]==2)); then
        s=$((s + val[p]*(1+r+1000*c)))
      fi
    done
  done
  echo $s
}

solve() {
  local start=$1 k p o first=-1 pref=-1 i d b mk
  for ((k=start;k<N;k++)); do
    p=${poss[k]}; o=${on[k]}
    if ((p!=o)); then
      ((first<0)) && first=$k
      if ((pc[o]==1)); then pref=$k; break; fi
    fi
  done
  ((first<0)) && return 0
  i=$first
  ((pref>=0)) && i=$pref
  p=${poss[i]}; o=${on[i]}
  for d in 0 1 2 3; do
    b=$((1<<d))
    if ((p&~o&b)); then
      mk=$tn
      setOn $i $d
      ((FAIL)) || propagate
      if ((!FAIL)); then
        solve $first && return 0
      fi
      FAIL=0
      q=(); qh=0
      for ((k=0;k<0;k++)); do :; done
      undo $mk
    fi
  done
  return 1
}

# Part 1
for ((i=0;i<N;i++)); do
  if ((poss[i]!=0)); then inq[i]=1; q+=("$i"); fi
done
propagate
sumup
tn=0
# Part 2
LOOPS=1
for ((i=0;i<N;i++)); do inq[i]=0; done
q=(); qh=0
for ((i=0;i<N;i++)); do
  o=${on[i]}
  ((o==0)) && continue
  if ((o&2)); then join $i $((i+off[1])); fi
  if ((o&8)); then join $i $((i+off[3])); fi
done
for ((i=0;i<N;i++)); do
  if ((poss[i]!=0 && inq[i]!=1)); then inq[i]=1; q+=("$i"); fi
done
propagate
tn=0
solve 0
sumup
