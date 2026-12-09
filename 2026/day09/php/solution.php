<?php
$lines = preg_split('/\R/', trim(stream_get_contents(STDIN)));
$h = count($lines);
$w = 0;
foreach ($lines as $l) { $w = max($w, strlen($l)); }
$W = $w + 2;
$N = ($h + 2) * $W;
$sd = [3, 12, 10, 6, 9, 5]; // | - F 7 L J ; bits U=1 D=2 L=4 R=8
$wt = [2, 3, 5, 7, 11, 13];
$chars = ['|' => 0, '-' => 1, 'F' => 2, '7' => 3, 'L' => 4, 'J' => 5];
$delta = [-$W, $W, -1, 1];
$bitToSh = [1 => 0, 2 => 1, 4 => 2, 8 => 3, 16 => 4, 32 => 5];
$cc = array_fill(0, 64, 0);
$cn = array_fill(0, 64, 0);
$andT = array_fill(0, 64, 15);
for ($m = 0; $m < 64; $m++) {
    for ($s = 0; $s < 6; $s++) {
        if (($m >> $s) & 1) {
            $cc[$m] |= $sd[$s];
            $cn[$m] |= (~$sd[$s]) & 15;
            $andT[$m] &= $sd[$s];
        }
    }
}
$dirShapes = [0, 0, 0, 0];
for ($d = 0; $d < 4; $d++) {
    for ($s = 0; $s < 6; $s++) if (($sd[$s] >> $d) & 1) $dirShapes[$d] |= 1 << $s;
}
$pc = [0, 1, 1, 2, 1, 2, 2, 3, 1, 2, 2, 3, 2, 3, 3, 4];
$obs = array_fill(0, $N, true);
$m0 = array_fill(0, $N, 0);
$cells = [];
for ($r = 0; $r < $h; $r++) {
    $len = strlen($lines[$r]);
    for ($c = 0; $c < $w; $c++) {
        $ch = $c < $len ? $lines[$r][$c] : '#';
        $i = ($r + 1) * $W + $c + 1;
        if ($ch === '#') continue;
        $obs[$i] = false;
        $cells[] = $i;
        $m0[$i] = isset($chars[$ch]) ? (1 << $chars[$ch]) : 63;
    }
}
$nc = count($cells);

function propagate(array &$m, array $queue): bool {
    global $obs, $cc, $cn, $sd, $delta;
    $inq = [];
    foreach ($queue as $q) $inq[$q] = true;
    while ($queue) {
        $i = array_pop($queue);
        unset($inq[$i]);
        $mk = $m[$i];
        $nm = $mk;
        for ($s = 0; $s < 6; $s++) {
            if (!(($mk >> $s) & 1)) continue;
            $dirs = $sd[$s];
            $ok = true;
            for ($d = 0; $d < 4; $d++) {
                $nb = $i + $delta[$d];
                $ob = 1 << ($d ^ 1);
                if ($obs[$nb]) { $a = 0; $b = 15; }
                else { $a = $cc[$m[$nb]]; $b = $cn[$m[$nb]]; }
                if (($dirs >> $d) & 1) {
                    if (!($a & $ob)) { $ok = false; break; }
                } else {
                    if (!($b & $ob)) { $ok = false; break; }
                }
            }
            if (!$ok) $nm &= ~(1 << $s);
        }
        if ($nm !== $mk) {
            if ($nm === 0) return false;
            $m[$i] = $nm;
            for ($d = 0; $d < 4; $d++) {
                $nb = $i + $delta[$d];
                if (!$obs[$nb] && !isset($inq[$nb])) {
                    $inq[$nb] = true;
                    $queue[] = $nb;
                }
            }
        }
    }
    return true;
}

$m = $m0;
propagate($m, $cells);

// Part 1
$t = 0;
foreach ($cells as $i) {
    $x = $m[$i];
    if ($x !== 0 && ($x & ($x - 1)) === 0) {
        $s = $bitToSh[$x];
        $r = intdiv($i, $W) - 1;
        $c = $i % $W - 1;
        $t += $wt[$s] * (1 + $r + 1000 * $c);
    }
}
echo $t, PHP_EOL;

