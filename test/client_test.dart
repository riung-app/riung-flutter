import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:riung_flutter/riung_flutter.dart';

import 'fake_backend.dart';

RiungClient clientOf(
  Future<http.Response> Function(http.Request request) handler, {
  String? token = 'app-token',
}) => RiungClient(
  baseUrl: 'https://api.partner.example/riung',
  tokenProvider: () async => token,
  httpClient: MockClient(handler),
);

void main() {
  test('sends the token of the app and calls each proxy route', () async {
    final backend = FakeBackend()
      ..members = [memberJson(1)]
      ..events = [eventJson('e1', startsAt: DateTime.utc(2026))]
      ..announcements = [announcementJson('a1')];
    final client = backend.client;

    expect((await client.getSpace()).name, 'Alumni Durisawo');
    expect((await client.listMembers()).items.single.name, 'Member 1');
    expect((await client.listEvents(limit: 5, offset: 0)).total, 1);
    expect((await client.getEvent('e1')).id, 'e1');
    expect((await client.listAnnouncements()).items.single.id, 'a1');
    expect((await client.getAnnouncement('a1')).id, 'a1');

    expect(backend.requests.map((r) => '${r.method} ${r.url}'), [
      'GET https://api.partner.example/riung/space',
      'GET https://api.partner.example/riung/members?limit=20&offset=0',
      'GET https://api.partner.example/riung/events?limit=5&offset=0',
      'GET https://api.partner.example/riung/events/e1',
      'GET https://api.partner.example/riung/announcements?limit=20&offset=0',
      'GET https://api.partner.example/riung/announcements/a1',
    ]);
    for (final request in backend.requests) {
      expect(request.headers['Authorization'], 'Bearer app-token');
    }
  });

  test('posts are read from /posts and /posts/{id}', () async {
    final backend = FakeBackend()..posts = [postJson('p1'), postJson('p2')];

    final page = await backend.client.listPosts(limit: 1, offset: 1);
    final post = await backend.client.getPost('p1');

    expect(page.items.single.id, 'p2');
    expect(page.total, 2);
    expect(post.id, 'p1');
    expect(backend.requests.map((r) => '${r.url}'), [
      'https://api.partner.example/riung/posts?limit=1&offset=1',
      'https://api.partner.example/riung/posts/p1',
    ]);
  });

  test('membership is asked with the token and nothing else', () async {
    final backend = FakeBackend()..member = true;

    final answer = await backend.client.getMembership();

    expect(answer.member, isTrue);
    expect(answer.membership!.id, 'member-7');
    final request = backend.requests.single;
    expect('${request.url}', 'https://api.partner.example/riung/membership');
    expect(request.headers['Authorization'], 'Bearer app-token');
    expect(request.body, isEmpty);

    // A backend without the route answers 404.
    backend.member = null;
    expect(
      backend.client.getMembership(),
      throwsA(isA<RiungNotFoundException>()),
    );
  });

  test('a null token sends no Authorization header', () async {
    late http.Request seen;
    final client = clientOf((request) async {
      seen = request;
      return json(200, spaceJson);
    }, token: null);

    await client.getSpace();

    expect(
      seen.headers.keys.map((k) => k.toLowerCase()),
      isNot(contains('authorization')),
    );
  });

  test('401 is sign-in required', () {
    final client = clientOf((_) async => errorJson(401, 'UNAUTHENTICATED'));
    expect(
      client.getSpace(),
      throwsA(
        isA<RiungSignInRequiredException>().having(
          (e) => e.message,
          'message',
          'message of UNAUTHENTICATED',
        ),
      ),
    );
  });

  test('404 is not found', () {
    final client = clientOf((_) async => errorJson(404, 'NOT_FOUND'));
    expect(client.getEvent('nope'), throwsA(isA<RiungNotFoundException>()));
  });

  test('503 is try again later, with Retry-After', () {
    final client = clientOf(
      (_) async =>
          errorJson(503, 'SERVICE_UNAVAILABLE', headers: {'retry-after': '30'}),
    );
    expect(
      client.listEvents(),
      throwsA(
        isA<RiungUnavailableException>().having(
          (e) => e.retryAfter,
          'retryAfter',
          const Duration(seconds: 30),
        ),
      ),
    );
  });

  test('any other status keeps its status and code', () {
    final client = clientOf((_) async => errorJson(422, 'VALIDATION_ERROR'));
    expect(
      client.listMembers(limit: 500),
      throwsA(
        isA<RiungRequestException>()
            .having((e) => e.statusCode, 'statusCode', 422)
            .having((e) => e.code, 'code', 'VALIDATION_ERROR'),
      ),
    );
  });

  test('a body that is not JSON or not the contract is a request error', () {
    expect(
      clientOf((_) async => http.Response('<html>', 502)).getSpace(),
      throwsA(
        isA<RiungRequestException>().having((e) => e.statusCode, 'status', 502),
      ),
    );
    expect(
      clientOf((_) async => json(200, {'name': 1})).getSpace(),
      throwsA(isA<RiungRequestException>()),
    );
  });
}
