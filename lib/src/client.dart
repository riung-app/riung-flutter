import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import 'models.dart';

/// Base of every error [RiungClient] throws for an answer of your backend.
sealed class RiungException implements Exception {
  const RiungException(this.message);

  /// Message of your backend, for logs. The widgets do not show it.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// 404: no such item in the space.
class RiungNotFoundException extends RiungException {
  const RiungNotFoundException(super.message);
}

/// 401: the session of your own app is missing or no longer valid.
class RiungSignInRequiredException extends RiungException {
  const RiungSignInRequiredException(super.message);
}

/// 503: try again later, after [retryAfter] when your backend sent one.
class RiungUnavailableException extends RiungException {
  const RiungUnavailableException(super.message, {this.retryAfter});

  final Duration? retryAfter;
}

/// Why Riung refused an action of the user.
enum RiungRefusal {
  /// The user is not a member of the space.
  notMember,

  /// The space does not let this member do it.
  notAllowed,

  /// Joining: no Riung account uses the email of the user.
  noAccount,

  /// Joining: the space takes members by application or invitation, or is
  /// full.
  joinNotOpen,

  /// The text was refused by content screening.
  contentRejected,
}

/// An action of the user that Riung refused, for a reason to tell the user.
class RiungRefusedException extends RiungException {
  const RiungRefusedException(super.message, this.reason);

  final RiungRefusal reason;
}

/// Any other failure: another status, or a body that is not what was expected.
class RiungRequestException extends RiungException {
  const RiungRequestException(
    super.message, {
    required this.statusCode,
    this.code,
  });

  final int statusCode;

  /// `error.code` of the body, when there is one.
  final String? code;
}

/// Reads a Riung space, and acts in it as the user, through YOUR backend.
///
/// [baseUrl] is where your backend mounts the Riung routes, for example
/// `https://api.partner.example/riung`. There is no Riung address and no API
/// key here on purpose: the key stays on your server.
class RiungClient {
  RiungClient({
    required String baseUrl,
    required this.tokenProvider,
    http.Client? httpClient,
  }) : _baseUrl = baseUrl.endsWith('/')
           ? baseUrl.substring(0, baseUrl.length - 1)
           : baseUrl,
       _http = httpClient ?? http.Client();

  /// Returns the session token of your own app, sent to your backend as
  /// `Authorization: Bearer`. Return null to send no Authorization header.
  final Future<String?> Function() tokenProvider;

  final String _baseUrl;
  final http.Client _http;

  Future<RiungSpace> getSpace() => _get('/space', RiungSpace.fromJson);

  /// Whether the user of your app is a member of the space. Your backend
  /// knows who the user is from the session token; nothing else is sent.
  ///
  /// Throws [RiungNotFoundException] when your backend does not serve this
  /// route. Ask at most once per screen: your backend caches the answer for a
  /// short time and Riung limits these checks.
  Future<RiungMembership> getMembership() =>
      _get('/membership', RiungMembership.fromJson);

  /// With [query], only members whose name contains that text, case ignored.
  /// At most 100 characters.
  Future<RiungPage<RiungMember>> listMembers({
    int limit = 20,
    int offset = 0,
    String query = '',
  }) => _list(
    '/members',
    limit,
    offset,
    RiungMember.fromJson,
    query: query.trim(),
  );

  /// One item per scheduled occurrence, newest first.
  Future<RiungPage<RiungEvent>> listEvents({int limit = 20, int offset = 0}) =>
      _list('/events', limit, offset, RiungEvent.fromJson);

  Future<RiungEvent> getEvent(String eventId) =>
      _get('/events/${Uri.encodeComponent(eventId)}', RiungEvent.fromJson);

  /// Pinned first, then newest.
  Future<RiungPage<RiungAnnouncement>> listAnnouncements({
    int limit = 20,
    int offset = 0,
  }) => _list('/announcements', limit, offset, RiungAnnouncement.fromJson);

  Future<RiungAnnouncement> getAnnouncement(String announcementId) => _get(
    '/announcements/${Uri.encodeComponent(announcementId)}',
    RiungAnnouncement.fromJson,
  );

  /// Public posts of the feed, pinned first, then newest. Empty when
  /// [RiungSpace.feedOpen] is false.
  Future<RiungPage<RiungPost>> listPosts({int limit = 20, int offset = 0}) =>
      _list('/posts', limit, offset, RiungPost.fromJson);

  Future<RiungPost> getPost(String postId) =>
      _get('/posts/${Uri.encodeComponent(postId)}', RiungPost.fromJson);

  /// Published replies of a post, oldest first.
  Future<RiungPage<RiungReply>> listReplies(
    String postId, {
    int limit = 20,
    int offset = 0,
  }) => _list(
    '/posts/${Uri.encodeComponent(postId)}/replies',
    limit,
    offset,
    RiungReply.fromJson,
  );

