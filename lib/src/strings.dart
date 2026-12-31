import 'package:flutter/widgets.dart';

/// Every text the widgets show, in one language.
///
/// Pass [en] or [id] to a widget to fix the language, or leave `strings` out
/// to follow the locale of your app. For your own wording, start from one of
/// them: `RiungStrings.en.copyWith(retry: 'Reload')`.
class RiungStrings {
  const RiungStrings({
    required this.home,
    required this.events,
    required this.upcomingEvents,
    required this.event,
    required this.announcements,
    required this.navAnnouncements,
    required this.announcement,
    required this.members,
    required this.seeAll,
    required this.retry,
    required this.retryIn,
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
    required this.aboutRiung,
    required this.aboutTitle,
    required this.aboutWhat,
    required this.aboutDataTitle,
    required this.aboutData,
    required this.aboutPartnershipTitle,
    required this.aboutPartnership,
    required this.copyLink,
    required this.linkCopied,
    required this.openInRiung,
    required this.back,
    required this.signIn,
    required this.notAvailable,
    required this.notJoinedTitle,
    required this.notJoined,
    required this.checkAgain,
    required this.posts,
    required this.post,
    required this.noPosts,
    required this.reactions,
    required this.replies,
    required this.repliesHint,
    required this.months,
  });

  /// English, the default.
  static const en = RiungStrings(
    home: 'Home',
    events: 'Events',
    upcomingEvents: 'Upcoming events',
    event: 'Event',
    announcements: 'Announcements',
    navAnnouncements: 'Notices',
    announcement: 'Announcement',
    members: 'Members',
    seeAll: 'See all',
    retry: 'Try again',
    retryIn: 'Try again in {seconds}s',
    loadFailed: 'Could not load. Check your connection and try again.',
    signInRequired: 'Sign in to see this community.',
    notFound: 'This is no longer available.',
    tryAgainLater: 'The service is busy. Try again in a moment.',
    noEvents: 'No events yet.',
    noUpcomingEvents: 'No upcoming events.',
    noAnnouncements: 'No announcements yet.',
    noMembers: 'No members yet.',
    canceled: 'Canceled',
    pinned: 'Pinned',
    joined: 'Joined',
    logo: 'Logo',
    cover: 'Cover',
    aboutRiung: 'About Riung',
    aboutTitle: 'What is Riung?',
    aboutWhat: 'Riung is a community app. A community runs its space there: its members, events and announcements.',
    aboutDataTitle: 'Where this comes from',
    aboutData: 'Everything on these screens comes from the space of this community on Riung. This app reads it through its own server. You are not signed in to Riung here.',
    aboutPartnershipTitle: 'How they work together',
    aboutPartnership: 'The community gave this app read-only access to its space through the Riung Open API. Nothing you do here changes the space. Members who hid themselves from the directory are not listed. Email addresses and phone numbers are never shared.',
    copyLink: 'Copy link',
    linkCopied: 'Link copied',
    openInRiung: 'Open in Riung',
    back: 'Back',
    signIn: 'Sign in',
    notAvailable: 'This is not available right now. Try again later.',
    notJoinedTitle: 'You have not joined yet',
    notJoined: 'Join this community on Riung with the email you use in this app. Then come back and check again.',
    checkAgain: 'Check again',
    posts: 'Posts',
    post: 'Post',
    noPosts: 'No posts yet.',
    reactions: 'reactions',
    replies: 'replies',
    repliesHint: 'Open in Riung to read the replies or to reply.',
    months: [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ],
  );

