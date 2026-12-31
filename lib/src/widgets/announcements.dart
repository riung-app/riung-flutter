import 'package:flutter/material.dart';

import '../client.dart';
import '../markdown.dart';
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
  pushScreen(
    context,
    RiungAnnouncementDetail(
      client: client,
      announcementId: announcement.id,
      strings: strings,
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            CalendarTile(
              date: announcement.publishedAt ?? announcement.updatedAt,
              strings: strings,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (announcement.pinned) ...[
                    Badge(
                      label: Text(strings.pinned),
                      backgroundColor: scheme.tertiary.withValues(alpha: .1),
                      textColor: scheme.tertiary,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    const SizedBox(height: 6),
                  ],
                  Text(
                    announcement.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // One line keeps the list easy to scan; the announcement
                  // screen shows the whole text.
                  Text(
                    markdownToPlain(announcement.body)
                        .replaceAll(RegExp(r'\s+'), ' '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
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
      strings: s,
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
      strings: s,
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
                  s,
                  announcement.publishedAt ?? announcement.updatedAt,
                ),
                if (announcement.pinned) s.pinned,
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            MarkdownText(announcement.body, style: theme.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
