use strict; use warnings;
local $/;
my $in = <STDIN>;
my @rules;
my %pos;
for my $l (split /\n/, $in) {
    $l =~ s/\r//;
    if ($l =~ /^(\w+) is at ([+-]?\d+),([+-]?\d+)\s*$/) {
        $pos{$1} = [$2+0, $3+0];
    } elsif ($l =~ /^(\w+) is ([+-]?\d+),([+-]?\d+) from (\w+)\s*$/) {
        push @rules, ['o', $1, $2+0, $3+0, $4];
    } elsif ($l =~ /^(\w+) is between (\w+) and (\w+)\s*$/) {
        push @rules, ['b', $1, $2, $3];
    }
}
my $changed = 1;
while ($changed) {
    $changed = 0;
    for my $r (@rules) {
        if ($r->[0] eq 'o') {
            my (undef, $n, $dx, $dy, $f) = @$r;
            if (exists $pos{$f} && !exists $pos{$n}) {
                $pos{$n} = [$pos{$f}[0]+$dx, $pos{$f}[1]+$dy]; $changed = 1;
            } elsif (exists $pos{$n} && !exists $pos{$f}) {
                $pos{$f} = [$pos{$n}[0]-$dx, $pos{$n}[1]-$dy]; $changed = 1;
            }
        } else {
            my (undef, $n, $a, $b) = @$r;
            my ($hn, $ha, $hb) = (exists $pos{$n}, exists $pos{$a}, exists $pos{$b});
            if ($ha && $hb && !$hn) {
                $pos{$n} = [($pos{$a}[0]+$pos{$b}[0])/2, ($pos{$a}[1]+$pos{$b}[1])/2]; $changed = 1;
            } elsif ($hn && $ha && !$hb) {
                $pos{$b} = [2*$pos{$n}[0]-$pos{$a}[0], 2*$pos{$n}[1]-$pos{$a}[1]]; $changed = 1;
            } elsif ($hn && $hb && !$ha) {
                $pos{$a} = [2*$pos{$n}[0]-$pos{$b}[0], 2*$pos{$n}[1]-$pos{$b}[1]]; $changed = 1;
            }
        }
    }
}

# Build linear equations over remaining unknowns
my @eqs;
for my $r (@rules) {
    my (%c, @rhs);
    if ($r->[0] eq 'o') {
        my (undef, $n, $dx, $dy, $f) = @$r;
        $c{$n} += 1; $c{$f} -= 1; @rhs = ($dx, $dy);
    } else {
        my (undef, $n, $a, $b) = @$r;
        $c{$n} += 2; $c{$a} -= 1; $c{$b} -= 1; @rhs = (0, 0);
    }
    my %u;
    for my $v (keys %c) {
        if (exists $pos{$v}) {
            $rhs[0] -= $c{$v} * $pos{$v}[0];
            $rhs[1] -= $c{$v} * $pos{$v}[1];
        } elsif ($c{$v} != 0) {
            $u{$v} = $c{$v};
        }
    }
    push @eqs, [\%u, \@rhs] if %u;
}
my %adj;
for my $i (0..$#eqs) { push @{$adj{$_}}, $i for keys %{$eqs[$i][0]}; }

sub solve {
    my ($t) = @_;
    return unless $adj{$t};
    my (%seenv, %seene, @vars, @es);
    my @q = ($t); $seenv{$t} = 1;
    while (@q) {
        my $v = shift @q; push @vars, $v;
        for my $e (@{$adj{$v}}) {
            next if $seene{$e}++;
            push @es, $e;
            for my $w (keys %{$eqs[$e][0]}) {
                next if $seenv{$w}++;
                push @q, $w;
            }
        }
    }
    my $n = @vars;
    my %idx; @idx{@vars} = (0..$n-1);
    my @M;
    for my $e (@es) {
        my @row = (0) x ($n+2);
        $row[$idx{$_}] = $eqs[$e][0]{$_} for keys %{$eqs[$e][0]};
        $row[$n] = $eqs[$e][1][0]; $row[$n+1] = $eqs[$e][1][1];
        push @M, \@row;
    }
    my $m = @M; my $pr = 0; my @pivrow;
    for my $col (0..$n-1) {
        last if $pr >= $m;
        my $best = $pr;
        for my $i ($pr+1..$m-1) { $best = $i if abs($M[$i][$col]) > abs($M[$best][$col]); }
        next if abs($M[$best][$col]) < 1e-9;
        @M[$pr,$best] = @M[$best,$pr];
        my $p = $M[$pr][$col];
        $_ /= $p for @{$M[$pr]};
        for my $i (0..$m-1) {
            next if $i == $pr;
            my $f = $M[$i][$col];
            next if $f == 0;
            $M[$i][$_] -= $f * $M[$pr][$_] for $col..$n+1;
        }
        $pivrow[$col] = $pr;
        $pr++;
    }
    my $tc = $idx{$t};
    return unless defined $pivrow[$tc];
    my $row = $M[$pivrow[$tc]];
    for my $c (0..$n-1) { return if $c != $tc && abs($row->[$c]) > 1e-9; }
    $pos{$t} = [$row->[$n], $row->[$n+1]];
}

sub fmt { my $v = sprintf("%.0f", $_[0]); $v = 0 if $v eq '-0'; $v }
for my $k ('SHOVEL', 'X') {
    solve($k) unless exists $pos{$k};
    print exists $pos{$k} ? fmt($pos{$k}[0]).",".fmt($pos{$k}[1])."\n" : "-\n";
}