  /// Indonesian.
  static const id = RiungStrings(
    home: 'Beranda',
    events: 'Kegiatan',
    upcomingEvents: 'Kegiatan mendatang',
    event: 'Kegiatan',
    announcements: 'Pengumuman',
    navAnnouncements: 'Pengumuman',
    announcement: 'Pengumuman',
    members: 'Anggota',
    seeAll: 'Lihat semua',
    retry: 'Coba lagi',
    retryIn: 'Coba lagi dalam {seconds} dtk',
    loadFailed: 'Gagal memuat. Periksa koneksi lalu coba lagi.',
    signInRequired: 'Masuk dulu untuk melihat komunitas ini.',
    notFound: 'Data ini sudah tidak tersedia.',
    tryAgainLater: 'Layanan sedang sibuk. Coba lagi sebentar lagi.',
    noEvents: 'Belum ada kegiatan.',
    noUpcomingEvents: 'Belum ada kegiatan mendatang.',
    noAnnouncements: 'Belum ada pengumuman.',
    noMembers: 'Belum ada anggota.',
    canceled: 'Dibatalkan',
    pinned: 'Disematkan',
    joined: 'Bergabung',
    logo: 'Logo',
    cover: 'Sampul',
    aboutRiung: 'Tentang Riung',
    aboutTitle: 'Apa itu Riung?',
    aboutWhat: 'Riung adalah aplikasi komunitas. Komunitas mengelola space-nya di sana: anggota, kegiatan, dan pengumuman.',
    aboutDataTitle: 'Asal data ini',
    aboutData: 'Semua yang tampil di layar ini berasal dari space komunitas ini di Riung. Aplikasi ini membacanya lewat servernya sendiri. Kamu tidak masuk ke Riung di sini.',
    aboutPartnershipTitle: 'Bentuk kerja sama',
    aboutPartnership: 'Komunitas memberi aplikasi ini akses baca ke space-nya lewat Riung Open API. Apa pun yang kamu lakukan di sini tidak mengubah space. Anggota yang menyembunyikan diri dari direktori tidak ditampilkan. Alamat email dan nomor telepon tidak pernah dibagikan.',
    copyLink: 'Salin tautan',
    linkCopied: 'Tautan disalin',
    openInRiung: 'Buka di Riung',
    back: 'Kembali',
    signIn: 'Masuk',
    notAvailable: 'Belum bisa ditampilkan saat ini. Coba lagi nanti.',
    notJoinedTitle: 'Kamu belum bergabung',
    notJoined: 'Bergabunglah dengan komunitas ini di Riung memakai email yang kamu pakai di aplikasi ini. Lalu kembali dan periksa lagi.',
    checkAgain: 'Periksa lagi',
    posts: 'Kiriman',
    post: 'Kiriman',
    noPosts: 'Belum ada kiriman.',
    reactions: 'reaksi',
    replies: 'balasan',
    repliesHint: 'Buka di Riung untuk membaca balasan atau membalas.',
    months: [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ],
  );

  /// Indonesian when the locale of the app is Indonesian, English for
  /// everything else.
  static RiungStrings of(BuildContext context) =>
      Localizations.maybeLocaleOf(context)?.languageCode == 'id' ? id : en;

  /// Label of the first tab.
  final String home;

  final String events;
  final String upcomingEvents;

  /// Title of the event screen.
  final String event;

  final String announcements;

  /// Label of the announcement tab. Keep it short.
  final String navAnnouncements;

  /// Title of the announcement screen.
  final String announcement;

  final String members;
  final String seeAll;
  final String retry;

  /// Shown while the server asked to wait. `{seconds}` is replaced.
  final String retryIn;

  final String loadFailed;

  /// Shown when your backend answers 401.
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

  /// Label of the Riung logo button in the header.
  final String aboutRiung;

  final String aboutTitle;
  final String aboutWhat;
  final String aboutDataTitle;
  final String aboutData;
  final String aboutPartnershipTitle;
  final String aboutPartnership;
  final String copyLink;
  final String linkCopied;
  final String openInRiung;

  /// Label of the back button.
  final String back;

  /// Button of the 401 state. Shown when the host app gives `onSignIn`.
  final String signIn;

  /// Shown when your backend answers with an error other than 401, 404 or 503.
  final String notAvailable;

  final String notJoinedTitle;

  /// Shown to a user who is not a member of the space.
  final String notJoined;

  final String checkAgain;

  /// Title of the feed.
  final String posts;

  /// Title of the post screen.
  final String post;

  final String noPosts;

