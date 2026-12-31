import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:riung_flutter/riung_flutter.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  // The host app picks the language. Here a button switches it.
  var _strings = RiungStrings.en;
  var _dark = false;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'riung_flutter example',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorSchemeSeed: Colors.teal,
      brightness: _dark ? Brightness.dark : Brightness.light,
    ),
    home: Scaffold(
      appBar: AppBar(title: const Text('Your app')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Builder(
              builder: (context) => FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => RiungSpaceScreen(
                      client: _client,
                      strings: _strings,
                      // Join, post, react and reply without leaving the app.
                      memberActions: true,
                      // Open the address with your own tools, for example
                      // the url_launcher package.
                      onOpenLink: (uri) => debugPrint('open $uri'),
                    ),
                  ),
                ),
                child: const Text('Open the community'),
              ),
            ),
            OutlinedButton(
              onPressed: () => setState(() {
                _strings = identical(_strings, RiungStrings.en)
                    ? RiungStrings.id
                    : RiungStrings.en;
              }),
              child: Text(
                identical(_strings, RiungStrings.en)
                    ? 'Language: English'
                    : 'Language: Indonesian',
              ),
            ),
            OutlinedButton(
              onPressed: () => setState(() => _isMember = !_isMember),
              child: Text(_isMember ? 'User: a member' : 'User: not joined'),
            ),
            OutlinedButton(
              onPressed: () => setState(() => _feedOpen = !_feedOpen),
              child: Text(_feedOpen ? 'Feed: open' : 'Feed: closed'),
            ),
            OutlinedButton(
              onPressed: () => setState(() => _dark = !_dark),
              child: Text(_dark ? 'Theme: dark' : 'Theme: light'),
            ),
          ],
        ),
      ),
    ),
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

// What the fake backend answers on `/membership`.
var _isMember = true;

// What the fake backend answers as `feed_open` of the space.
var _feedOpen = true;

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
    'url': 'https://riung.app/s/alumni-durisawo/e/event-$i',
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

const _postBodies = [
  'Alhamdulillah, reuni akbar tahun ini dihadiri lebih dari 300 alumni. '
      'Terima kasih untuk semua panitia dan donatur.',
  'Ada yang punya info lowongan untuk lulusan baru di Surabaya? '
      'Adik kelas kita banyak yang sedang mencari.',
  'Dokumentasi bakti sosial pekan lalu sudah bisa dilihat. Semoga berkah.',
  'Pengingat: kajian bulanan besok malam selepas Isya di aula utama.',
];

var _posts = <Map<String, Object?>>[
  for (var i = 0; i < 24; i++)
    {
      'id': 'post-$i',
      'body': _postBodies[i % 4],
      'author_name': ['Siti Aminah', 'Budi Santoso', 'Ahmad Fauzi'][i % 3],
      'category': i % 4 == 3 ? 'Pengingat' : null,
      'pinned': i == 0,
      'published_at': _now
          .subtract(Duration(hours: 5 * i + 1))
          .toIso8601String(),
      'images': <Map<String, String>>[],
      'reaction_count': 40 - i,
      'reply_count': i % 6,
      'reacted': false,
      'url': 'https://riung.app/s/alumni-durisawo',
    },
];

final _announcements = [
  for (var i = 0; i < 6; i++)
    {
      'id': 'announcement-$i',
      'title': i == 0 ? 'Iuran tahun ini' : 'Pengumuman ke-$i',
      'body':
          // Bodies come from Riung as Markdown.
          'Assalamualaikum\\. Berikut **informasi** untuk seluruh anggota\\.\n\n'
          '- Iuran dibayar ke bendahara\n- Batas akhir bulan ini\n\n'
          'Silakan hubungi pengurus bila ada pertanyaan\\.',
      'pinned': i == 0,
      'published_at': _now.subtract(Duration(days: i)).toIso8601String(),
      'updated_at': _now.subtract(Duration(days: i)).toIso8601String(),
    },
];

const _firstNames = [
  'Siti',
  'Budi',
  'Ahmad',
  'Nur',
  'Rina',
  'Fajar',
  'Dewi',
  'Hasan',
  'Laila',
];
const _lastNames = ['Aminah', 'Santoso', 'Fauzi', 'Hidayati', 'Wijaya'];

