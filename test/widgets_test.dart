import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riung_flutter/riung_flutter.dart';

import 'fake_backend.dart';

/// Pumps [screen] in an app without localization delegates. Such an app
/// runs in `en_US`, so the texts are English.
Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(MaterialApp(home: screen));
  await tester.pumpAndSettle();
}

void main() {
  final soon = DateTime.now().add(const Duration(days: 3));

  testWidgets('space screen shows the space and its sections', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final backend = FakeBackend()
      ..events = [
        eventJson('new', startsAt: soon, title: 'Reuni akbar'),
        eventJson('old', startsAt: DateTime.utc(2020), title: 'Sudah lewat'),
      ]
      ..announcements = [announcementJson('a1', pinned: true)]
      ..members = [for (var i = 1; i <= 8; i++) memberJson(i)];

    await pumpScreen(tester, RiungSpaceDetail(client: backend.client));

    expect(find.text('Alumni Durisawo'), findsNWidgets(2)); // app bar + header
    expect(find.text('Ikatan alumni.'), findsOneWidget);
    expect(find.text('Ponorogo, Jawa Timur'), findsOneWidget);
    expect(find.text('Upcoming events'), findsOneWidget);
    expect(find.text('Reuni akbar'), findsOneWidget);
    expect(find.text('Sudah lewat'), findsNothing);
    expect(find.text('Announcement a1'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Pinned')), findsOneWidget);
    expect(find.text('Member 5'), findsOneWidget);
    expect(find.text('Member 6'), findsNothing);
    expect(find.text('See all'), findsNWidgets(3));

    // "See all" opens the full list.
    await tester.tap(find.text('See all').last);
    await tester.pumpAndSettle();
    expect(find.byType(RiungMemberList), findsOneWidget);
    expect(find.text('Member 8'), findsOneWidget);
  });

  testWidgets('showMembers false leaves the member section out', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final backend = FakeBackend()..members = [memberJson(1)];

    await pumpScreen(
      tester,
      RiungSpaceDetail(client: backend.client, showMembers: false),
    );

    expect(find.text('Members'), findsNothing);
    expect(find.text('See all'), findsNWidgets(2));
    expect(
      backend.requests.any((r) => r.url.path.endsWith('/members')),
      isFalse,
    );
  });

  testWidgets('strings follow the locale, English by default', (tester) async {
    Future<RiungStrings> stringsFor(Locale locale) async {
      late RiungStrings strings;
      await tester.pumpWidget(
        Localizations(
          locale: locale,
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: Builder(
            builder: (context) {
              strings = RiungStrings.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      return strings;
    }

    expect(await stringsFor(const Locale('id')), same(RiungStrings.id));
    expect(await stringsFor(const Locale('en', 'US')), same(RiungStrings.en));
    expect(await stringsFor(const Locale('fr')), same(RiungStrings.en));
  });

  testWidgets('strings can be overridden', (tester) async {
    final backend = FakeBackend();

    await pumpScreen(tester, RiungEventList(client: backend.client));
    expect(find.text('Events'), findsOneWidget);

    await pumpScreen(
      tester,
      RiungEventList(client: backend.client, strings: RiungStrings.id),
    );
    expect(find.text('Kegiatan'), findsOneWidget);
    expect(find.text('Belum ada kegiatan.'), findsOneWidget);
  });

  testWidgets('an empty list shows the empty state', (tester) async {
    await pumpScreen(
      tester,
      RiungAnnouncementList(client: FakeBackend().client),
    );

    expect(find.text('No announcements yet.'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('a failed load shows retry, and retry loads the list', (
    tester,
  ) async {
    final backend = FakeBackend()
      ..members = [memberJson(1)]
      ..failWith = 503;

    await pumpScreen(tester, RiungMemberList(client: backend.client));
    expect(
      find.text('The service is busy. Try again in a moment.'),
      findsOneWidget,
    );
    expect(find.text('Member 1'), findsNothing);

    backend.failWith = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Member 1'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('a failed detail shows retry, and retry loads it', (
    tester,
  ) async {
    final backend = FakeBackend()
      ..announcements = [announcementJson('a1')]
      ..failWith = 401;

    await pumpScreen(
      tester,
      RiungAnnouncementDetail(client: backend.client, announcementId: 'a1'),
    );
    expect(find.text('Sign in to see this community.'), findsOneWidget);

    backend.failWith = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Body a1'), findsOneWidget);
  });

  testWidgets('the list loads the second page near its end', (tester) async {
    final backend = FakeBackend()
      ..members = [for (var i = 1; i <= 45; i++) memberJson(i)];

    await pumpScreen(tester, RiungMemberList(client: backend.client));
    expect(find.text('Member 1'), findsOneWidget);
    expect(backend.requests.single.url.query, 'limit=20&offset=0');

    // The search field scrolls too; scroll the list.
    final list = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Member 25'),
      400,
      scrollable: list,
    );
    await tester.pumpAndSettle();
    expect(backend.requests[1].url.query, 'limit=20&offset=20');

    await tester.scrollUntilVisible(
      find.text('Member 45'),
      400,
      scrollable: list,
    );
    await tester.pumpAndSettle();
    expect(backend.requests.map((r) => r.url.query), [
      'limit=20&offset=0',
      'limit=20&offset=20',
      'limit=20&offset=40',
    ]);
  });

  testWidgets('pull to refresh loads the first page again', (tester) async {
    final backend = FakeBackend()..members = [memberJson(1)];
    await pumpScreen(tester, RiungMemberList(client: backend.client));

    backend.members = [memberJson(1), memberJson(2)];
    await tester.fling(find.text('Member 1'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(find.text('Member 2'), findsOneWidget);
  });

  testWidgets('a canceled event is marked, not hidden', (tester) async {
    final backend = FakeBackend()
      ..events = [
        eventJson('e1', startsAt: soon, title: 'Futsal', canceled: true),
        eventJson('e2', startsAt: soon, title: 'Kajian'),
      ];

    await pumpScreen(tester, RiungEventList(client: backend.client));
    expect(find.text('Futsal'), findsOneWidget);
    expect(find.text('Canceled'), findsOneWidget);

    await tester.tap(find.text('Futsal'));
    await tester.pumpAndSettle();
    expect(find.byType(RiungEventDetail), findsOneWidget);
    expect(find.text('CANCELED'), findsOneWidget);
  });

  testWidgets('an event is laid out like an event of the Riung app', (
    tester,
  ) async {
    final backend = FakeBackend()
      ..events = [
        {
          ...eventJson('e1', startsAt: soon, title: 'Reuni'),
          'summary': 'Short',
          'description': 'The whole text.',
        },
        {...eventJson('e2', startsAt: soon), 'location_type': 'spaceship'},
      ];

    await pumpScreen(
      tester,
      RiungEventDetail(client: backend.client, eventId: 'e1'),
    );
    expect(find.text('UPCOMING'), findsOneWidget);
    expect(find.text('In person'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
    // The description stands alone; the summary is its stand-in.
    expect(find.text('The whole text.'), findsOneWidget);
    expect(find.text('Short'), findsNothing);
    // No white bar: the logo floats, and nothing sends the user to Riung.
    expect(find.byType(AppBar), findsNothing);
    expect(find.bySemanticsLabel('About Riung'), findsOneWidget);
    expect(find.text('Open in Riung'), findsNothing);

    // An unknown format shows no badge; an event without text says so.
    await pumpScreen(
      tester,
      RiungEventDetail(client: backend.client, eventId: 'e2'),
    );
    expect(find.text('In person'), findsNothing);
    expect(find.text('No description yet.'), findsOneWidget);
  });

  testWidgets('event time is shown in local time with the date', (
    tester,
  ) async {
    final startsAt = DateTime.utc(2026, 12, 31, 12);
    final backend = FakeBackend()
      ..events = [eventJson('e1', startsAt: startsAt)];

    await pumpScreen(tester, RiungEventList(client: backend.client));

    final local = startsAt.toLocal();
    final date = '${local.day} ${RiungStrings.en.months[local.month - 1]}';
    final time = '${local.hour}'.padLeft(2, '0');
    expect(
      find.textContaining('$date ${local.year}, $time:00'),
      findsOneWidget,
    );
  });

  testWidgets('onEventTap lets the host app route itself', (tester) async {
    final backend = FakeBackend()..events = [eventJson('e1', startsAt: soon)];
    RiungEvent? tapped;

    await pumpScreen(
      tester,
      RiungEventList(client: backend.client, onEventTap: (e) => tapped = e),
    );
    await tester.tap(find.text('Event e1'));
    await tester.pumpAndSettle();

    expect(tapped?.id, 'e1');
    expect(find.byType(RiungEventDetail), findsNothing);
  });
}