  /// Comes after the number of reactions, for screen readers.
  final String reactions;

  /// Comes after the number of replies, for screen readers.
  final String replies;

  /// Shown on a post: replies are not in this app.
  final String repliesHint;

  /// Short month names, January first. Dates are written with these, so they
  /// follow the language of the texts.
  final List<String> months;

  RiungStrings copyWith({
    String? home,
    String? events,
    String? upcomingEvents,
    String? event,
    String? announcements,
    String? navAnnouncements,
    String? announcement,
    String? members,
    String? seeAll,
    String? retry,
    String? retryIn,
    String? loadFailed,
    String? signInRequired,
    String? notFound,
    String? tryAgainLater,
    String? noEvents,
    String? noUpcomingEvents,
    String? noAnnouncements,
    String? noMembers,
    String? canceled,
    String? pinned,
    String? joined,
    String? logo,
    String? cover,
    String? aboutRiung,
    String? aboutTitle,
    String? aboutWhat,
    String? aboutDataTitle,
    String? aboutData,
    String? aboutPartnershipTitle,
    String? aboutPartnership,
    String? copyLink,
    String? linkCopied,
    String? openInRiung,
    String? back,
    String? signIn,
    String? notAvailable,
    String? notJoinedTitle,
    String? notJoined,
    String? checkAgain,
    String? posts,
    String? post,
    String? noPosts,
    String? reactions,
    String? replies,
    String? repliesHint,
    List<String>? months,
  }) => RiungStrings(
    home: home ?? this.home,
    events: events ?? this.events,
    upcomingEvents: upcomingEvents ?? this.upcomingEvents,
    event: event ?? this.event,
    announcements: announcements ?? this.announcements,
    navAnnouncements: navAnnouncements ?? this.navAnnouncements,
    announcement: announcement ?? this.announcement,
    members: members ?? this.members,
    seeAll: seeAll ?? this.seeAll,
    retry: retry ?? this.retry,
    retryIn: retryIn ?? this.retryIn,
    loadFailed: loadFailed ?? this.loadFailed,
    signInRequired: signInRequired ?? this.signInRequired,
    notFound: notFound ?? this.notFound,
    tryAgainLater: tryAgainLater ?? this.tryAgainLater,
    noEvents: noEvents ?? this.noEvents,
    noUpcomingEvents: noUpcomingEvents ?? this.noUpcomingEvents,
    noAnnouncements: noAnnouncements ?? this.noAnnouncements,
    noMembers: noMembers ?? this.noMembers,
    canceled: canceled ?? this.canceled,
    pinned: pinned ?? this.pinned,
    joined: joined ?? this.joined,
    logo: logo ?? this.logo,
    cover: cover ?? this.cover,
    aboutRiung: aboutRiung ?? this.aboutRiung,
    aboutTitle: aboutTitle ?? this.aboutTitle,
    aboutWhat: aboutWhat ?? this.aboutWhat,
    aboutDataTitle: aboutDataTitle ?? this.aboutDataTitle,
    aboutData: aboutData ?? this.aboutData,
    aboutPartnershipTitle: aboutPartnershipTitle ?? this.aboutPartnershipTitle,
    aboutPartnership: aboutPartnership ?? this.aboutPartnership,
    copyLink: copyLink ?? this.copyLink,
    linkCopied: linkCopied ?? this.linkCopied,
    openInRiung: openInRiung ?? this.openInRiung,
    back: back ?? this.back,
    signIn: signIn ?? this.signIn,
    notAvailable: notAvailable ?? this.notAvailable,
    notJoinedTitle: notJoinedTitle ?? this.notJoinedTitle,
    notJoined: notJoined ?? this.notJoined,
    checkAgain: checkAgain ?? this.checkAgain,
    posts: posts ?? this.posts,
    post: post ?? this.post,
    noPosts: noPosts ?? this.noPosts,
    reactions: reactions ?? this.reactions,
    replies: replies ?? this.replies,
    repliesHint: repliesHint ?? this.repliesHint,
    months: months ?? this.months,
  );
}
