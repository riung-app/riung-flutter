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
    required this.searchMembers,
    required this.clearSearch,
    required this.noMembersFound,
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
    required this.close,
    required this.about,
    required this.upcoming,
    required this.live,
    required this.ended,
    required this.online,
    required this.inPerson,
    required this.hybrid,
    required this.noDescription,
    required this.join,
    required this.notJoinedJoinHere,
    required this.joinNoAccount,
    required this.joinNotOpen,
    required this.joinFirst,
    required this.newPost,
    required this.composerHint,
    required this.postAction,
    required this.reply,
    required this.replyHint,
    required this.replyingTo,
    required this.noReplies,
    required this.cancel,
    required this.pendingReview,
    required this.actionFailed,
    required this.notAllowed,
    required this.contentRejected,
    required this.love,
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
    searchMembers: 'Search members',
    clearSearch: 'Clear search',
    noMembersFound: 'No member named "{query}".',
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
    aboutPartnership: 'The community gave this app access to its space through the Riung Open API. When you join, post, react or reply here, it shows in the space under your name on Riung. Members who hid themselves from the directory are not listed. Email addresses and phone numbers are never shared.',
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
    close: 'Close',
    about: 'About',
    upcoming: 'Upcoming',
    live: 'Live',
    ended: 'Ended',
    online: 'Online',
    inPerson: 'In person',
    hybrid: 'Hybrid',
    noDescription: 'No description yet.',
    join: 'Join space',
    notJoinedJoinHere: 'Join with the email you use in this app to see events, announcements and discussions.',
    joinNoAccount: 'No Riung account uses your email yet. Create one on Riung, then come back.',
    joinNotOpen: 'This space takes new members on Riung.',
    joinFirst: 'Join the space first.',
    newPost: 'New discussion',
    composerHint: "What's new?",
    postAction: 'Post',
    reply: 'Reply',
    replyHint: 'Write a reply…',
    replyingTo: 'Replying to {name}',
    noReplies: 'No replies yet.',
    cancel: 'Cancel',
    pendingReview: 'Pending manager review',
    actionFailed: "Couldn't complete the action. Please try again.",
    notAllowed: "This space doesn't allow that.",
    contentRejected: "This text can't be posted. Please change it.",
    love: 'Love this post',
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
    searchMembers: 'Cari anggota',
    clearSearch: 'Hapus pencarian',
    noMembersFound: 'Tidak ada anggota bernama "{query}".',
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
    aboutPartnership: 'Komunitas memberi aplikasi ini akses ke space-nya lewat Riung Open API. Saat kamu bergabung, memposting, menyukai, atau membalas di sini, itu tampil di space atas namamu di Riung. Anggota yang menyembunyikan diri dari direktori tidak ditampilkan. Alamat email dan nomor telepon tidak pernah dibagikan.',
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
    close: 'Tutup',
    about: 'Tentang',
    upcoming: 'Akan datang',
    live: 'Berlangsung',
    ended: 'Selesai',
    online: 'Daring',
    inPerson: 'Tatap muka',
    hybrid: 'Hibrida',
    noDescription: 'Belum ada deskripsi.',
    join: 'Gabung space',
    notJoinedJoinHere: 'Gabung memakai email yang kamu pakai di aplikasi ini untuk melihat kegiatan, pengumuman, dan diskusi.',
    joinNoAccount: 'Belum ada akun Riung dengan emailmu. Buat akun di Riung, lalu kembali.',
    joinNotOpen: 'Space ini menerima anggota baru lewat Riung.',
    joinFirst: 'Gabung dulu ke space ini.',
    newPost: 'Diskusi baru',
    composerHint: 'Apa yang baru?',
    postAction: 'Posting',
    reply: 'Balas',
    replyHint: 'Tulis balasan…',
    replyingTo: 'Membalas {name}',
    noReplies: 'Belum ada balasan.',
    cancel: 'Batal',
    pendingReview: 'Menunggu persetujuan pengelola',
    actionFailed: 'Tindakan belum berhasil. Silakan coba lagi.',
    notAllowed: 'Space ini tidak mengizinkannya.',
    contentRejected: 'Teks ini tidak bisa diposting. Ubah dulu, ya.',
    love: 'Sukai postingan ini',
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

  /// The hint of the search field above the member list.
  final String searchMembers;
  final String clearSearch;

  /// `{query}` is the text searched for.
  final String noMembersFound;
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

  /// Tooltip of the X that closes the space screen.
  final String close;

  /// Heading over the text of an event.
  final String about;

  /// An event that has not started.
  final String upcoming;

  /// An event that runs now.
  final String live;

  /// An event that is over.
  final String ended;

  /// Format of an event.
  final String online;

  /// Format of an event.
  final String inPerson;

  /// Format of an event.
  final String hybrid;

  /// Shown for an event without a text.
  final String noDescription;

  /// Button that joins the space from your app.
  final String join;

  /// Under [notJoinedTitle] when the user can join from your app.
  final String notJoinedJoinHere;
  final String joinNoAccount;
  final String joinNotOpen;
  final String joinFirst;

  /// Title of the sheet that writes a post.
  final String newPost;
  final String composerHint;

  /// Button that publishes a post.
  final String postAction;
  final String reply;
  final String replyHint;

  /// Above the text of a reply. `{name}` is the author replied to.
  final String replyingTo;
  final String noReplies;
  final String cancel;
  final String pendingReview;
  final String actionFailed;
  final String notAllowed;
  final String contentRejected;

  /// Label of the reaction button, for screen readers.
  final String love;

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
    String? searchMembers,
    String? clearSearch,
    String? noMembersFound,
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
    String? close,
    String? about,
    String? upcoming,
    String? live,
    String? ended,
    String? online,
    String? inPerson,
    String? hybrid,
    String? noDescription,
    String? join,
    String? notJoinedJoinHere,
    String? joinNoAccount,
    String? joinNotOpen,
    String? joinFirst,
    String? newPost,
    String? composerHint,
    String? postAction,
    String? reply,
    String? replyHint,
    String? replyingTo,
    String? noReplies,
    String? cancel,
    String? pendingReview,
    String? actionFailed,
    String? notAllowed,
    String? contentRejected,
    String? love,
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
    searchMembers: searchMembers ?? this.searchMembers,
    clearSearch: clearSearch ?? this.clearSearch,
    noMembersFound: noMembersFound ?? this.noMembersFound,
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
    close: close ?? this.close,
    about: about ?? this.about,
    upcoming: upcoming ?? this.upcoming,
    live: live ?? this.live,
    ended: ended ?? this.ended,
    online: online ?? this.online,
    inPerson: inPerson ?? this.inPerson,
    hybrid: hybrid ?? this.hybrid,
    noDescription: noDescription ?? this.noDescription,
    join: join ?? this.join,
    notJoinedJoinHere: notJoinedJoinHere ?? this.notJoinedJoinHere,
    joinNoAccount: joinNoAccount ?? this.joinNoAccount,
    joinNotOpen: joinNotOpen ?? this.joinNotOpen,
    joinFirst: joinFirst ?? this.joinFirst,
    newPost: newPost ?? this.newPost,
    composerHint: composerHint ?? this.composerHint,
    postAction: postAction ?? this.postAction,
    reply: reply ?? this.reply,
    replyHint: replyHint ?? this.replyHint,
    replyingTo: replyingTo ?? this.replyingTo,
    noReplies: noReplies ?? this.noReplies,
    cancel: cancel ?? this.cancel,
    pendingReview: pendingReview ?? this.pendingReview,
    actionFailed: actionFailed ?? this.actionFailed,
    notAllowed: notAllowed ?? this.notAllowed,
    contentRejected: contentRejected ?? this.contentRejected,
    love: love ?? this.love,
    months: months ?? this.months,
  );
}
