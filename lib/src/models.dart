// Data shapes of the Riung Open API (`open.yaml`). Field names in JSON are
// snake_case. All dates are UTC.

DateTime _date(Object? value) => DateTime.parse(value as String).toUtc();

DateTime? _dateOrNull(Object? value) => value == null ? null : _date(value);

/// One page of a list.
class RiungPage<T> {
  const RiungPage({
    required this.items,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory RiungPage.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> json) itemFromJson,
  ) => RiungPage(
    items: [
      for (final item in json['items'] as List)
        itemFromJson(item as Map<String, dynamic>),
    ],
    total: json['total'] as int,
    limit: json['limit'] as int,
    offset: json['offset'] as int,
  );

  final List<T> items;

  /// Every item that can be read, across all pages.
  final int total;
  final int limit;
  final int offset;
}

class RiungSpace {
  const RiungSpace({
    required this.id,
    required this.slug,
    required this.name,
    required this.type,
    required this.verificationStatus,
    required this.timezone,
    this.summary,
    this.description,
    this.logoUrl,
    this.coverImageUrl,
    this.city,
    this.region,
    this.countryCode,
    this.feedOpen = false,
    this.url,
  });

  factory RiungSpace.fromJson(Map<String, dynamic> json) => RiungSpace(
    id: json['id'] as String,
    slug: json['slug'] as String,
    name: json['name'] as String,
    summary: json['summary'] as String?,
    description: json['description'] as String?,
    logoUrl: json['logo_url'] as String?,
    coverImageUrl: json['cover_image_url'] as String?,
    type: json['type'] as String,
    verificationStatus: json['verification_status'] as String,
    city: json['city'] as String?,
    region: json['region'] as String?,
    countryCode: json['country_code'] as String?,
    timezone: json['timezone'] as String,
    // Left out by a backend from before the feed: the feed is closed.
    feedOpen: json['feed_open'] as bool? ?? false,
    url: json['url'] as String?,
  );

  final String id;
  final String slug;
  final String name;
  final String? summary;
  final String? description;
  final String? logoUrl;
  final String? coverImageUrl;
  final String type;
  final String verificationStatus;
  final String? city;
  final String? region;
  final String? countryCode;

  /// IANA name, for example `Asia/Jakarta`.
  final String timezone;

  /// Whether the space shows its feed to the public. When false, the post
  /// list is empty.
  final bool feedOpen;

  /// The "Open in Riung" link. Null when the space has no public page, or
  /// when the backend does not send it yet.
  final String? url;
}

/// A member of the space. Personal data: no email address or phone number.
class RiungMember {
  const RiungMember({
    required this.id,
    required this.name,
    required this.roles,
    this.joinedAt,
  });

  factory RiungMember.fromJson(Map<String, dynamic> json) => RiungMember(
    id: json['id'] as String,
    name: json['name'] as String,
    roles: (json['roles'] as List).cast<String>(),
    joinedAt: _dateOrNull(json['joined_at']),
  );

  /// Membership ID, stable per member and space.
  final String id;
  final String name;

  /// Names of the member's current roles.
  final List<String> roles;
  final DateTime? joinedAt;
}

/// Whether the user of your app is a member of the space.
///
/// "Not a member" covers every reason alike: no Riung account, an account
/// that has not joined, or an email address not yet verified on Riung.
class RiungMembership {
  const RiungMembership({required this.member, this.membership});

  factory RiungMembership.fromJson(Map<String, dynamic> json) =>
      RiungMembership(
        member: json['member'] as bool,
        membership: json['membership'] == null
            ? null
            : RiungMember.fromJson(json['membership'] as Map<String, dynamic>),
      );

  final bool member;

  /// The member, when [member] is true.
  final RiungMember? membership;
}

/// One scheduled occurrence of a space activity.
class RiungEvent {
  const RiungEvent({
    required this.id,
    required this.seriesId,
    required this.title,
    required this.type,
    required this.visibility,
    required this.timezone,
    required this.locationType,
    required this.startsAt,
    required this.endsAt,
    required this.canceled,
    this.summary,
    this.description,
    this.coverImageUrl,
    this.url,
  });

  factory RiungEvent.fromJson(Map<String, dynamic> json) => RiungEvent(
    id: json['id'] as String,
    seriesId: json['series_id'] as String,
    title: json['title'] as String,
    summary: json['summary'] as String?,
    description: json['description'] as String?,
    type: json['type'] as String,
    visibility: json['visibility'] as String,
    timezone: json['timezone'] as String,
    locationType: json['location_type'] as String,
    coverImageUrl: json['cover_image_url'] as String?,
    startsAt: _date(json['starts_at']),
    endsAt: _date(json['ends_at']),
    canceled: json['canceled'] as bool,
    url: json['url'] as String?,
  );