final _members = [
  for (var i = 0; i < 45; i++)
    {
      'id': 'member-$i',
      'name': '${_firstNames[i % 9]} ${_lastNames[i % 5]}',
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
  'url': 'https://riung.app/s/alumni-durisawo',
};

// Replies written in this run, by post.
final _replies = <String, List<Map<String, Object?>>>{};

// As many replies as the post counts.
List<Map<String, Object?>> _sampleReplies(String postId) {
  final post = _posts.where((row) => row['id'] == postId).firstOrNull;
  final count =
      (post?['reply_count'] as int? ?? 0) - (_replies[postId]?.length ?? 0);
  return [
    for (var i = 0; i < count; i++)
      {
        'id': '$postId-reply-$i',
        'parent_id': i == 1 ? '$postId-reply-0' : null,
        'body': ['Aamiin, terima kasih infonya.', 'Insyaallah hadir.'][i % 2],
        'author_name': ['Nur Hidayah', 'Rizky Pratama'][i % 2],
        'created_at': _now
            .subtract(Duration(minutes: 50 - 7 * i))
            .toIso8601String(),
      },
  ];
}

Future<http.Response> _fakeBackend(http.Request request) async {
  await Future<void>.delayed(const Duration(milliseconds: 400));
  final segments = request.url.pathSegments.skip(1).toList(); // after /riung
  final q = (request.url.queryParameters['q'] ?? '').toLowerCase();
  final lists = {
    'members': [
      for (final member in _members)
        if ('${member['name']}'.toLowerCase().contains(q)) member,
    ],
    'events': _events,
    'announcements': _announcements,
    'posts': _feedOpen ? _posts : const <Map<String, Object?>>[],
  };
  Object? body;
  if (request.method != 'GET') {
    // The member actions. A real backend takes who the user is from its own
    // session, never from the app.
    final sent = jsonDecode(request.body) as Map<String, dynamic>;
    final post = segments.length > 1
        ? _posts.where((row) => row['id'] == segments[1]).firstOrNull
        : null;
    switch (segments) {
      case ['join']:
        _isMember = true;
        body = {'member': true, 'membership': _members.first};
      case ['posts']:
        _posts = [
          {
            'id': 'mine-${_posts.length}',
            'body': sent['body'],
            'author_name': _members.first['name'],
            'category': null,
            'pinned': false,
            'published_at': DateTime.now().toUtc().toIso8601String(),
            'images': <Map<String, String>>[],
            'reaction_count': 0,
            'reply_count': 0,
            'reacted': false,
          },
          ..._posts,
        ];
        body = {'id': _posts.first['id'], 'status': 'published'};
      case ['posts', final id, 'replies'] when post != null:
        (_replies[id] ??= []).add({
          'id': 'reply-${DateTime.now().microsecondsSinceEpoch}',
          'parent_id': null,
          'body': sent['body'],
          'author_name': _members.first['name'],
          'created_at': DateTime.now().toUtc().toIso8601String(),
        });
        post['reply_count'] = (post['reply_count'] as int) + 1;
        body = {'id': 'reply', 'status': 'published'};
      case ['posts', _, 'reaction'] when post != null:
        final reacted = sent['reacted'] == true;
        if (reacted != post['reacted']) {
          post['reacted'] = reacted;
          post['reaction_count'] =
              (post['reaction_count'] as int) + (reacted ? 1 : -1);
        }
        body = {'reacted': reacted, 'reaction_count': post['reaction_count']};
    }
  } else if (segments.length == 3 && segments[0] == 'posts') {
    final rows = [..._sampleReplies(segments[1]), ...?_replies[segments[1]]];
    body = {'items': rows, 'total': rows.length, 'limit': 100, 'offset': 0};
  } else if (segments.length == 1 && segments[0] == 'membership') {
    body = {
      'member': _isMember,
      'membership': _isMember ? _members.first : null,
    };
  } else if (segments.length == 1 && segments[0] == 'space') {
    body = {..._space, 'feed_open': _feedOpen};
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