  // The methods below act as the user of your app. They need a backend that
  // serves the member actions (riung.WithMemberActions in riung-go). Your
  // backend knows who the user is from the session token; no email and no
  // name is sent from here. They throw [RiungRefusedException] when Riung
  // says no for a reason the user can act on.

  /// Publishes a post in the feed of the space. [requestId] makes a retry
  /// safe: the same id never publishes twice. See [newRequestId].
  Future<RiungReceipt> createPost(String body, {String? requestId}) => _send(
    'POST',
    '/posts',
    RiungReceipt.fromJson,
    payload: {'body': body, 'request_id': ?requestId},
  );

  /// Replies to a post.
  Future<RiungReceipt> createReply(
    String postId,
    String body, {
    String? requestId,
  }) => _send(
    'POST',
    '/posts/${Uri.encodeComponent(postId)}/replies',
    RiungReceipt.fromJson,
    payload: {'body': body, 'request_id': ?requestId},
  );

  /// Reacts to a post, or takes the reaction back.
  Future<RiungReaction> setReaction(String postId, {required bool reacted}) =>
      _send(
        'PUT',
        '/posts/${Uri.encodeComponent(postId)}/reaction',
        RiungReaction.fromJson,
        payload: {'reacted': reacted},
      );

  /// Joins the space with the Riung account of the user. Never creates an
  /// account.
  Future<RiungMembership> join() =>
      _send('POST', '/join', RiungMembership.fromJson, payload: const {});

  /// A random UUID for `requestId`.
  static String newRequestId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = [
      for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0'),
    ].join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  /// Closes the HTTP client. Call it when the client is no longer needed.
  void close() => _http.close();

  Future<RiungPage<T>> _list<T>(
    String path,
    int limit,
    int offset,
    T Function(Map<String, dynamic> json) itemFromJson, {
    String query = '',
  }) => _get(
    '$path?limit=$limit&offset=$offset'
    '${query.isEmpty ? '' : '&q=${Uri.encodeQueryComponent(query)}'}',
    (json) => RiungPage.fromJson(json, itemFromJson),
  );

  Future<T> _get<T>(
    String path,
    T Function(Map<String, dynamic> json) fromJson,
  ) => _send('GET', path, fromJson);

  Future<T> _send<T>(
    String method,
    String path,
    T Function(Map<String, dynamic> json) fromJson, {
    Map<String, Object?>? payload,
  }) async {
    final token = await tokenProvider();
    final uri = Uri.parse('$_baseUrl$path');
    final headers = {
      'Accept': 'application/json',
      if (payload != null) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final response = await switch (method) {
      'POST' => _http.post(uri, headers: headers, body: jsonEncode(payload)),
      'PUT' => _http.put(uri, headers: headers, body: jsonEncode(payload)),
      _ => _http.get(uri, headers: headers),
    }.timeout(const Duration(seconds: 30));

    Object? body;
    try {
      body = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      body = null;
    }

    final status = response.statusCode;
    if (status != 200) {
      final error = body is Map && body['error'] is Map
          ? body['error'] as Map
          : null;
      final code = error?['code'] is String ? error!['code'] as String : null;
      final message = error?['message'] is String
          ? error!['message'] as String
          : 'HTTP $status';
      final refusal = switch (code) {
        'NOT_A_MEMBER' => RiungRefusal.notMember,
        'FORBIDDEN' => RiungRefusal.notAllowed,
        'ACCOUNT_NOT_FOUND' => RiungRefusal.noAccount,
        'JOIN_NOT_OPEN' => RiungRefusal.joinNotOpen,
        'CONTENT_REJECTED' => RiungRefusal.contentRejected,
        _ => null,
      };
      if (refusal != null) throw RiungRefusedException(message, refusal);
      throw switch (status) {
        401 => RiungSignInRequiredException(message),
        404 => RiungNotFoundException(message),
        503 => RiungUnavailableException(
          message,
          retryAfter: _retryAfter(response.headers['retry-after']),
        ),
        _ => RiungRequestException(message, statusCode: status, code: code),
      };
    }

    try {
      return fromJson(body as Map<String, dynamic>);
    } on TypeError {
      // The body is not the shape of the contract.
      throw RiungRequestException(
        'unexpected response body',
        statusCode: status,
      );
    } on FormatException {
      throw RiungRequestException(
        'unexpected response body',
        statusCode: status,
      );
    }
  }

  // ponytail: reads the seconds form only; the HTTP-date form gives null.
  static Duration? _retryAfter(String? header) {
    final seconds = int.tryParse(header?.trim() ?? '');
    return seconds == null || seconds < 0 ? null : Duration(seconds: seconds);
  }
}
