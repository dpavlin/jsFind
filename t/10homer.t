#!/usr/bin/perl

use strict;
use warnings;

use Test::More tests => 5;
use blib;
use jsFind;
use Data::Dumper;

BEGIN { use_ok('jsFind'); }

my $t = new jsFind B => 100;

ok(-e "t/homer.txt", "Homer: The Odyssey preface");

my $p = 0;
my $text = '';
my %words;
my $word_count = 0;
my $max_words = 100;

my $res;

my $full_text;

ok(open(U, "t/homer.txt"), "open homer.txt");
while(<U>) {
	chomp;
	if (/^\s*$/) {
		$p++;

		$full_text .= "\n" if ($full_text);
		$full_text = "paragraph $p\n\n";

		diag "paragraph $p";

		my %usage;

		my @words = split(/\s+/,lc($text));

		foreach (@words) {
			$usage{$_}++;
		}

		foreach my $word (@words) {

			$words{$word} += $usage{$word};

			$res->{$word}->{$p} = $usage{$word};

			$t->B_search(
				Key => $word,
				Data => { "$p" => {
					t => "Ulyss paragraph $p",
					f => $usage{$word},
					},
				},
				Insert => 1,
				Append => 1,
			);

			$word_count++;

			$full_text .= "$word ";

			last if ($max_words && $word_count >= $max_words);
		}

		$text = '';

		last if ($max_words && $word_count >= $max_words);
	} else {
		$text .= $_;
	}

}

my $test_data = Dumper($res);
$test_data =~ s/=>/:/gs;
$test_data =~ s/\$VAR1/var test_data/;
open(JS, "> html/test_data.js") || die "can't open test_data.js: $!";
print JS $test_data;
close(JS);

ok($test_data, "test_data saved");

#my $sum = 0;
#foreach my $w (keys %words) {
#	print STDERR "$w: $words{$w}\n";
#	$sum += $words{$w};
#}

if (open(T,"> homer_text.txt")) {
	print T $full_text;
	close(T);
}
diag "homer_text.txt created";

if (open(T,"> homer_words.txt")) {
	print T $t->to_string;
	close(T);
}
diag "homer_words.txt created";

my $total_words = scalar keys %words;

cmp_ok($t->to_jsfind("./html/homer"), '==', $total_words, " jsfind index with $total_words words");
