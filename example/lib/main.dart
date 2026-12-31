import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:riung_flutter/riung_flutter.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'riung_flutter example',
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    darkTheme: ThemeData(
      colorSchemeSeed: Colors.teal,
      brightness: Brightness.dark,
    ),
    home: RiungSpaceDetail(client: _client),
  );
}

/// A real [RiungClient] on top of a fake in-memory backend, so the example
/// needs no server. In your app, leave `httpClient` out.
final _client = RiungClient(
  baseUrl: 'https://api.partner.example/riung',
  tokenProvider: () async => 'session-token-of-your-own-app',
  httpClient: MockClient(_fakeBackend),
);

final _now = DateTime.now().toUtc();

Map<String, Object?> _event(int i, int daysFromNow, {bool canceled = false}) {
  final start = _now.add(Duration(days: daysFromNow));
  return {
    'id': 'event-$i',
    'series_id': 'series-$i',
    'title': const [
      'Reuni akbar',
      'Kajian bulanan',
      'Futsal alumni',
      'Bakti sosial',
      'Rapat pengurus',
    ][i % 5],
    'summary': 'Terbuka untuk semua anggota.',
    'description': 'Datang tepat waktu dan ajak teman seangkatan.',
    'type': 'gathering',
    'visibility': 'members',
    'timezone': 'Asia/Jakarta',
    'location_type': 'offline',
    'cover_image_url': null,
    'starts_at': start.toIso8601String(),
    'ends_at': start.add(const Duration(hours: 2)).toIso8601String(),
    'canceled': canceled,
  };
}

// Newest first, as the API answers.
final _events = [
  _event(0, 30),
  _event(1, 14, canceled: true),
  _event(2, 7),
  _event(3, 2),
  for (var i = 4; i < 30; i++) _event(i, -7 * (i - 3)),
];

final _announcements = [
  for (var i = 0; i < 6; i++)
    {
      'id': 'announcement-$i',
      'title': i == 0 ? 'Iuran tahun ini' : 'Pengumuman ke-$i',
      'body':
          'Assalamualaikum. Berikut informasi untuk seluruh anggota. '
          'Silakan hubungi pengurus bila ada pertanyaan.',
      'pinned': i == 0,
      'published_at': _now.subtract(Duration(days: i)).toIso8601String(),
      'updated_at': _now.subtract(Duration(days: i)).toIso8601String(),
    },
];

final _members = [
  for (var i = 0; i < 45; i++)
    {
      'id': 'member-$i',
      'name': 'Anggota ${i + 1}',
      'roles': i == 0 ? ['Ketua'] : <String>[],
      'joined_at': i.isEven
          ? _now.subtract(Duration(days: 400 - i)).toIso8601String()
          : null,
    },
];

const _space = {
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

Future<http.Response> _fakeBackend(http.Request request) async {
  await Future<void>.delayed(const Duration(milliseconds: 400));
  final segments = request.url.pathSegments.skip(1).toList(); // after /riung
  final lists = {
    'members': _members,
    'events': _events,
    'announcements': _announcements,
  };
  Object? body;
  if (segments.length == 1 && segments[0] == 'space') {
    body = _space;
  } else if (lists[segments[0]] case final rows?) {
    if (segments.length == 1) {
      final query = request.url.queryParameters;
      final limit = int.parse(query['limit'] ?? '20');
      final offset = int.parse(query['offset'] ?? '0');
      body = {
        'items': rows.skip(offset).take(limit).toList(),
        'total': rows.length,
        'limit': limit,
        'offset': offset,
      };
    } else {
      body = rows.where((row) => row['id'] == segments[1]).firstOrNull;
    }
  }
  return body == null
      ? _json(404, {
          'error': {'code': 'NOT_FOUND', 'message': 'not found'},
        })
      : _json(200, body);
}

http.Response _json(int status, Object body) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);
