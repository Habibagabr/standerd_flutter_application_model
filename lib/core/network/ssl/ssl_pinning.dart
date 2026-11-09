import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

/// The API's certificate did not carry a pinned key: someone may be
/// between the app and the server. The connection is closed before the
/// request is sent.
class SslPinningException extends TlsException {
  const SslPinningException(this.host)
    : super('Certificate of $host does not match the pinned keys');

  final String host;
}

/// Checks certificates against public-key pins: the base64 SHA-256 of a
/// certificate's SubjectPublicKeyInfo (the same as OkHttp, Android's
/// network security config and `openssl ... | openssl dgst -sha256`).
///
/// Pinning the key, not the whole certificate, keeps working when the
/// certificate is renewed with the same key.
class SslPinning {
  SslPinning(Iterable<String> pins) : _pins = Set.of(pins);

  final Set<String> _pins;

  bool matches(X509Certificate? certificate) =>
      certificate != null && matchesDer(certificate.der);

  bool matchesDer(Uint8List der) {
    final Uint8List? key = subjectPublicKeyInfo(der);
    return key != null && _pins.contains(pinOf(key));
  }

  /// The pin of a SubjectPublicKeyInfo.
  static String pinOf(Uint8List subjectPublicKeyInfo) =>
      base64.encode(sha256.convert(subjectPublicKeyInfo).bytes);

  /// The SubjectPublicKeyInfo of a DER certificate, or null if it is not
  /// one. Certificate → tbsCertificate → its 7th field ([0] version is
  /// optional).
  static Uint8List? subjectPublicKeyInfo(Uint8List der) {
    try {
      final _Tlv certificate = _Tlv.read(der, 0);
      final _Tlv tbs = _Tlv.read(der, certificate.contentStart);
      int offset = tbs.contentStart;
      _Tlv field = _Tlv.read(der, offset);
      if (field.tag == 0xA0) {
        offset = field.end;
        field = _Tlv.read(der, offset);
      }
      // serial, signature, issuer, validity, subject, then the key.
      for (int i = 0; i < 5; i++) {
        offset = field.end;
        field = _Tlv.read(der, offset);
      }
      if (field.tag != 0x30) return null;
      return Uint8List.sublistView(der, field.start, field.end);
    } on RangeError {
      return null;
    }
  }

  /// A Dio adapter for [host] with pinning:
  ///
  /// - The TLS connection to [host] is checked right after the handshake,
  ///   before any byte of the request (token, password) goes out.
  /// - No proxies: a proxy in between could not be pinned.
  /// - Other hosts (and http) connect normally.
  ///
  /// [context] is for tests (a self-signed test certificate).
  HttpClientAdapter adapterFor(String host, {SecurityContext? context}) =>
      IOHttpClientAdapter(
        createHttpClient: () => HttpClient(context: context)
          ..findProxy = ((_) => 'DIRECT')
          ..connectionFactory = (uri, _, _) => _connect(uri, host, context),
        // A second check on every response, should a connection ever come
        // another way.
        validateCertificate: (certificate, requestHost, _) =>
            requestHost != host || matches(certificate),
      );

  Future<ConnectionTask<Socket>> _connect(
    Uri uri,
    String host,
    SecurityContext? context,
  ) async {
    if (!uri.isScheme('https')) {
      return Socket.startConnect(uri.host, uri.port);
    }
    final ConnectionTask<SecureSocket> task = await SecureSocket.startConnect(
      uri.host,
      uri.port,
      context: context,
    );
    final Future<Socket> checked = task.socket.then((socket) {
      if (uri.host == host && !matches(socket.peerCertificate)) {
        socket.destroy();
        throw SslPinningException(uri.host);
      }
      return socket;
    });
    return ConnectionTask.fromSocket(checked, task.cancel);
  }
}

/// One DER element: tag, where it starts, where its content starts and
/// ends.
class _Tlv {
  const _Tlv(this.tag, this.start, this.contentStart, this.end);

  factory _Tlv.read(Uint8List bytes, int offset) {
    final int tag = bytes[offset];
    int length = bytes[offset + 1];
    int position = offset + 2;
    if (length & 0x80 != 0) {
      final int count = length & 0x7F;
      length = 0;
      for (int i = 0; i < count; i++) {
        length = (length << 8) | bytes[position++];
      }
    }
    final int end = position + length;
    if (end > bytes.length) throw RangeError.range(end, 0, bytes.length);
    return _Tlv(tag, offset, position, end);
  }

  final int tag;
  final int start;
  final int contentStart;
  final int end;
}
