#!/usr/bin/perl

use strict;
use warnings;

use Test::More tests => 5;
use blib;
use jsFind;
use Data::Dumper;

BEGIN { use_ok('jsFind'); }

my $t = new jsFind B => 10;

ok(-e "t/homer.txt", "Homer: The Odyssey preface");

my $line = 0;
my $text = '';
my %words;
my $word_count = 0;
my $max_words = 10;

my $res;

my $full_text;

ok(open(U, "t/homer.txt"), "open homer.txt");
while(<U>) {
	chomp;
	$line++;
	next if (/^\s*$/);

	$full_text = "$line: ";

	my %usage;

	my @words = split(/\s+/,lc($_));

	foreach (@words) {
		$usage{$_}++;
	}

	foreach my $word (@words) {

		next if ($word eq '');

		$words{$word} += $usage{$word};

		$res->{$word}->{$line} = $usage{$word};

		$t->B_search(
			Key => $word,
			Data => { "$line" => {
				t => "Odyssey line $line",
				f => $usage{$word},
				},
			},
			Insert => 1,
			Append => 1,
		);

		$word_count++;

		$full_text .= "$word ";

	}

	$full_text = "\n";

	last if ($max_words && $word_count >= $max_words);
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

print Dumper($t);
