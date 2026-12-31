import 'package:flutter/material.dart';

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
  Widget build(BuildContext context) => ListTile(
    title: Text(
      event.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: event.canceled
          ? const TextStyle(decoration: TextDecoration.lineThrough)
          : null,
    ),
    // The mark sits under the time, so a long title keeps its width.
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(formatEventTime(strings, event)),
        if (event.canceled) Pill(strings.canceled, error: true),
      ],
    ),
    onTap: onTap,
  );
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

/// One event, with its time in the device's local time.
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
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? RiungStrings.of(context);
    final text = Theme.of(context).textTheme;
    return RiungScreen(
      title: s.event,
      strings: s,
      showAppBar: showAppBar,
      child: Loader<RiungEvent>(
        key: ValueKey(eventId),
        load: () => client.getEvent(eventId),
        strings: s,
        builder: (context, event) => ListView(
          children: [
            if (event.coverImageUrl case final url?)
              CoverImage(url: url, label: '${s.cover} ${event.title}'),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Text(event.title, style: text.headlineSmall),
                  if (event.canceled) Pill(s.canceled, error: true),
                  Row(
                    spacing: 8,
                    children: [
                      const ExcludeSemantics(
                        child: Icon(Icons.schedule_outlined, size: 20),
                      ),
                      Expanded(child: Text(formatEventTime(s, event))),
                    ],
                  ),
                  if (event.summary case final summary?)
                    Text(summary, style: text.bodyLarge),
                  if (event.description case final description?)
                    MarkdownText(description, style: text.bodyMedium),
                  OpenInRiung(strings: s, uri: riungLink(event.url)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
