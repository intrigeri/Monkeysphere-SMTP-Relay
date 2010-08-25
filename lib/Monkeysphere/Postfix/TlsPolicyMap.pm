package Monkeysphere::Postfix::TlsPolicyMap;

use warnings;
use strict;

use version; our $VERSION = qv('0.01');

use 5.10.0;

use base qw(Net::Server::Fork);

use Carp;
use Crypt::OpenSSL::X509;
use English;
use File::Slurp qw/slurp/;
use IPC::Open2;
use JSON::XS;
use LWP::UserAgent;
use Net::DNS::Resolver;
use Net::SSLGlue::SMTP;
use Net::SSLeay;
use signatures;


=head1 NAME

Monkeysphere::Postfix::TlsPolicyMap - tcp_tables daemon that adds Monkeysphere support to Postfix

=cut



=head1 SYNOPSIS

    use Monkeysphere::Postfix::TlsPolicyMap;

    my $server = Monkeysphere::Postfix::TlsPolicyMap->new();
    $server->run();

=head1 CLASS DATA

=cut
my $ua = LWP::UserAgent->new;
my $resolver = Net::DNS::Resolver->new;

=head1 SUBROUTINES

=head2 mx

=cut
sub mx ($host) {
    my $server;
    my $pref = -1;

    # return $host; # FIXME
    foreach my $rr ($resolver->mx($host)) {
        if ($rr->preference < $pref || $pref == -1) {
            $pref   = $rr->preference;
            $server = $rr->exchange;
        }
    }

    return $server;
}

=head2 pem_to_der

=cut
sub pem_to_der ($pem) {
    my @cmd = qw{openssl x509 -inform PEM -outform DER};
    my $pid = open2(my $out, my $in, @cmd);
    print {$in} $pem;
    close $in;
    my $der = slurp($out);
    close $out;
    waitpid($pid, 0);
    my $openssl_exit_status = $? >> 8;
    $openssl_exit_status == 0
        or croak "openssl exit status: $openssl_exit_status";

    return $der;
}

=head2 get_ssl_cert

=cut
sub get_ssl_cert ($fqdn) {
    my $smtp = Net::SMTP->new($fqdn) or return;
    $smtp->starttls(SSL_verify_mode => 0);
    return $smtp->peer_certificate();
    # FIXME: is the SMTP connection closed at this point?
}

=head2 to_nums

=cut
sub to_nums ($str) {
    defined $str or return '';
    my @nums = map { ord($_) } split(//, $str);
    return \@nums;
}

=head2 monkeysphere_validate

=cut
sub monkeysphere_validate ($fqdn, $ssl_cert) {
    defined $fqdn     or return;
    defined $ssl_cert or return;

    my $pem = Net::SSLeay::PEM_get_string_X509($ssl_cert);
    my $der = pem_to_der($pem);

    my $postdata = encode_json {
        context => 'smtp',
        peer    => $fqdn,
        pkc     => { data => to_nums $der },
    };

    # FIXME: make the msva port configurable
    my $response = $ua->post(
        'http://localhost:45678/reviewcert',
        Content_Type => 'application/json',
        Content      => $postdata,
    );

    unless ($response->is_success) {
        warn "msva error";
        return;
    }

    my %result = %{decode_json($response->decoded_content)};

    unless ($result{valid}) {
        warn "msva replied: ", $result{message};
        return;
    }

    return 1;
}

=head2 cert_fingerprint

FIXME: use postconf to get the hash algo and use $x509->fingerprint_md5() if needed.

=cut
sub cert_fingerprint ($ssl_cert) {
    my $x509 = Crypt::OpenSSL::X509->new_from_string(
        Net::SSLeay::PEM_get_string_X509($ssl_cert),
        Crypt::OpenSSL::X509::FORMAT_PEM
    );
    $x509->fingerprint_sha1();
}

=head2 lookup

=cut
sub lookup ($host) {
    my $fqdn = mx $host;
    $fqdn ||= $host;

    my $ssl_cert = get_ssl_cert $fqdn;
    my $valid = monkeysphere_validate($fqdn, $ssl_cert);

    if ($valid) {
        return cert_fingerprint($ssl_cert);
    }
    else {
        return undef; # FIXME: error class
    }
}

=head2 reply_found

=cut
sub reply_found ($msg) {
    say "200 $msg";
}

=head2 reply_not_found

=cut
sub reply_not_found ($msg) {
    say "500 $msg";
}

=head2 reply_error

=cut
sub reply_error ($msg) {
    say "400 $msg";
}

=head1 METHODS

=head2 process_request

=cut
sub process_request {
    my $self = shift;
    while (<STDIN>) {
        chomp;
        if (my ($host) = ($_ =~ /\A get \s ([^\n]+) \b/xms)) {
            if (my $fingerprint = lookup $host) {
                reply_found "fingerprint match=$fingerprint";
            }
            else {
                reply_not_found $host;
            }
        }
        else {
            reply_error($_);
        }
        last if /\A quit \b/xmsi;
    }
}


=head1 AUTHOR

intrigeri, C<< <intrigeri at boum.org> >>

=head1 BUGS

Please report any bugs or feature requests to C<bug-monkeysphere-postfix-tlspolicymap at rt.cpan.org>, or through
the web interface at L<http://rt.cpan.org/NoAuth/ReportBug.html?Queue=Monkeysphere-Postfix-TlsPolicyMap>.  I will be notified, and then you'll
automatically be notified of progress on your bug as I make changes.




=head1 SUPPORT

You can find documentation for this module with the perldoc command.

    perldoc Monkeysphere::Postfix::TlsPolicyMap


You can also look for information at:

=over 4

=item * RT: CPAN's request tracker

L<http://rt.cpan.org/NoAuth/Bugs.html?Dist=Monkeysphere-Postfix-TlsPolicyMap>

=item * AnnoCPAN: Annotated CPAN documentation

L<http://annocpan.org/dist/Monkeysphere-Postfix-TlsPolicyMap>

=item * CPAN Ratings

L<http://cpanratings.perl.org/d/Monkeysphere-Postfix-TlsPolicyMap>

=item * Search CPAN

L<http://search.cpan.org/dist/Monkeysphere-Postfix-TlsPolicyMap/>

=back


=head1 ACKNOWLEDGEMENTS


=head1 COPYRIGHT

Copyright 2010 intrigeri <intrigeri@boum.org>

Licensed under the GNU GPL version 3 or any later version.


=cut

1; # End of Monkeysphere::Postfix::TlsPolicyMap
