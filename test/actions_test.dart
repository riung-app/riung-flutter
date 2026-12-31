import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riung_flutter/riung_flutter.dart';

import 'fake_backend.dart';

Future<void> pump(WidgetTester tester, Widget screen) async {
  // Tall, so nothing to tap sits below the fold.
  tester.view.physicalSize = const Size(420, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: screen));
  await tester.pumpAndSettle();
}

FakeBackend feedBackend() => FakeBackend()
  ..space = {...spaceJson, 'feed_open': true}
  ..member = true
  ..posts = [postJson('p1')];

Iterable<String> writes(FakeBackend backend) => backend.requests
    .where((r) => r.method != 'GET')
    .map((r) => '${r.method} ${r.url.path.split('/riung').last} ${r.body}');

void main() {
  test('the client sends an action as JSON, without naming the user', () async {
    final backend = feedBackend();
    final client = backend.client;

    final receipt = await client.createPost('Halo', requestId: 'r-1');
    await client.createReply('p1', 'Hadir');
    final reaction = await client.setReaction('p1', reacted: true);
    final joined = await client.join();
    final replies = await client.listReplies('p1');

    expect(receipt.pendingReview, isFalse);
    expect((reaction.reacted, reaction.reactionCount), (true, 5));
    expect(joined.member, isTrue);
    expect(replies.items.single.body, 'Hadir');
    expect(writes(backend), [
      'POST /posts {"body":"Halo","request_id":"r-1"}',
      'POST /posts/p1/replies {"body":"Hadir"}',
      'PUT /posts/p1/reaction {"reacted":true}',
      'POST /join {}',
    ]);
    for (final request in backend.requests.where((r) => r.method != 'GET')) {
      expect(request.headers['Content-Type'], startsWith('application/json'));
      expect(request.headers['Authorization'], 'Bearer app-token');
      // Who acts is the business of the backend.
      expect(jsonDecode(request.body), isNot(contains('email')));
    }
    expect(
      RiungClient.newRequestId(),
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
  });

  test('a refusal says why', () async {
    final backend = feedBackend();
    for (final (status, code, reason) in [
      (403, 'NOT_A_MEMBER', RiungRefusal.notMember),
      (403, 'FORBIDDEN', RiungRefusal.notAllowed),
      (404, 'ACCOUNT_NOT_FOUND', RiungRefusal.noAccount),
      (409, 'JOIN_NOT_OPEN', RiungRefusal.joinNotOpen),
      (422, 'CONTENT_REJECTED', RiungRefusal.contentRejected),
    ]) {
      backend.refuseWith = (status, code);
      await expectLater(
        backend.client.join(),
        throwsA(
          isA<RiungRefusedException>().having(
            (e) => e.reason,
            'reason',
            reason,
          ),
        ),
      );
    }
  });

  testWidgets('without memberActions the screen only reads', (tester) async {
    final backend = feedBackend();

    await pump(tester, RiungSpaceScreen(client: backend.client));
    expect(find.text("What's new?"), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Love this post')), findsNothing);

    await tester.tap(find.text('Post p1'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Reply'), findsNothing);
    expect(writes(backend), isEmpty);
  });

  testWidgets('a member loves a post, and takes it back', (tester) async {
    final backend = feedBackend();

    await pump(
      tester,
      RiungSpaceScreen(client: backend.client, memberActions: true),
    );
    await tester.tap(find.bySemanticsLabel('Love this post, 4 reactions'));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Love this post, 5 reactions'),
      findsOneWidget,
    );
    expect(backend.reacted, {'p1'});

    await tester.tap(find.bySemanticsLabel('Love this post, 5 reactions'));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Love this post, 4 reactions'),
      findsOneWidget,
    );
    expect(backend.reacted, isEmpty);

    // Refused: the heart goes back and the reason is said.
    backend.refuseWith = (403, 'FORBIDDEN');
    await tester.tap(find.bySemanticsLabel('Love this post, 4 reactions'));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Love this post, 4 reactions'),
      findsOneWidget,
    );
    expect(find.text("This space doesn't allow that."), findsOneWidget);
  });

  testWidgets('a member writes a post from Home', (tester) async {
    final backend = feedBackend();

    await pump(
      tester,
      RiungSpaceScreen(client: backend.client, memberActions: true),
    );
    // The prompt carries the name of the member.
    await tester.tap(find.text("What's new?"));
    await tester.pumpAndSettle();
    expect(find.text('New discussion'), findsOneWidget);
    final post = find.widgetWithText(FilledButton, 'Post');
    expect(tester.widget<FilledButton>(post).onPressed, isNull);

    await tester.enterText(find.byType(TextField), '  Halo alumni  ');
    await tester.pump();
    await tester.tap(post);
    await tester.pumpAndSettle();

    // The sheet is gone and the feed shows the post.
    expect(find.text('New discussion'), findsNothing);
    expect(find.text('Halo alumni'), findsOneWidget);
    final sent = jsonDecode(
      backend.requests.singleWhere((r) => r.method == 'POST').body,
    );
    expect(sent['body'], 'Halo alumni');
    expect(sent['request_id'], isA<String>());
  });

  testWidgets('a refused post stays in the sheet, and a retry reuses its id', (
    tester,
  ) async {
    final backend = feedBackend()..refuseWith = (422, 'CONTENT_REJECTED');

    await pump(
      tester,
      RiungSpaceScreen(client: backend.client, memberActions: true),
    );
    await tester.tap(find.text("What's new?"));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Halo');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Post'));
    await tester.pumpAndSettle();

    expect(
      find.text("This text can't be posted. Please change it."),
      findsOneWidget,
    );
    expect(find.text('Halo'), findsOneWidget);

    backend
      ..refuseWith = null
      ..reviewFirst = true;
    await tester.tap(find.widgetWithText(FilledButton, 'Post'));
    await tester.pumpAndSettle();

    expect(find.text('Pending manager review'), findsOneWidget);
    final ids = backend.requests
        .where((r) => r.method == 'POST')
        .map((r) => jsonDecode(r.body)['request_id'])
        .toSet();
    expect(ids, hasLength(1));
  });

  testWidgets('a post shows its replies, and a member replies', (tester) async {
    final backend = feedBackend()
      ..replies = [replyJson('r1'), replyJson('r2', parentId: 'r1')];

    await pump(
      tester,
      RiungActions(
        memberActions: true,
        child: RiungPostDetail(client: backend.client, postId: 'p1'),
      ),
    );
    expect(find.text('2 replies'), findsOneWidget);
    expect(find.text('Reply r1'), findsOneWidget);
    expect(find.text('Reply r2'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Reply'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Hadir');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Reply').last);
    await tester.pumpAndSettle();

    expect(find.text('3 replies'), findsOneWidget);
    expect(find.text('Hadir'), findsOneWidget);
    expect(
      writes(backend).single,
      startsWith('POST /posts/p1/replies {"body":"Hadir"'),
    );
  });

  testWidgets('a backend without the replies route still shows the post', (
    tester,
  ) async {
    final backend = feedBackend()..replies = null;

    await pump(tester, RiungPostDetail(client: backend.client, postId: 'p1'));

    expect(find.text('Post p1'), findsOneWidget);
    expect(find.textContaining('replies'), findsNothing);
  });

  testWidgets('a user joins from the app', (tester) async {
    final backend = feedBackend()..member = false;

    await pump(
      tester,
      RiungSpaceScreen(client: backend.client, memberActions: true),
    );
    expect(find.text(RiungStrings.en.notJoinedJoinHere), findsOneWidget);
    expect(find.text('Open in Riung'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Join space'));
    await tester.pumpAndSettle();

    expect(find.text('You have not joined yet'), findsNothing);
    expect(find.text('Post p1'), findsOneWidget);
    expect(writes(backend), ['POST /join {}']);
  });

  testWidgets('a join that Riung refuses points to Riung', (tester) async {
    final backend = feedBackend()
      ..member = false
      ..refuseWith = (404, 'ACCOUNT_NOT_FOUND');
    final opened = <Uri>[];

    await pump(
      tester,
      RiungSpaceScreen(
        client: backend.client,
        memberActions: true,
        onOpenLink: opened.add,
      ),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Join space'));
    await tester.pumpAndSettle();

    expect(find.text(RiungStrings.en.joinNoAccount), findsOneWidget);
    expect(find.text('Join space'), findsNothing);
    await tester.tap(find.text('Open in Riung'));
    expect(opened, hasLength(1));
    expect(find.text('Check again'), findsOneWidget);
  });
}
