use strict; use warnings;
local $/;
my $in = <STDIN>;
my %adj;
for my $line (split /\n/, $in) {
    next unless $line =~ /^\s*(\d+)-(.*)$/;
    my ($a, $r) = ($1, $2);
    for my $b (split /,/, $r) {
        $b =~ s/\s//g;
        next if $b eq '';
        $adj{$a}{$b} = 1;
        $adj{$b}{$a} = 1;
    }
}
my @nodes = keys %adj;
my $n = int(sqrt(scalar @nodes) + 0.5);

sub bfs {
    my ($s) = @_;
    my %d = ($s => 0);
    my @q = ($s);
    for (my $i = 0; $i < @q; $i++) {
        my $u = $q[$i];
        for my $v (keys %{$adj{$u}}) {
            next if exists $d{$v};
            $d{$v} = $d{$u} + 1;
            push @q, $v;
        }
    }
    return \%d;
}

my @corners = sort { $a <=> $b } grep { keys(%{$adj{$_}}) == 2 } @nodes;
my $A = $corners[0];
my $dA = bfs($A);
my $B;
for my $c (@corners) {
    next if $c == $A;
    if ($dA->{$c} == $n - 1) { $B = $c; last; }
}
my $dB = bfs($B);
my %pos;
my ($mid);
for my $v (@nodes) {
    my $y = ($dA->{$v} + $dB->{$v} - ($n - 1)) / 2;
    my $x = $dA->{$v} - $y;
    $pos{$v} = [$x, $y];
    $mid = $v if 2 * $x == $n - 1 && 2 * $y == $n - 1;
}
print "$mid\n";

my %tg = (1 => [47, 30], 2 => [29, 59], 3 => [56, 35]);
my $ans = '-';
OUTER:
for my $sw (0, 1) {
    for my $sx (1, -1) {
        for my $sy (1, -1) {
            my $f = sub {
                my ($x, $y) = @{$pos{$_[0]}};
                ($x, $y) = ($y, $x) if $sw;
                return ($sx * $x, $sy * $y);
            };
            my ($u, $v) = $f->(1);
            my $tx = $tg{1}[0] - $u;
            my $ty = $tg{1}[1] - $v;
            my $ok = 1;
            for my $k (2, 3) {
                my ($p, $q) = $f->($k);
                if ($p + $tx != $tg{$k}[0] || $q + $ty != $tg{$k}[1]) { $ok = 0; last; }
            }
            if ($ok) {
                my ($p, $q) = $f->(2026);
                $ans = ($p + $tx) . "," . ($q + $ty);
                last OUTER;
            }
        }
    }
}
print "$ans\n";
