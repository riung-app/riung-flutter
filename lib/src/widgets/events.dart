import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../client.dart';
import '../markdown.dart';
import '../models.dart';
import '../strings.dart';
import 'about.dart';
import 'common.dart';

/// Calls [onEventTap] when given, else opens [RiungEventDetail].
void openEvent(
  BuildContext context,
  RiungClient client,
  RiungEvent event,
  RiungStrings? strings,
  ValueChanged<RiungEvent>? onEventTap,
) {
  if (onEventTap != null) return onEventTap(event);
  pushScreen(
    context,
    RiungEventDetail(client: client, eventId: event.id, strings: strings),
  );
}

class EventTile extends StatelessWidget {
  const EventTile({
    super.key,
    required this.event,
    required this.strings,
    required this.onTap,
  });

  final RiungEvent event;
  final RiungStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final start = event.startsAt.toLocal();
    final fact = theme.textTheme.bodySmall?.copyWith(color: muted);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The date reads up the side of the row; the facts say it too.
              ExcludeSemantics(
                child: RotatedBox(
                  quarterTurns: 3,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${start.day} ${strings.months[start.month - 1]}',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        letterSpacing: .3,
                        color: muted,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      event.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 19,
                        height: 1.25,
                        letterSpacing: -.2,
                        color: scheme.onSurface,
                        decoration: event.canceled
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    if (event.summary case final summary?) ...[
                      const SizedBox(height: 4),
                      Text(
                        summary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: muted,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(formatEventTime(strings, event), style: fact),
                        if (event.canceled)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 6,
                            children: [
                              DecoratedBox(
                                decoration: ShapeDecoration(
                                  color: scheme.error,
                                  shape: const CircleBorder(),
                                ),
                                child: const SizedBox.square(dimension: 6),
                              ),
                              Text(
                                strings.canceled,
                                style: fact?.copyWith(color: scheme.error),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (event.coverImageUrl case final url?) ...[
                const SizedBox(width: 14),
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox.square(
                      dimension: 76,
                      child: NetImage(url: url, label: event.title),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Every event of the space, newest first. A canceled event stays in the
/// list, marked.
class RiungEventList extends StatelessWidget {
  const RiungEventList({
    super.key,
    required this.client,
    this.onEventTap,
    this.strings,
    this.showAppBar = true,
  });

  final RiungClient client;

  /// Called in place of opening [RiungEventDetail].
  final ValueChanged<RiungEvent>? onEventTap;
  final RiungStrings? strings;

  /// Set to false to embed the list under your own app bar.
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? RiungStrings.of(context);
    return RiungScreen(
      title: s.events,
      strings: s,
      showAppBar: showAppBar,
      child: PagedList<RiungEvent>(
        load: (limit, offset) =>
            client.listEvents(limit: limit, offset: offset),
        emptyText: s.noEvents,
        strings: s,
        itemBuilder: (context, event) => EventTile(
          event: event,
          strings: s,
          onTap: () => openEvent(context, client, event, strings, onEventTap),
        ),
      ),
    );
  }
}

/// One event, laid out like an event in the Riung app: a floating back
/// button, the cover, status and format, the title, the date, and the text
/// under "About". Times are in the local time of the device.
class RiungEventDetail extends StatelessWidget {
  const RiungEventDetail({
    super.key,
    required this.client,
    required this.eventId,
    this.strings,
    this.showAppBar = true,
  });

  final RiungClient client;
  final String eventId;
  final RiungStrings? strings;

  /// False when the host app draws its own header: the floating back button
  /// and Riung logo are left out.
  final bool showAppBar;

  @override
  Widget build(BuildContext context) => RiungTheme(
    child: Builder(
      builder: (context) {
        final s = strings ?? RiungStrings.of(context);
        final top = MediaQuery.paddingOf(context).top;
        final canPop = ModalRoute.of(context)?.canPop ?? false;
        return Scaffold(
          body: Stack(
            children: [
              contentWidth(
                Loader<RiungEvent>(
                  key: ValueKey(eventId),
                  load: () => client.getEvent(eventId),
                  strings: s,
                  builder: (context, event) => ListView(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      // Room for the floating back button and logo.
                      top + (showAppBar ? 60 : 16),
                      16,
                      32 + MediaQuery.paddingOf(context).bottom,
                    ),
                    children: [_EventBody(event: event, strings: s)],
                  ),
                ),
              ),
              if (showAppBar)
                Positioned(
                  top: top + 8,
                  left: 16,
                  right: 16,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (canPop)
                        Glass(
                          child: SizedBox.square(
                            dimension: 44,
                            child: IconButton(
                              tooltip: s.back,
                              icon: const RiungIcon(
                                HugeIcons.strokeRoundedArrowLeft02,
                                size: 20,
                              ),
                              onPressed: () => Navigator.of(context).maybePop(),
                            ),
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      Glass(child: RiungLogoButton(strings: s)),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}

class _EventBody extends StatelessWidget {
  const _EventBody({required this.event, required this.strings});

  final RiungEvent event;
  final RiungStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final now = DateTime.now();
    final live =
        !event.canceled &&
        !now.isBefore(event.startsAt) &&
        now.isBefore(event.endsAt);
    final status = event.canceled
        ? s.canceled
        : live
        ? s.live
        : now.isBefore(event.startsAt)
        ? s.upcoming
        : s.ended;
    final alert = live || event.canceled;
    // Null for a format this version does not know.
    final format = switch (event.locationType) {
      'online' => s.online,
      'offline' => s.inPerson,
      'hybrid' => s.hybrid,
      _ => null,
    };
    final about = (event.description ?? event.summary)?.trim() ?? '';
    final sameDay = DateUtils.isSameDay(
      event.startsAt.toLocal(),
      event.endsAt.toLocal(),
    );
    final label = theme.textTheme.bodySmall?.copyWith(
      color: alert ? scheme.error : muted,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.2,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Square, as in the Riung app; not wider than a phone shows it.
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: switch (event.coverImageUrl) {
                  final url? => NetImage(
                    url: url,
                    label: '${s.cover} ${event.title}',
                  ),
                  null => const CustomPaint(painter: CoverArt()),
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (live) ...[
                  DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: const CircleBorder(),
                      color: scheme.error,
                    ),
                    child: const SizedBox.square(dimension: 6),
                  ),
                  const SizedBox(width: 6),
                ],
                Text(status.toUpperCase(), style: label),
              ],
            ),
            if (format != null) Pill(format),
          ],
        ),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(
            event.title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            CalendarTile(
              date: event.startsAt,
              strings: s,
              size: 44,
              year: false,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sameDay
                        ? formatDate(s, event.startsAt)
                        : '${formatDate(s, event.startsAt)} – '
                              '${formatDate(s, event.endsAt)}',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    formatEventHours(event),
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          s.about,
          style: theme.textTheme.bodySmall?.copyWith(
            color: muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        const Divider(height: 1),
        const SizedBox(height: 12),
        if (about.isEmpty)
          Text(
            s.noDescription,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: muted,
              height: 1.55,
            ),
          )
        else
          MarkdownText(
            about,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
          ),
      ],
    );
  }
}
