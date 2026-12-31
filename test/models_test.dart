import 'package:flutter_test/flutter_test.dart';
import 'package:riung_flutter/riung_flutter.dart';

import 'fake_backend.dart';

void main() {
  test('space parses the example of open.yaml', () {
    final space = RiungSpace.fromJson(spaceJson);
    expect(space.id, '0b9f6a4e-3c1d-4b7a-9a52-6d0c2f1e8a11');
    expect(space.slug, 'alumni-durisawo');
    expect(space.name, 'Alumni Durisawo');
    expect(space.summary, 'Ikatan alumni.');
    expect(space.description, isNull);
    expect(space.logoUrl, isNull);
    expect(space.coverImageUrl, isNull);
    expect(space.type, 'community');
    expect(space.verificationStatus, 'verified');
    expect(space.city, 'Ponorogo');
    expect(space.region, 'Jawa Timur');
    expect(space.countryCode, 'ID');
    expect(space.timezone, 'Asia/Jakarta');
  });

  test('member parses, with and without the nullable join date', () {
    final member = RiungMember.fromJson({
      'id': 'm1',
      'name': 'Siti',
      'roles': ['Ketua', 'Bendahara'],
      'joined_at': '2024-03-01T10:00:00+07:00',
    });
    expect(member.roles, ['Ketua', 'Bendahara']);
    expect(member.joinedAt, DateTime.utc(2024, 3, 1, 3));
    expect(member.joinedAt!.isUtc, isTrue);

    expect(RiungMember.fromJson(memberJson(1)).joinedAt, isNull);
    // `joined_at` is not required by the schema, so it may be left out.
    expect(
      RiungMember.fromJson({'id': 'm', 'name': 'n', 'roles': <String>[]})
          .joinedAt,
      isNull,
    );
  });

  test('event parses with dates in UTC', () {
    final event = RiungEvent.fromJson({
      'id': 'e1',
      'series_id': 's1',
      'title': 'Reuni',
      'summary': 'Ringkas',
      'description': null,
      'type': 'gathering',
      'visibility': 'public',
      'timezone': 'Asia/Jakarta',
      'location_type': 'online',
      'cover_image_url': 'https://cdn.example/cover.jpg',
      'starts_at': '2026-12-31T12:00:00Z',
      'ends_at': '2026-12-31T14:00:00Z',
      'canceled': true,
    });
    expect(event.seriesId, 's1');
    expect(event.summary, 'Ringkas');
    expect(event.description, isNull);
    expect(event.visibility, 'public');
    expect(event.locationType, 'online');
    expect(event.coverImageUrl, 'https://cdn.example/cover.jpg');
    expect(event.startsAt, DateTime.utc(2026, 12, 31, 12));
    expect(event.endsAt, DateTime.utc(2026, 12, 31, 14));
    expect(event.canceled, isTrue);
  });

  test('announcement parses, published date nullable', () {
    final announcement = RiungAnnouncement.fromJson(
      announcementJson('a1', pinned: true),
    );
    expect(announcement.title, 'Announcement a1');
    expect(announcement.body, 'Body a1');
    expect(announcement.pinned, isTrue);
    expect(announcement.publishedAt, DateTime.utc(2026, 12, 1, 3));
    expect(announcement.updatedAt, DateTime.utc(2026, 12, 2, 3));

    final draft = RiungAnnouncement.fromJson({
      ...announcementJson('a2'),
      'published_at': null,
    });
    expect(draft.publishedAt, isNull);
  });

  test('post parses, with and without the optional fields', () {
    final post = RiungPost.fromJson({
      ...postJson('p1', pinned: true, images: ['https://img.example/1.jpg']),
      'category': 'Kabar',
      'url': 'https://riung.app/s/alumni-durisawo',
    });
    expect(post.id, 'p1');
    expect(post.body, 'Post p1');
    expect(post.authorName, 'Author p1');
    expect(post.category, 'Kabar');
    expect(post.pinned, isTrue);
    expect(post.publishedAt, DateTime.utc(2026, 12, 3, 3));
    expect(post.imageUrls, ['https://img.example/1.jpg']);
    expect(post.reactionCount, 4);
    expect(post.replyCount, 2);
    expect(post.url, 'https://riung.app/s/alumni-durisawo');

    final bare = RiungPost.fromJson(postJson('p2'));
    expect(bare.category, isNull);
    expect(bare.imageUrls, isEmpty);
    expect(bare.url, isNull);
  });

  test('feed_open is false when a backend leaves it out', () {
    expect(RiungSpace.fromJson(spaceJson).feedOpen, isFalse);
    expect(
      RiungSpace.fromJson({...spaceJson, 'feed_open': true}).feedOpen,
      isTrue,
    );
  });

  test('url is kept when sent, and null when null or left out', () {
    const url = 'https://riung.app/s/alumni-durisawo';
    final event = eventJson('e1', startsAt: DateTime.utc(2026));
    final announcement = announcementJson('a1');

    // Sent.
    expect(RiungSpace.fromJson({...spaceJson, 'url': url}).url, url);
    expect(
      RiungEvent.fromJson({...event, 'url': '$url/e/e1'}).url,
      '$url/e/e1',
    );
    expect(RiungAnnouncement.fromJson({...announcement, 'url': url}).url, url);
    // Null: the space has no public page.
    expect(RiungSpace.fromJson({...spaceJson, 'url': null}).url, isNull);
    expect(RiungEvent.fromJson({...event, 'url': null}).url, isNull);
    expect(
      RiungAnnouncement.fromJson({...announcement, 'url': null}).url,
      isNull,
    );
    // Left out: a backend from before the field.
    expect(RiungSpace.fromJson(spaceJson).url, isNull);
    expect(RiungEvent.fromJson(event).url, isNull);
    expect(RiungAnnouncement.fromJson(announcement).url, isNull);
  });

  test('membership parses a member and a non-member', () {
    final yes = RiungMembership.fromJson({
      'member': true,
      'membership': {
        'id': 'm1',
        'name': 'Siti',
        'roles': ['Ketua'],
        'joined_at': null,
      },
    });
    expect(yes.member, isTrue);
    expect(yes.membership!.name, 'Siti');
    expect(yes.membership!.joinedAt, isNull);

    final no = RiungMembership.fromJson({'member': false, 'membership': null});
    expect(no.member, isFalse);
    expect(no.membership, isNull);
  });

  test('page parses its items and counters', () {
    final page = RiungPage.fromJson({
      'items': [memberJson(1), memberJson(2)],
      'total': 45,
      'limit': 2,
      'offset': 20,
    }, RiungMember.fromJson);
    expect(page.items.map((m) => m.name), ['Member 1', 'Member 2']);
    expect(page.total, 45);
    expect(page.limit, 2);
    expect(page.offset, 20);
  });
}