// Part 2
function solve(array $m, array $queue): ?array {
    global $cells, $nc, $N, $W, $obs, $andT, $pc, $dirShapes, $delta;
    while (true) {
        if (!propagate($m, $queue)) return null;
        $queue = [];
        $F = [];
        $p = range(0, $N - 1);
        $cyc = [];
        foreach ($cells as $i) {
            $f = $andT[$m[$i]];
            $F[$i] = $f;
        }
        foreach ($cells as $i) {
            $f = $F[$i];
            if ($f & 2) {
                $a = $i; while ($p[$a] !== $a) { $p[$a] = $p[$p[$a]]; $a = $p[$a]; }
                $b = $i + $W; while ($p[$b] !== $b) { $p[$b] = $p[$p[$b]]; $b = $p[$b]; }
                if ($a === $b) $cyc[] = $a; else $p[$a] = $b;
            }
            if ($f & 8) {
                $a = $i; while ($p[$a] !== $a) { $p[$a] = $p[$p[$a]]; $a = $p[$a]; }
                $b = $i + 1; while ($p[$b] !== $b) { $p[$b] = $p[$p[$b]]; $b = $p[$b]; }
                if ($a === $b) $cyc[] = $a; else $p[$a] = $b;
            }
        }
        $root = [];
        $size = [];
        foreach ($cells as $i) {
            $a = $i; while ($p[$a] !== $a) { $p[$a] = $p[$p[$a]]; $a = $p[$a]; }
            $root[$i] = $a;
            $size[$a] = ($size[$a] ?? 0) + 1;
        }
        foreach ($cyc as $c) {
            $a = $c; while ($p[$a] !== $a) { $a = $p[$a]; }
            if ($size[$a] !== $nc) return null;
        }
        $changed = false;
        foreach ($cells as $i) {
            if ($pc[$F[$i]] !== 1) continue;
            $r = $root[$i];
            if ($size[$r] >= $nc) continue;
            for ($d = 0; $d < 4; $d++) {
                if ($F[$i] & (1 << $d)) continue;
                $nb = $i + $delta[$d];
                if ($obs[$nb] || $nb === $i) continue;
                if ($pc[$F[$nb]] !== 1 || $root[$nb] !== $r) continue;
                if ($m[$i] & $dirShapes[$d]) {
                    $m[$i] &= ~$dirShapes[$d];
                    if ($m[$i] === 0) return null;
                    $queue[] = $i;
                    $changed = true;
                }
                $od = $d ^ 1;
                if ($m[$nb] & $dirShapes[$od]) {
                    $m[$nb] &= ~$dirShapes[$od];
                    if ($m[$nb] === 0) return null;
                    $queue[] = $nb;
                    $changed = true;
                }
            }
        }
        if ($changed) {
            $q2 = [];
            foreach ($queue as $q) {
                $q2[] = $q;
                for ($d = 0; $d < 4; $d++) {
                    $nb = $q + $delta[$d];
                    if (!$obs[$nb]) $q2[] = $nb;
                }
            }
            $queue = array_values(array_unique($q2));
            continue;
        }
        break;
    }
    $pick = -1;
    foreach ($cells as $i) {
        $x = $m[$i];
        if (($x & ($x - 1)) !== 0) { $pick = $i; break; }
    }
    if ($pick < 0) return $m;
    $dom = $m[$pick];
    for ($s = 0; $s < 6; $s++) {
        if (!(($dom >> $s) & 1)) continue;
        $m2 = $m;
        $m2[$pick] = 1 << $s;
        $q = [$pick];
        for ($d = 0; $d < 4; $d++) {
            $nb = $pick + $delta[$d];
            if (!$obs[$nb]) $q[] = $nb;
        }
        $res = solve($m2, $q);
        if ($res !== null) return $res;
    }
    return null;
}

$res = solve($m, []);
$t = 0;
if ($res !== null) {
    foreach ($cells as $i) {
        $x = $res[$i];
        if ($x !== 0 && ($x & ($x - 1)) === 0) {
            $s = $bitToSh[$x];
            $r = intdiv($i, $W) - 1;
            $c = $i % $W - 1;
            $t += $wt[$s] * (1 + $r + 1000 * $c);
        }
    }
}
echo $t, PHP_EOL;
