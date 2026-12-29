import 'dart:io';

/// An HttpClient of which every request fails with [error], as dart:io reports
/// it.
class FailingHttpClient implements HttpClient {
  FailingHttpClient(this.error);

  final Exception error;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      throw error;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// What a certificate that the phone doesn't trust comes to.
const untrustedCertificate = HandshakeException(
  'Handshake error in client (OS Error: CERTIFICATE_VERIFY_FAILED: '
  'self signed certificate(handshake.cc:393))',
);