  /// Occurrence ID.
  final String id;

  /// Shared by the occurrences of a recurring activity.
  final String seriesId;
  final String title;
  final String? summary;
  final String? description;
  final String type;

  /// `members` or `public`.
  final String visibility;

  /// IANA name of the time zone the event was planned in.
  final String timezone;
  final String locationType;
  final String? coverImageUrl;
  final DateTime startsAt;
  final DateTime endsAt;
  final bool canceled;

  /// The "Open in Riung" link. Null when the space has no public page, or
  /// when the backend does not send it yet.
  final String? url;
}

/// A public post of the feed of the space.
///
/// There is no account ID, avatar or contact of the author. The replies are
/// read apart: [RiungReply].
class RiungPost {
  const RiungPost({
    required this.id,
    required this.body,
    required this.authorName,
    required this.pinned,
    required this.publishedAt,
    required this.imageUrls,
    required this.reactionCount,
    required this.replyCount,
    this.reacted = false,
    this.category,
    this.url,
  });

  factory RiungPost.fromJson(Map<String, dynamic> json) => RiungPost(
    id: json['id'] as String,
    body: json['body'] as String,
    authorName: json['author_name'] as String,
    category: json['category'] as String?,
    pinned: json['pinned'] as bool,
    publishedAt: _date(json['published_at']),
    imageUrls: [
      for (final image in json['images'] as List)
        (image as Map<String, dynamic>)['url'] as String,
    ],
    reactionCount: json['reaction_count'] as int,
    replyCount: json['reply_count'] as int,
    reacted: json['reacted'] == true,
    url: json['url'] as String?,
  );

  final String id;

  /// Plain text, up to 5000 characters.
  final String body;

  /// Display name only.
  final String authorName;
  final String? category;
  final bool pinned;
  final DateTime publishedAt;

  /// In display order. Each link is signed and stops working about one hour
  /// after the answer. Do not store them; read the post again for fresh ones.
  final List<String> imageUrls;
  final int reactionCount;
  final int replyCount;

  /// Whether the user of your app reacted. Always false when your backend
  /// does not serve the member actions.
  final bool reacted;

  /// The "Open in Riung" link. A post has no page of its own, so this is the
  /// link of the space. Null as for the space.
  final String? url;
}

/// A published reply to a post. Display name of the author only.
class RiungReply {
  const RiungReply({
    required this.id,
    required this.body,
    required this.authorName,
    required this.createdAt,
    this.parentId,
  });

  factory RiungReply.fromJson(Map<String, dynamic> json) => RiungReply(
    id: json['id'] as String,
    parentId: json['parent_id'] as String?,
    body: json['body'] as String,
    authorName: json['author_name'] as String,
    createdAt: _date(json['created_at']),
  );

  final String id;

  /// Set on a reply to another reply.
  final String? parentId;

  /// Plain text.
  final String body;
  final String authorName;
  final DateTime createdAt;
}

/// The answer to a post or reply the user wrote.
class RiungReceipt {
  const RiungReceipt({required this.id, required this.pendingReview});

  factory RiungReceipt.fromJson(Map<String, dynamic> json) => RiungReceipt(
    id: json['id'] as String,
    pendingReview: json['status'] == 'pending_review',
  );

  final String id;

  /// True in a space that reviews first: the item is in no list until a
  /// manager approves it.
  final bool pendingReview;
}

/// A post after the user reacted or took the reaction back.
class RiungReaction {
  const RiungReaction({required this.reacted, required this.reactionCount});

  factory RiungReaction.fromJson(Map<String, dynamic> json) => RiungReaction(
    reacted: json['reacted'] as bool,
    reactionCount: json['reaction_count'] as int,
  );

  final bool reacted;
  final int reactionCount;
}

class RiungAnnouncement {
  const RiungAnnouncement({
    required this.id,
    required this.title,
    required this.body,
    required this.pinned,
    required this.updatedAt,
    this.publishedAt,
    this.url,
  });

  factory RiungAnnouncement.fromJson(Map<String, dynamic> json) =>
      RiungAnnouncement(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        pinned: json['pinned'] as bool,
        publishedAt: _dateOrNull(json['published_at']),
        updatedAt: _date(json['updated_at']),
        url: json['url'] as String?,
      );

  final String id;
  final String title;
  final String body;
  final bool pinned;
  final DateTime? publishedAt;
  final DateTime updatedAt;

  /// The "Open in Riung" link. An announcement has no page of its own, so
  /// this is the link of the space. Null as for the space.
  final String? url;
}
