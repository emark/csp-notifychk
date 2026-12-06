#!/usr/bin/perl -w
use strict;
use Mojo::UserAgent;
use DBIx::Custom;

my %config;
my @chsvs = ('None', 'None'); #Checked services [0] - SMS, [1] - Email

open(CONFIG, "<  app.conf") || die "Can't open configuration file.";
	while (<CONFIG>){
		chop $_;
		(my $key, my $value) = split('#', $_);
		$config{$key} = $value;
	};
close CONFIG;

my $ua = Mojo::UserAgent->new;
my $tx; 
#$tx = $ua->get("$config{'sms_url'}?user=$config{'sms_login'}&pass=$config{'sms_pass'}&smsid=$config{'sms_id'}")->result;
#$chsvs[0] = $tx->message;

#$tx = $ua->get($config{'email_url'},
#			{
#				'Authorization' => "Bearer $config{'email_api_key'}",
#				'Accept' => '*/*',
#			}
#		)->result;

#$chsvs[1] = $tx->message;

my $res = "SMS: $chsvs[0]\tEmail: $chsvs[1]";

#print $config{dsn};
my $dbi = DBIx::Custom->connect($config{'dsn'});

$dbi->insert(
	{
		cdate => \'datetime()',
		result => $res,
	},
	table => 'services',
);

