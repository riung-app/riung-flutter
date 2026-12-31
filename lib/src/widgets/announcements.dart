import 'package:flutter/material.dart';

import '../client.dart';
import '../models.dart';
import '../strings.dart';
import 'common.dart';

/// Calls [onAnnouncementTap] when given, else opens [RiungAnnouncementDetail].
void openAnnouncement(
  BuildContext context,
  RiungClient client,
  RiungAnnouncement announcement,
  RiungStrings? strings,
  ValueChanged<RiungAnnouncement>? onAnnouncementTap,
) {
  if (onAnnouncementTap != null) return onAnnouncementTap(announcement);
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => RiungAnnouncementDetail(
        client: client,
        announcementId: announcement.id,
        strings: strings,
      ),
    ),
  );
}

class AnnouncementTile extends StatelessWidget {
  const AnnouncementTile({
    super.key,
    required this.announcement,
    required this.strings,
    required this.onTap,
  });

  final RiungAnnouncement announcement;
  final RiungStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(
      announcement.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    ),
    subtitle: Text(
      announcement.body,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    ),
    trailing: announcement.pinned
        ? Icon(Icons.push_pin_outlined, semanticLabel: strings.pinned)
        : null,
    onTap: onTap,
  );
}

/// Every announcement of the space, pinned first.
class RiungAnnouncementList extends StatelessWidget {
  const RiungAnnouncementList({
    super.key,
    required this.client,
    this.onAnnouncementTap,
    this.strings,
    this.showAppBar = true,
  });

  final RiungClient client;

  /// Called in place of opening [RiungAnnouncementDetail].
  final ValueChanged<RiungAnnouncement>? onAnnouncementTap;
  final RiungStrings? strings;

  /// Set to false to embed the list under your own app bar.
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? RiungStrings.of(context);
    return RiungScreen(
      title: s.announcements,
      showAppBar: showAppBar,
      child: PagedList<RiungAnnouncement>(
        load: (limit, offset) =>
            client.listAnnouncements(limit: limit, offset: offset),
        emptyText: s.noAnnouncements,
        strings: s,
        itemBuilder: (context, announcement) => AnnouncementTile(
          announcement: announcement,
          strings: s,
          onTap: () => openAnnouncement(
            context,
            client,
            announcement,
            strings,
            onAnnouncementTap,
          ),
        ),
      ),
    );
  }
}

class RiungAnnouncementDetail extends StatelessWidget {
  const RiungAnnouncementDetail({
    super.key,
    required this.client,
    required this.announcementId,
    this.strings,
    this.showAppBar = true,
  });

  final RiungClient client;
  final String announcementId;
  final RiungStrings? strings;
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? RiungStrings.of(context);
    final theme = Theme.of(context);
    return RiungScreen(
      title: s.announcement,
      showAppBar: showAppBar,
      child: Loader<RiungAnnouncement>(
        key: ValueKey(announcementId),
        load: () => client.getAnnouncement(announcementId),
        strings: s,
        builder: (context, announcement) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(announcement.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              [
                formatDate(
                  context,
                  announcement.publishedAt ?? announcement.updatedAt,
                ),
                if (announcement.pinned) s.pinned,
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text(announcement.body, style: theme.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
