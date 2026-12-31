import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:riung_flutter/riung_flutter.dart';

/// The example of `GET /open/v1/space` in open.yaml.
const spaceJson = <String, Object?>{
  'id': '0b9f6a4e-3c1d-4b7a-9a52-6d0c2f1e8a11',
  'slug': 'alumni-durisawo',
  'name': 'Alumni Durisawo',
  'summary': 'Ikatan alumni.',
  'description': null,
  'logo_url': null,
  'cover_image_url': null,
  'type': 'community',
  'verification_status': 'verified',
  'city': 'Ponorogo',
  'region': 'Jawa Timur',
  'country_code': 'ID',
  'timezone': 'Asia/Jakarta',
};

Map<String, Object?> eventJson(
  String id, {
  required DateTime startsAt,
  String? title,
  bool canceled = false,
}) => {
  'id': id,
  'series_id': 'series-$id',
  'title': title ?? 'Event $id',
  'summary': null,
  'description': null,
  'type': 'gathering',
  'visibility': 'members',
  'timezone': 'Asia/Jakarta',
  'location_type': 'offline',
  'cover_image_url': null,
  'starts_at': startsAt.toUtc().toIso8601String(),
  'ends_at': startsAt.toUtc().add(const Duration(hours: 2)).toIso8601String(),
  'canceled': canceled,
};

Map<String, Object?> announcementJson(String id, {bool pinned = false}) => {
  'id': id,
  'title': 'Announcement $id',
  'body': 'Body $id',
  'pinned': pinned,
  'published_at': '2026-12-01T03:00:00Z',
  'updated_at': '2026-12-02T03:00:00Z',
};

Map<String, Object?> postJson(
  String id, {
  bool pinned = false,
  List<String> images = const [],
}) => {
  'id': id,
  'body': 'Post $id',
  'author_name': 'Author $id',
  'category': null,
  'pinned': pinned,
  'published_at': '2026-12-03T03:00:00Z',
  'images': [
    for (final url in images) {'url': url},
  ],
  'reaction_count': 4,
  'reply_count': 2,
};

Map<String, Object?> replyJson(String id, {String? parentId}) => {
  'id': id,
  'parent_id': parentId,
  'body': 'Reply $id',
  'author_name': 'Replier $id',
  'created_at': '2026-12-03T04:00:00Z',
};

Map<String, Object?> memberJson(int i) => {
  'id': 'member-$i',
  'name': 'Member $i',
  'roles': <String>[],
  'joined_at': null,
};

http.Response json(int status, Object? body, {Map<String, String>? headers}) =>
    http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json', ...?headers},
    );

http.Response errorJson(
  int status,
  String code, {
  Map<String, String>? headers,
}) => json(status, {
  'error': {'code': code, 'message': 'message of $code'},
}, headers: headers);

/// An in-memory partner backend. Change the lists to change its answers.
class FakeBackend {
  Map<String, Object?> space = spaceJson;
  List<Map<String, Object?>> members = [];
  List<Map<String, Object?>> events = [];
  List<Map<String, Object?>> announcements = [];
  List<Map<String, Object?>> posts = [];

  /// Replies of every post. Null: a backend from before the route.
  List<Map<String, Object?>>? replies = [];

  /// Whether the backend serves the member actions.
  bool actions = true;

  /// Refuse every member action with this status and code while set.
  (int, String)? refuseWith;

  /// Answer a new post or reply as waiting for review.
  bool reviewFirst = false;

  /// The posts the user reacted to.
  final reacted = <String>{};

  /// Answer `/posts` alone with this status while set. 404 is a backend from
  /// before the route.
  int? postsFailWith;

  /// Whether the user is a member. Null: the backend has no `/membership`
  /// route, as a backend built before it.
  bool? member;

  /// Answer `/membership` alone with this status while set.
  int? membershipFailWith;

  /// Answer every request with this status while set.
  int? failWith;

  /// Sent as `Retry-After` with [failWith].
  String? retryAfter;

  final requests = <http.Request>[];

  late final client = RiungClient(
    baseUrl: 'https://api.partner.example/riung/',
    tokenProvider: () async => 'app-token',
    httpClient: MockClient(_handle),
  );

  Future<http.Response> _handle(http.Request request) async {
    requests.add(request);
    if (failWith case final status?) {
      return errorJson(status, 'FAILED', headers: {'retry-after': ?retryAfter});
    }
    final segments = request.url.pathSegments.skip(1).toList();
    if (request.method != 'GET') return _act(request, segments);
    if (segments.length == 1 && segments[0] == 'membership') {
      if (membershipFailWith case final status?) {
        return errorJson(status, 'FAILED');
      }
      return switch (member) {
        null => errorJson(404, 'NOT_FOUND'),
        true => json(200, {'member': true, 'membership': memberJson(7)}),
        false => json(200, {'member': false, 'membership': null}),
      };
    }
    if (segments.length == 1 && segments[0] == 'space') {
      return json(200, space);
    }
    if (segments[0] == 'posts') {
      if (postsFailWith case final status?) {
        return errorJson(status, 'FAILED', headers: {'retry-after': '5'});
      }
      if (segments.length == 3) {
        final rows = replies;
        if (rows == null) return errorJson(404, 'NOT_FOUND');
        return json(200, {
          'items': rows,
          'total': rows.length,
          'limit': 100,
          'offset': 0,
        });
      }
    }
    final q = (request.url.queryParameters['q'] ?? '').toLowerCase();
    final rows = {
      'members': [
        for (final member in members)
          if ('${member['name']}'.toLowerCase().contains(q)) member,
      ],
      'events': events,
      'announcements': announcements,
      'posts': posts,
    }[segments[0]]!;
    if (segments.length == 2) {
      final row = rows.where((row) => row['id'] == segments[1]).firstOrNull;
      return row == null ? errorJson(404, 'NOT_FOUND') : json(200, row);
    }
    final limit = int.parse(request.url.queryParameters['limit']!);
    final offset = int.parse(request.url.queryParameters['offset']!);
    return json(200, {
      'items': rows.skip(offset).take(limit).toList(),
      'total': rows.length,
      'limit': limit,
      'offset': offset,
    });
  }

  http.Response _act(http.Request request, List<String> segments) {
    if (!actions) return errorJson(405, 'METHOD_NOT_ALLOWED');
    if (refuseWith case (final status, final code)?) {
      return errorJson(status, code);
    }
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    final receipt = {
      'id': 'new-${requests.length}',
      'status': reviewFirst ? 'pending_review' : 'published',
    };
    switch (segments) {
      case ['join']:
        member = true;
        return json(200, {'member': true, 'membership': memberJson(7)});
      case ['posts']:
        if (!reviewFirst) {
          posts = [
            {...postJson('mine'), 'body': body['body'], 'reaction_count': 0},
            ...posts,
          ];
        }
        return json(200, receipt);
      case ['posts', _, 'replies']:
        if (!reviewFirst) {
          replies = [
            ...?replies,
            {...replyJson('mine'), 'body': body['body']},
          ];
        }
        return json(200, receipt);
      case ['posts', final id, 'reaction']:
        body['reacted'] == true ? reacted.add(id) : reacted.remove(id);
        return json(200, {
          'reacted': reacted.contains(id),
          'reaction_count': 4 + (reacted.contains(id) ? 1 : 0),
        });
    }
    return errorJson(404, 'NOT_FOUND');
  }
}
