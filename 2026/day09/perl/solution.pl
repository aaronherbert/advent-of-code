use strict; use warnings;
local $/;
my $in = <STDIN>;
my @lines = grep { length } split /\n/, $in;
my $H = @lines; my $W = length $lines[0];
my $N = $H * $W;
my @S = (5, 10, 6, 12, 3, 9);
my @val = (2, 3, 5, 7, 11, 13);
my %ch = ('|'=>0, '-'=>1, 'F'=>2, '7'=>3, 'L'=>4, 'J'=>5);
my %domS = (1=>5, 2=>10, 4=>6, 8=>12, 16=>3, 32=>9);
my (@has, @lack);
for my $d (0..3) {
    for my $dm (0..63) {
        my ($h, $l) = (0, 0);
        for my $s (0..5) {
            next unless $dm & (1 << $s);
            if ($S[$s] & (1 << $d)) { $h = 1 } else { $l = 1 }
        }
        $has[$d][$dm] = $h; $lack[$d][$dm] = $l;
    }
}
my (@dom, @orig, @nb);
my $total = 0;
for my $r (0..$H-1) {
    my $row = $lines[$r];
    for my $c (0..$W-1) {
        my $i = $r * $W + $c;
        my $x = substr($row, $c, 1);
        $orig[$i] = $x;
        if ($x eq '#') { $dom[$i] = 0 }
        elsif (exists $ch{$x}) { $dom[$i] = 1 << $ch{$x}; $total++ }
        else { $dom[$i] = 63; $total++ }
    }
}
for my $r (0..$H-1) {
    for my $c (0..$W-1) {
        my $i = $r * $W + $c;
        my @n = (-1, -1, -1, -1);
        $n[0] = $i - $W if $r > 0;
        $n[1] = $i + 1 if $c < $W - 1;
        $n[2] = $i + $W if $r < $H - 1;
        $n[3] = $i - 1 if $c > 0;
        for my $d (0..3) { $n[$d] = -1 if $n[$d] >= 0 && $orig[$n[$d]] eq '#' }
        $nb[$i] = \@n;
    }
}
my @trail;
my @queue; my @inq;
sub enqueue { my $i = shift; return if $orig[$i] eq '#' || $inq[$i]; $inq[$i] = 1; push @queue, $i; }
sub propagate {
    my $qp = 0;
    while ($qp < @queue) {
        my $i = $queue[$qp++];
        $inq[$i] = 0;
        my $dm = $dom[$i];
        my $nd = 0;
        my $n = $nb[$i];
        for my $s (0..5) {
            next unless $dm & (1 << $s);
            my $ok = 1;
            for my $d (0..3) {
                my $j = $n->[$d];
                if ($S[$s] & (1 << $d)) {
                    unless ($j >= 0 && $has[$d ^ 2][$dom[$j]]) { $ok = 0; last }
                } else {
                    if ($j >= 0 && !$lack[$d ^ 2][$dom[$j]]) { $ok = 0; last }
                }
            }
            $nd |= 1 << $s if $ok;
        }
        if ($nd != $dm) {
            push @trail, $i, $dm;
            $dom[$i] = $nd;
            if ($nd == 0) {
                for my $k ($qp..$#queue) { $inq[$queue[$k]] = 0 }
                @queue = ();
                return 0;
            }
            for my $d (0..3) { enqueue($n->[$d]) if $n->[$d] >= 0 }
            enqueue($i);
        }
    }
    @queue = ();
    return 1;
}
sub undo {
    my $m = shift;
    while (@trail > $m) { my $old = pop @trail; my $i = pop @trail; $dom[$i] = $old; }
}
sub walk_bad {
    my $s = shift;
    my $dm = $domS{$dom[$s]};
    my $d = 0; $d++ until $dm & (1 << $d);
    my $cur = $s; my $len = 0;
    while (1) {
        my $j = $nb[$cur][$d];
        $len++;
        return 0 if $j < 0 || $len > $N;
        my $dj = $dom[$j];
        return 0 if !exists $domS{$dj};
        return ($len < $total ? 1 : 0) if $j == $s;
        my $mj = $domS{$dj};
        my $from = $d ^ 2;
        my $d2 = 0;
        $d2++ until ($mj & (1 << $d2)) && $d2 != $from;
        $cur = $j; $d = $d2;
    }
}
sub cycle_bad {
    my $mark = shift;
    my %seen;
    for (my $k = $mark; $k < @trail; $k += 2) {
        my $i = $trail[$k];
        next if $seen{$i}++;
        next unless exists $domS{$dom[$i]};
        return 1 if walk_bad($i);
    }
    return 0;
}
for my $i (0..$N-1) { enqueue($i) }
propagate();
sub fval {
    my ($i, $s) = @_;
    my ($r, $c) = (int($i / $W), $i % $W);
    return $val[$s] * (1 + $r + 1000 * $c);
}
my $p1 = 0;
for my $i (0..$N-1) {
    my $d = $dom[$i];
    next if $d == 0 || ($d & ($d - 1));
    my $s = 0; $s++ while !($d & (1 << $s));
    $p1 += fval($i, $s);
}
my @stack;
sub next_undecided {
    my $p = shift;
    while ($p < $N) {
        my $d = $dom[$p];
        return $p if $d & ($d - 1);
        $p++;
    }
    return -1;
}
my $c0 = next_undecided(0);
while ($c0 >= 0) {
    my @opts = grep { $dom[$c0] & (1 << $_) } 0..5;
    push @stack, [$c0, \@opts, scalar(@trail)];
    while (1) {
        my $f = $stack[-1];
        if (!@{$f->[1]}) {
            pop @stack;
            die "no solution" unless @stack;
            undo($stack[-1][2]);
            next;
        }
        my $s = shift @{$f->[1]};
        undo($f->[2]);
        my $cell = $f->[0];
        push @trail, $cell, $dom[$cell];
        $dom[$cell] = 1 << $s;
        enqueue($cell);
        for my $d (0..3) { enqueue($nb[$cell][$d]) if $nb[$cell][$d] >= 0 }
        last if propagate() && !cycle_bad($f->[2]);
        undo($f->[2]);
    }
    $c0 = next_undecided($stack[-1][0]);
}
my $p2 = 0;
for my $i (0..$N-1) {
    next if $orig[$i] eq '#';
    my $d = $dom[$i]; my $s = 0; $s++ while !($d & (1 << $s));
    $p2 += fval($i, $s);
}
print "$p1\n$p2\n";
