import 'package:flutter/widgets.dart';

/// Every text the widgets show. Pass your own to a widget to override.
class RiungStrings {
  const RiungStrings({
    required this.events,
    required this.upcomingEvents,
    required this.event,
    required this.announcements,
    required this.announcement,
    required this.members,
    required this.seeAll,
    required this.retry,
    required this.loadFailed,
    required this.signInRequired,
    required this.notFound,
    required this.tryAgainLater,
    required this.noEvents,
    required this.noUpcomingEvents,
    required this.noAnnouncements,
    required this.noMembers,
    required this.canceled,
    required this.pinned,
    required this.joined,
    required this.logo,
    required this.cover,
  });

  /// Indonesian, the default.
  static const id = RiungStrings(
    events: 'Kegiatan',
    upcomingEvents: 'Kegiatan mendatang',
    event: 'Kegiatan',
    announcements: 'Pengumuman',
    announcement: 'Pengumuman',
    members: 'Anggota',
    seeAll: 'Lihat semua',
    retry: 'Coba lagi',
    loadFailed: 'Gagal memuat. Periksa koneksi lalu coba lagi.',
    signInRequired: 'Sesi berakhir. Silakan masuk lagi.',
    notFound: 'Data tidak ditemukan.',
    tryAgainLater: 'Layanan sedang sibuk. Coba lagi nanti.',
    noEvents: 'Belum ada kegiatan.',
    noUpcomingEvents: 'Belum ada kegiatan mendatang.',
    noAnnouncements: 'Belum ada pengumuman.',
    noMembers: 'Belum ada anggota.',
    canceled: 'Dibatalkan',
    pinned: 'Disematkan',
    joined: 'Bergabung',
    logo: 'Logo',
    cover: 'Sampul',
  );

  static const en = RiungStrings(
    events: 'Events',
    upcomingEvents: 'Upcoming events',
    event: 'Event',
    announcements: 'Announcements',
    announcement: 'Announcement',
    members: 'Members',
    seeAll: 'See all',
    retry: 'Try again',
    loadFailed: 'Could not load. Check your connection and try again.',
    signInRequired: 'Your session ended. Please sign in again.',
    notFound: 'Not found.',
    tryAgainLater: 'The service is busy. Try again later.',
    noEvents: 'No events yet.',
    noUpcomingEvents: 'No upcoming events.',
    noAnnouncements: 'No announcements yet.',
    noMembers: 'No members yet.',
    canceled: 'Canceled',
    pinned: 'Pinned',
    joined: 'Joined',
    logo: 'Logo',
    cover: 'Cover',
  );

  /// English for an English locale, Indonesian for everything else.
  static RiungStrings of(BuildContext context) =>
      Localizations.maybeLocaleOf(context)?.languageCode == 'en' ? en : id;

  final String events;
  final String upcomingEvents;

  /// Title of the event screen.
  final String event;
  final String announcements;

  /// Title of the announcement screen.
  final String announcement;
  final String members;
  final String seeAll;
  final String retry;
  final String loadFailed;
  final String signInRequired;
  final String notFound;
  final String tryAgainLater;
  final String noEvents;
  final String noUpcomingEvents;
  final String noAnnouncements;
  final String noMembers;
  final String canceled;
  final String pinned;

  /// Comes before the join date, for example "Joined 3 Jan 2026".
  final String joined;

  /// Comes before the space name in the label of the logo image.
  final String logo;

  /// Comes before the name in the label of a cover image.
  final String cover;
}
