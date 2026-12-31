import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riung_flutter/riung_flutter.dart';
import 'package:riung_flutter/src/widgets/dock.dart';
import 'package:riung_flutter/src/widgets/space_parts.dart';

import 'fake_backend.dart';

Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  ThemeData? theme,
  double textScale = 1,
}) async {
  // A phone, unless the test chose a size.
  if (tester.view.physicalSize == const Size(2400, 1800)) {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: screen,
    ),
  );
  await tester.pumpAndSettle();
}

FakeBackend fullBackend() => FakeBackend()
  ..events = [
    eventJson(
      'new',
      startsAt: DateTime.now().add(const Duration(days: 3)),
      title: 'Reuni akbar',
    ),
    eventJson('old', startsAt: DateTime.utc(2020), title: 'Sudah lewat'),
  ]
  ..announcements = [announcementJson('a1', pinned: true)]
  ..members = [for (var i = 1; i <= 30; i++) memberJson(i)];

Finder hugeIcon(List<List<dynamic>> icon) => find.byWidgetPredicate(
  (widget) => widget is HugeIcon && identical(widget.icon, icon),
);

RiungDock dock(WidgetTester tester) => tester.widget(find.byType(RiungDock));

void main() {
  testWidgets('Home shows the space and upcoming events only', (tester) async {
    final backend = fullBackend();

    await pumpScreen(tester, RiungSpaceScreen(client: backend.client));

    expect(find.text('Alumni Durisawo'), findsOneWidget);
    expect(find.text('Ponorogo, Jawa Timur'), findsOneWidget);
    expect(find.text('Upcoming events'), findsOneWidget);
    expect(find.text('Reuni akbar'), findsOneWidget);
    expect(find.text('Sudah lewat'), findsNothing);
    expect(dock(tester).items, hasLength(4));
    // The other tabs load only when opened.
    expect(
      backend.requests.map((r) => r.url.path.split('/').last),
      unorderedEquals(['space', 'membership', 'events']),
    );
  });

  testWidgets('the bottom navigation opens each list', (tester) async {
    final backend = fullBackend();
    await pumpScreen(tester, RiungSpaceScreen(client: backend.client));

    await tester.tap(find.byTooltip('Events'));
    await tester.pumpAndSettle();
    expect(find.text('Sudah lewat'), findsOneWidget);

    await tester.tap(find.byTooltip('Announcements'));
    await tester.pumpAndSettle();
    expect(find.text('Announcement a1'), findsOneWidget);

    await tester.tap(find.byTooltip('Members'));
    await tester.pumpAndSettle();
    expect(find.text('Member 1'), findsOneWidget);
    expect(
      backend.requests.last.url.toString(),
      endsWith('/members?limit=20&offset=0'),
    );

    // A tab keeps what it loaded.
    final requests = backend.requests.length;
    await tester.tap(find.byTooltip('Events'));
    await tester.pumpAndSettle();
    expect(backend.requests, hasLength(requests));
  });

  testWidgets('"See all" on Home switches to the Events tab', (tester) async {
    await pumpScreen(tester, RiungSpaceScreen(client: fullBackend().client));

    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();

    expect(dock(tester).selectedIndex, 1);
    expect(find.text('Sudah lewat'), findsOneWidget);
  });

  testWidgets('showMembers false leaves the Members tab out', (tester) async {
    final backend = fullBackend();

    await pumpScreen(
      tester,
      RiungSpaceScreen(client: backend.client, showMembers: false),
    );

    expect(dock(tester).items, hasLength(3));
    expect(find.text('Members'), findsNothing);
  });

  testWidgets('the Riung logo opens the "What is Riung?" sheet', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await pumpScreen(tester, RiungSpaceScreen(client: fullBackend().client));

    await tester.tap(find.bySemanticsLabel('About Riung'));
    await tester.pumpAndSettle();

    expect(find.text('What is Riung?'), findsOneWidget);
    expect(find.text(RiungStrings.en.aboutData), findsOneWidget);
    expect(find.text(RiungStrings.en.aboutPartnership), findsOneWidget);
    // Without `onOpenLink` there is no dead button: the sheet shows the
    // address, which can be copied. Home carries neither.
    expect(find.text('Open in Riung'), findsNothing);
    expect(find.text('riung.app/app'), findsOneWidget);

    await tester.tap(find.text('Copy link').last);
    await tester.pumpAndSettle();
    expect(copied, 'https://riung.app/app');
    expect(find.text('Link copied'), findsOneWidget);
  });

  testWidgets('"Open in Riung" hands the address to the host app', (
    tester,
  ) async {
    final opened = <Uri>[];
    await pumpScreen(
      tester,
      RiungSpaceScreen(client: fullBackend().client, onOpenLink: opened.add),
    );

    // Not on the identity of the space: the sheet is the one way to Riung.
    expect(find.text('Open in Riung'), findsNothing);
    await tester.tap(find.bySemanticsLabel('About Riung'));
    await tester.pumpAndSettle();
    final button = find.widgetWithText(FilledButton, 'Open in Riung');
    // The one action of the sheet, as wide as its text column.
    expect(
      tester.getSize(button).width,
      tester.getSize(find.text(RiungStrings.en.aboutData)).width,
    );
    await tester.tap(button);

    // Without a `url` in the data: the address that opens the app.
    expect(opened, [Uri.parse('https://riung.app/app')]);
    expect(find.text('Copy link'), findsNothing);
  });

  testWidgets('"Open in Riung" uses the link of the space, on the space only', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Outside production the host is not riung.app; it is used as given.
    const spaceUrl = 'https://sandbox.example/s/alumni-durisawo';
    final backend = fullBackend()
      ..space = {...spaceJson, 'url': spaceUrl}
      ..events = [
        {
          ...eventJson(
            'e1',
            startsAt: DateTime.now().add(const Duration(days: 2)),
            title: 'Kajian',
          ),
          'url': '$spaceUrl/e/e1',
        },
      ]
      ..announcements = [
        {...announcementJson('a1'), 'url': spaceUrl},
      ];
    final opened = <String>[];
    await pumpScreen(
      tester,
      RiungSpaceScreen(
        client: backend.client,
        onOpenLink: (uri) => opened.add('$uri'),
      ),
    );

    // An event shows itself whole; it does not send the user away.
    await tester.tap(find.text('Kajian'));
    await tester.pumpAndSettle();
    expect(find.text('Open in Riung'), findsNothing);
    // The sheet of a screen opened from the space still knows the space.
    await tester.tap(find.bySemanticsLabel('About Riung'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open in Riung'));
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    // Nor does an announcement.
    await tester.tap(find.byTooltip('Announcements'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Announcement a1'));
    await tester.pumpAndSettle();
    expect(find.text('Open in Riung'), findsNothing);

    expect(opened, [spaceUrl]);
  });

  testWidgets('the not-joined invitation opens the link of the space', (
    tester,
  ) async {
    const spaceUrl = 'https://riung.app/s/alumni-durisawo';
    final backend = fullBackend()
      ..member = false
      ..space = {...spaceJson, 'url': spaceUrl};
    final opened = <String>[];
    await pumpScreen(
      tester,
      RiungSpaceScreen(
        client: backend.client,
        onOpenLink: (uri) => opened.add('$uri'),
      ),
    );

    await tester.tap(find.text('Open in Riung'));

    expect(opened, [spaceUrl]);
  });

  testWidgets('the header floats an X that closes the screen from any tab', (
    tester,
  ) async {
    final backend = fullBackend();
    await pumpScreen(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => RiungSpaceScreen(client: backend.client),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    // The first screen of an app has nothing to close.
    expect(hugeIcon(HugeIcons.strokeRoundedCancel01), findsNothing);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(AppBar), findsNothing);
    expect(hugeIcon(HugeIcons.strokeRoundedArrowLeft02), findsNothing);
    expect(tester.getSize(find.byTooltip('Close')).shortestSide, 44);
    // The X and the logo sit on the cover, which starts at the top edge.
    expect(tester.getTopLeft(find.byType(SpaceHeader)).dy, 0);

    // The system back button goes to Home before it leaves the screen.
    await tester.tap(find.byTooltip('Members'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(dock(tester).selectedIndex, 0);

    await tester.tap(find.byTooltip('Members'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(RiungSpaceScreen), findsNothing);
  });

  testWidgets('the screens wear the Riung look, not the theme of the host', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      RiungSpaceScreen(client: fullBackend().client),
      theme: ThemeData(colorSchemeSeed: Colors.teal),
    );
    final scheme = Theme.of(tester.element(find.byType(RiungDock))).colorScheme;

    expect(scheme.surface, Colors.white);
    expect(scheme.primary, const Color(0xFF0F172A));
    expect(scheme.tertiary, const Color(0xFF0048FF));
    // A dark host app gets the dark Riung look.
    await pumpScreen(
      tester,
      RiungSpaceScreen(client: fullBackend().client),
      theme: ThemeData(brightness: Brightness.dark),
    );
    expect(
      Theme.of(tester.element(find.byType(RiungDock))).colorScheme.surface,
      Colors.black,
    );
  });

  testWidgets('the menu shows a label for the active destination only', (
    tester,
  ) async {
    await pumpScreen(tester, RiungSpaceScreen(client: fullBackend().client));
    Finder inDock(String text) =>
        find.descendant(of: find.byType(RiungDock), matching: find.text(text));

    expect(find.byType(NavigationBar), findsNothing);
    expect(inDock('Home'), findsOneWidget);
    expect(inDock('Events'), findsNothing);

    await tester.tap(find.byTooltip('Events'));
    await tester.pumpAndSettle();
    expect(inDock('Events'), findsOneWidget);
    expect(inDock('Home'), findsNothing);
    // The pill is as wide as its four destinations, and centered.
    final pill = tester.getRect(
      find.descendant(
        of: find.byType(RiungDock),
        matching: find.byType(BackdropFilter),
      ),
    );
    expect(pill.width, 4 * 72 + 8);
    expect(pill.center.dx, 200);
  });

  testWidgets('navigation on top leaves the bottom free for the host app', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      RiungSpaceScreen(
        client: fullBackend().client,
        navigation: RiungNavigation.top,
      ),
    );

    expect(find.byType(RiungDock), findsNothing);
    expect(find.byType(ChoiceChip), findsNWidgets(4));

    await tester.tap(find.widgetWithText(ChoiceChip, 'Announcements'));
    await tester.pumpAndSettle();
    expect(find.text('Announcement a1'), findsOneWidget);
  });

  testWidgets('a language sent by the host app also words the dates', (
    tester,
  ) async {
    final backend = FakeBackend()
      ..events = [eventJson('e1', startsAt: DateTime(2031, 8, 17, 9))];

    await pumpScreen(
      tester,
      RiungSpaceScreen(client: backend.client, strings: RiungStrings.id),
    );

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Kegiatan mendatang'), findsOneWidget);
    expect(find.text('17 Agu 2031, 09:00 – 11:00'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Tentang Riung'));
    await tester.pumpAndSettle();
    expect(find.text('Apa itu Riung?'), findsOneWidget);
  });

  testWidgets('401 invites to sign in through the host app, then recovers', (
    tester,
  ) async {
    final backend = fullBackend()..failWith = 401;
    var signIns = 0;

    await pumpScreen(
      tester,
      RiungSpaceScreen(client: backend.client, onSignIn: () => signIns++),
    );
    expect(find.text('Sign in to see this community.'), findsOneWidget);
    // The navigation and the logo stay usable.
    expect(find.byType(RiungDock), findsOneWidget);
    expect(find.bySemanticsLabel('About Riung'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    expect(signIns, 1);

    // The invitation is on every tab.
    await tester.tap(find.byTooltip('Members'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);

    backend.failWith = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Member 1'), findsOneWidget);
  });

  testWidgets('401 without onSignIn shows the message and retry only', (
    tester,
  ) async {
    final backend = fullBackend()..failWith = 401;

    await pumpScreen(tester, RiungSpaceScreen(client: backend.client));

    expect(find.text('Sign in to see this community.'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('502 shows a neutral message, never the server message', (
    tester,
  ) async {
    final backend = fullBackend()..failWith = 502;

    await pumpScreen(tester, RiungSpaceScreen(client: backend.client));

    expect(
      find.text('This is not available right now. Try again later.'),
      findsOneWidget,
    );
    expect(find.textContaining('FAILED'), findsNothing);
  });

  testWidgets('a failed refresh keeps what is on screen', (tester) async {
    final backend = fullBackend();
    await pumpScreen(tester, RiungSpaceScreen(client: backend.client));

    backend.failWith = 503;
    await tester.fling(find.text('Ikatan alumni.'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Ikatan alumni.'), findsOneWidget);
    expect(find.text('Reuni akbar'), findsOneWidget);
    expect(
      find.text('The service is busy. Try again in a moment.'),
      findsOneWidget,
    );

    backend.failWith = null;
    await tester.tap(find.byTooltip('Members'));
    await tester.pumpAndSettle();
    backend.failWith = 503;
    await tester.fling(find.text('Member 1'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Member 1'), findsOneWidget);
  });

  testWidgets('members load 20 at a time and can be searched by name', (
    tester,
  ) async {
    final backend = FakeBackend()
      ..members = [
        for (var i = 1; i <= 45; i++) memberJson(i),
        {...memberJson(99), 'name': 'Siti Aminah'},
      ];
    Iterable<String> asked() => backend.requests
        .where((request) => request.url.path.endsWith('/members'))
        .map((request) => request.url.query);

    await pumpScreen(tester, RiungMemberList(client: backend.client));
    // The Riung standard height of a field.
    expect(tester.getSize(find.byType(TextField)).height, 44);
    // Only the first page is fetched until the list is scrolled.
    expect(asked(), ['limit=20&offset=0']);
    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(asked().elementAt(1), 'limit=20&offset=20');

    // One request once typing pauses, not one a letter.
    backend.requests.clear();
    await tester.enterText(find.byType(TextField), 'si');
    await tester.enterText(find.byType(TextField), ' Siti & am ');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(asked(), ['limit=20&offset=0&q=Siti+%26+am']);
    expect(find.text('Member 1'), findsNothing);

    backend.requests.clear();
    await tester.enterText(find.byType(TextField), 'aminah');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('Siti Aminah'), findsOneWidget);
    expect(find.text('Member 1'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('No member named "zzz".'), findsOneWidget);

    // Nothing found is no dead end: the message carries a way back.
    await tester.tap(find.widgetWithText(FilledButton, 'Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Member 1'), findsOneWidget);
    expect(find.byTooltip('Clear search'), findsNothing);
  });

  testWidgets('a failed search shows the error, not the rows of another', (
    tester,
  ) async {
    final backend = FakeBackend()
      ..members = [for (var i = 1; i <= 3; i++) memberJson(i)];
    await pumpScreen(tester, RiungMemberList(client: backend.client));
    expect(find.text('Member 1'), findsOneWidget);

    backend.failWith = 500;
    await tester.enterText(find.byType(TextField), 'mem');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Member 1'), findsNothing);

    backend.failWith = null;
    await tester.tap(find.text(RiungStrings.en.retry));
    await tester.pumpAndSettle();
    expect(find.text('Member 1'), findsOneWidget);
    expect(backend.requests.last.url.query, 'limit=20&offset=0&q=mem');
  });

  testWidgets('the menu steps aside for a keyboard', (tester) async {
    await pumpScreen(tester, RiungSpaceScreen(client: fullBackend().client));
    expect(find.byType(RiungDock), findsOneWidget);

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(find.byType(RiungDock), findsNothing);
  });

  testWidgets('a member row shows the name, then roles or the join date', (
    tester,
  ) async {
    final backend = FakeBackend()
      ..members = [
        {
          ...memberJson(1),
          'roles': ['Ketua', 'Bendahara'],
          'joined_at': '2026-10-20T03:00:00Z',
        },
        {...memberJson(2), 'joined_at': '2026-10-20T03:00:00Z'},
        memberJson(3),
      ];

    await pumpScreen(tester, RiungMemberList(client: backend.client));

    expect(find.text('Ketua, Bendahara'), findsOneWidget);
    expect(find.text('Joined 20 Oct 2026'), findsOneWidget);
    // A member without roles or join date is a name alone, not an empty line.
    expect(find.text('Member 3'), findsOneWidget);
    expect(find.textContaining('Joined'), findsOneWidget);
  });

  testWidgets('503 keeps retry off until Retry-After has passed', (
    tester,
  ) async {
    final backend = fullBackend()
      ..failWith = 503
      ..retryAfter = '30';
    await pumpScreen(tester, RiungMemberList(client: backend.client));

    expect(find.text('Try again in 30s'), findsOneWidget);
    final requests = backend.requests.length;
    await tester.tap(find.text('Try again in 30s'));
    await tester.pump();
    expect(backend.requests, hasLength(requests));

    await tester.pump(const Duration(seconds: 10));
    expect(find.text('Try again in 20s'), findsOneWidget);

    backend.failWith = null;
    await tester.pump(const Duration(seconds: 20));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Member 1'), findsOneWidget);
  });

  testWidgets('404 on a detail says it is no longer available', (tester) async {
    await pumpScreen(
      tester,
      RiungEventDetail(client: FakeBackend().client, eventId: 'gone'),
    );

    expect(find.text('This is no longer available.'), findsOneWidget);
  });

  testWidgets('an image that fails to load shows a placeholder', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final backend = fullBackend()
      ..space = {
        ...spaceJson,
        'cover_image_url': 'https://cdn.example/cover.jpg',
        'logo_url': 'https://cdn.example/logo.png',
      };

    await pumpScreen(tester, RiungSpaceScreen(client: backend.client));

    expect(hugeIcon(HugeIcons.strokeRoundedImage01), findsNWidgets(2));
    expect(find.bySemanticsLabel('Cover Alumni Durisawo'), findsOneWidget);
    expect(find.text('Reuni akbar'), findsOneWidget);
  });

  testWidgets('announcement body is shown without Markdown escapes', (
    tester,
  ) async {
    final backend = FakeBackend()
      ..announcements = [
        {
          ...announcementJson('a1'),
          'body': r'Selamat **hari guru** nasional\.',
        },
      ];

    await pumpScreen(tester, RiungAnnouncementList(client: backend.client));
    expect(find.text('Selamat hari guru nasional.'), findsOneWidget);

    await tester.tap(find.text('Announcement a1'));
    await tester.pumpAndSettle();
    expect(
      find.text('Selamat hari guru nasional.', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining(r'\'), findsNothing);
  });

  testWidgets('the member avatar stands out on a grey surface', (tester) async {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.green)
          .copyWith(surface: const Color(0xFFF2F2F2)),
    );
    final backend = FakeBackend()..members = [memberJson(1)];

    await pumpScreen(
      tester,
      RiungMemberList(client: backend.client),
      theme: theme,
    );

    final avatar = tester.widget<Container>(
      find.ancestor(of: find.text('M'), matching: find.byType(Container)).first,
    );
    final color = (avatar.decoration! as ShapeDecoration).color!;
    expect(color, isNot(theme.colorScheme.surface));
    // The letter sits in the middle of the circle.
    expect(
      tester.getCenter(find.text('M')),
      tester.getCenter(find.byWidget(avatar)),
    );
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'narrow screen, large text and long names fit (${brightness.name})',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final long = 'Ikatan Keluarga Besar Alumni Pondok Pesantren ' * 4;
        final backend = FakeBackend()
          ..space = {...spaceJson, 'name': long, 'summary': long * 3}
          ..events = [
            eventJson(
              'e1',
              startsAt: DateTime.now().add(const Duration(days: 40)),
              title: long,
              canceled: true,
            ),
          ]
          ..announcements = [
            {
              ...announcementJson('a1', pinned: true),
              'title': long,
              'body': long * 20,
            },
          ]
          ..members = [
            {
              ...memberJson(1),
              'name': long,
              'roles': [long, long],
              'joined_at': '2024-03-01T10:00:00Z',
            },
          ];

        await pumpScreen(
          tester,
          RiungSpaceScreen(client: backend.client),
          theme: ThemeData(brightness: brightness),
          textScale: 2,
        );
        await tester.tap(hugeIcon(HugeIcons.strokeRoundedCalendar03));
        await tester.pumpAndSettle();
        expect(find.text('Canceled'), findsOneWidget);
        await tester.tap(hugeIcon(HugeIcons.strokeRoundedUserGroup));
        await tester.pumpAndSettle();
        expect(find.text('I'), findsOneWidget);
        await tester.tap(hugeIcon(HugeIcons.strokeRoundedMegaphone01));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Pinned'));
        await tester.pumpAndSettle();
        expect(find.byType(RiungAnnouncementDetail), findsOneWidget);

        await tester.tap(find.bySemanticsLabel('About Riung').last);
        await tester.pumpAndSettle();
        expect(find.text('What is Riung?'), findsOneWidget);
        // A layout overflow would have failed the test by now.
      },
    );
  }

  group('feed', () {
    FakeBackend feedBackend() => fullBackend()
      ..space = {...spaceJson, 'feed_open': true}
      ..posts = [
        postJson('pin', pinned: true),
        for (var i = 1; i <= 30; i++) postJson('p$i'),
      ];

    List<String> paths(FakeBackend backend) => [
      for (final r in backend.requests) r.url.path.split('/').last,
    ];

    testWidgets('an open feed is Home, page by page', (tester) async {
      final backend = feedBackend();

      await pumpScreen(tester, RiungSpaceScreen(client: backend.client));

      expect(find.text('Alumni Durisawo'), findsOneWidget);
      expect(find.text('Posts'), findsOneWidget);
      expect(find.text('Post pin'), findsOneWidget);
      // A row is one node for a screen reader, numbers in words.
      expect(
        find.bySemanticsLabel(
          RegExp(r'Post pin[\s\S]*4 reactions[\s\S]*2 replies'),
        ),
        findsOneWidget,
      );
      // The feed takes the place of upcoming events, and is not read whole.
      expect(find.text('Upcoming events'), findsNothing);
      expect(paths(backend), isNot(contains('events')));
      expect(
        backend.requests
            .where((r) => r.url.path.endsWith('/posts'))
            .single
            .url
            .queryParameters,
        {'limit': '20', 'offset': '0'},
      );
    });

    testWidgets('a post opens whole, with its numbers', (tester) async {
      final backend = feedBackend()
        ..posts = [
          {...postJson('p1'), 'url': 'https://riung.app/s/alumni-durisawo'},
        ];
      final opened = <String>[];
      await pumpScreen(
        tester,
        RiungSpaceScreen(
          client: backend.client,
          onOpenLink: (uri) => opened.add('$uri'),
        ),
      );

      await tester.tap(find.text('Post p1'));
      await tester.pumpAndSettle();

      expect(find.text('Post'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('2 replies')), findsOneWidget);
      // The post is read here; nothing sends the user to Riung.
      expect(find.text('Open in Riung'), findsNothing);
      expect(opened, isEmpty);
    });

    testWidgets('an open feed without posts says so, and shows no events', (
      tester,
    ) async {
      final backend = feedBackend()..posts = [];

      await pumpScreen(tester, RiungSpaceScreen(client: backend.client));

      expect(find.text('No posts yet.'), findsOneWidget);
      expect(find.text('Alumni Durisawo'), findsOneWidget);
      expect(find.text('Upcoming events'), findsNothing);
    });

    testWidgets('a closed feed shows upcoming events and asks for no post', (
      tester,
    ) async {
      final backend = feedBackend()..space = {...spaceJson, 'feed_open': false};

      await pumpScreen(tester, RiungSpaceScreen(client: backend.client));

      expect(find.text('Upcoming events'), findsOneWidget);
      expect(paths(backend), isNot(contains('posts')));
    });

    for (final status in [404, 502]) {
      testWidgets('a backend that answers $status on /posts shows events', (
        tester,
      ) async {
        final backend = feedBackend()..postsFailWith = status;

        await pumpScreen(tester, RiungSpaceScreen(client: backend.client));

        expect(find.text('Upcoming events'), findsOneWidget);
        expect(find.text('Reuni akbar'), findsOneWidget);
        expect(find.text(RiungStrings.en.retry), findsNothing);
      });
    }

    testWidgets('a pull to refresh asks for the feed again', (tester) async {
      // The key had no posts scope; it has one now.
      final backend = feedBackend()..postsFailWith = 502;
      await pumpScreen(tester, RiungSpaceScreen(client: backend.client));
      expect(find.text('Upcoming events'), findsOneWidget);

      backend.postsFailWith = null;
      await tester.fling(
        find.text('Upcoming events'),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();

      expect(find.text('Upcoming events'), findsNothing);
    });

    testWidgets('a busy service keeps the feed and offers a retry', (
      tester,
    ) async {
      final backend = feedBackend()..postsFailWith = 503;

      await pumpScreen(tester, RiungSpaceScreen(client: backend.client));
      // The wait the backend asked for.
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(seconds: 1));
      }

      expect(find.text('Upcoming events'), findsNothing);
      backend.postsFailWith = null;
      await tester.tap(find.text(RiungStrings.en.retry));
      await tester.pumpAndSettle();
      expect(find.text('Post pin'), findsOneWidget);
    });

    testWidgets('pull to refresh reads the space and the posts again', (
      tester,
    ) async {
      final backend = feedBackend();
      await pumpScreen(tester, RiungSpaceScreen(client: backend.client));
      backend.requests.clear();

      await tester.fling(find.text('Post pin'), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();

      expect(paths(backend), containsAll(['space', 'posts']));
    });

    testWidgets('a post image that cannot load falls back to a placeholder', (
      tester,
    ) async {
      final backend = feedBackend()
        ..posts = [
          postJson(
            'p1',
            images: ['https://img.example/a.jpg', 'https://img.example/b.jpg'],
          ),
        ];

      await pumpScreen(tester, RiungSpaceScreen(client: backend.client));

      // Several images sit side by side to swipe through.
      expect(hugeIcon(HugeIcons.strokeRoundedImage01), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a user who has not joined sees no feed', (tester) async {
      final backend = feedBackend()..member = false;

      await pumpScreen(tester, RiungSpaceScreen(client: backend.client));

      expect(find.text('You have not joined yet'), findsOneWidget);
      expect(paths(backend), isNot(contains('posts')));
    });

    testWidgets('the feed fits a narrow screen with large text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final backend = feedBackend()
        ..posts = [
          {
            ...postJson('p1', pinned: true),
            'author_name': 'Nama penulis yang sangat panjang sekali ' * 3,
            'category': 'Kategori yang panjang',
          },
        ];

      await pumpScreen(
        tester,
        RiungSpaceScreen(client: backend.client, strings: RiungStrings.id),
        textScale: 2,
      );

      expect(find.text('Kiriman'), findsOneWidget);
    });
  });

  group('membership', () {
    testWidgets('a member sees everything, after one check', (tester) async {
      final backend = fullBackend()..member = true;

      await pumpScreen(tester, RiungSpaceScreen(client: backend.client));
      await tester.tap(find.byTooltip('Members'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Events'));
      await tester.pumpAndSettle();

      expect(find.text('You have not joined yet'), findsNothing);
      expect(dock(tester).items, hasLength(4));
      // Once for the screen, not once per tab.
      expect(
        backend.requests.where((r) => r.url.path.endsWith('/membership')),
        hasLength(1),
      );
    });

    testWidgets('a user who has not joined sees the space and the way in', (
      tester,
    ) async {
      final backend = fullBackend()..member = false;
      final opened = <Uri>[];

      await pumpScreen(
        tester,
        RiungSpaceScreen(client: backend.client, onOpenLink: opened.add),
      );

      expect(find.text('Alumni Durisawo'), findsOneWidget);
      expect(find.text('Ikatan alumni.'), findsOneWidget);
      expect(find.text('You have not joined yet'), findsOneWidget);
      expect(find.text(RiungStrings.en.notJoined), findsOneWidget);
      // No menu, and nothing of the tabs is loaded.
      expect(find.byType(RiungDock), findsNothing);
      expect(find.text('Upcoming events'), findsNothing);
      expect(
        backend.requests.map((r) => r.url.path.split('/').last),
        unorderedEquals(['space', 'membership']),
      );

      await tester.tap(find.text('Open in Riung'));
      expect(opened, [Uri.parse('https://riung.app/app')]);
    });

    testWidgets('"Check again" lets a user in who has joined meanwhile', (
      tester,
    ) async {
      final backend = fullBackend()..member = false;
      await pumpScreen(tester, RiungSpaceScreen(client: backend.client));
      expect(find.byType(RiungDock), findsNothing);

      backend.member = true;
      await tester.tap(find.text('Check again'));
      await tester.pumpAndSettle();

      expect(find.text('You have not joined yet'), findsNothing);
      expect(find.byType(RiungDock), findsOneWidget);
      expect(find.text('Reuni akbar'), findsOneWidget);
    });

    testWidgets('membersOnly false shows everything and the invitation', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final backend = fullBackend()..member = false;

      await pumpScreen(
        tester,
        RiungSpaceScreen(client: backend.client, membersOnly: false),
      );

      expect(find.text('You have not joined yet'), findsOneWidget);
      expect(find.byType(RiungDock), findsOneWidget);
      expect(find.text('Reuni akbar'), findsOneWidget);
    });

    testWidgets('a backend without the route shows everything', (tester) async {
      final backend = fullBackend(); // member == null: 404

      await pumpScreen(tester, RiungSpaceScreen(client: backend.client));

      expect(find.text('You have not joined yet'), findsNothing);
      expect(find.byType(RiungDock), findsOneWidget);
      expect(find.text('Reuni akbar'), findsOneWidget);
    });

    for (final status in [502, 503]) {
      testWidgets('a check that fails with $status locks nobody out', (
        tester,
      ) async {
        final backend = fullBackend()
          ..member = false
          ..membershipFailWith = status;

        await pumpScreen(tester, RiungSpaceScreen(client: backend.client));

        expect(find.text('You have not joined yet'), findsNothing);
        expect(find.byType(RiungDock), findsOneWidget);
        expect(find.text('Reuni akbar'), findsOneWidget);
      });
    }

    testWidgets('a failed check on refresh keeps the last answer', (
      tester,
    ) async {
      final backend = fullBackend()..member = false;
      await pumpScreen(tester, RiungSpaceScreen(client: backend.client));

      backend.membershipFailWith = 503;
      await tester.tap(find.text('Check again'));
      await tester.pumpAndSettle();

      expect(find.text('You have not joined yet'), findsOneWidget);
      expect(find.byType(RiungDock), findsNothing);
    });

    testWidgets('the invitation fits a narrow screen with large text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final backend = fullBackend()..member = false;

      await pumpScreen(
        tester,
        RiungSpaceScreen(client: backend.client, strings: RiungStrings.id),
        textScale: 2,
      );

      expect(find.text('Kamu belum bergabung'), findsOneWidget);
    });
  });

  testWidgets('pull to refresh on Home loads the space again', (tester) async {
    final backend = fullBackend();
    await pumpScreen(tester, RiungSpaceScreen(client: backend.client));

    backend.space = {...spaceJson, 'summary': 'Ringkasan baru.'};
    await tester.fling(find.text('Ikatan alumni.'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(find.text('Ringkasan baru.'), findsOneWidget);
  });
}
