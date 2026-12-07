#!C:/perl/bin/perl -w

use strict;
use Mojo::UserAgent;
use DBIx::Custom;

my %config;
my @chsvs = ('None', 'None'); #Checked services [0] - SMS, [1] - Email

open (my $log, "> log.txt") || die "Can't open logfile.";
$log->autoflush(1);
print $log 'Starting logging at: '.localtime."\n";

print $log "Reading app.conf...";
open(CONFIG, "<  app.conf") || die "Can't open configuration file.";
	while (<CONFIG>){
		chop $_;
		(my $key, my $value) = split('#', $_);
		$config{$key} = $value;
	};
	print $log "ok\n";
close CONFIG;

my $ua = Mojo::UserAgent->new;
my $tx;

print $log "Send query to SMS service: $config{'sms_url'}...";

$tx = $ua->get("$config{'sms_url'}?user=$config{'sms_login'}&pass=$config{'sms_pass'}&smsid=$config{'sms_id'}")->result;
$chsvs[0] = $tx->message;

print $log "Result is: $chsvs[0]\n";

print $log "Send query to Email service $config{'email_url'}...";

$tx = $ua->get($config{'email_url'},{
			'Authorization' => "Bearer $config{'email_api_key'}",
			'Accept' => '*/*',
		})->result;
$chsvs[1] = $tx->message;

print $log "Result is: $chsvs[0]\n";

my $result = "SMS: $chsvs[0]\tEmail: $chsvs[1]";

print $log "Insert result to database...";

my $dbi = DBIx::Custom->connect(
		dsn => $config{'dsn'},
		#user => $config{'db_user'}, #Uncomment for MySQL db
		#password => $config{'db_passwd'}, #Uncomment for MySQL db
	);
my $insert = $dbi->insert(
	{
		cdate => \'datetime()', #Change for SQLite: 'NOW()',
		result => $result,
	},
	table => 'services',
);

print $log "Added $insert row(s)\n";

close $log;
