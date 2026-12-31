// Parts shared by RiungSpaceScreen and RiungSpaceDetail. Not exported.
import 'package:flutter/material.dart';

import '../client.dart';
import '../models.dart';
import '../strings.dart';
import 'about.dart';
import 'common.dart';

/// The next [count] events that have not ended, soonest first.
///
/// ponytail: looks at the newest 100 occurrences only, because the contract
/// has no "upcoming" filter. Add one to the API when a space plans more ahead.
Future<List<RiungEvent>> upcomingEvents(RiungClient client, int count) async {
  final page = await client.listEvents(limit: 100);
  final now = DateTime.now();
  final upcoming = page.items.where((e) => e.endsAt.isAfter(now)).toList()
    ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  return upcoming.take(count).toList();
}

/// Cover, logo, name, place and summary of the space.
class SpaceHeader extends StatelessWidget {
  const SpaceHeader({
    super.key,
    required this.space,
    required this.strings,
    this.showOpenInRiung = true,
  });

  final RiungSpace space;
  final RiungStrings strings;
  final bool showOpenInRiung;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final place = [?space.city, ?space.region].join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (space.coverImageUrl case final url?)
          CoverImage(url: url, label: '${strings.cover} ${space.name}'),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            spacing: 16,
            children: [
              if (space.logoUrl case final url?)
                SizedBox.square(
                  dimension: 64,
                  child: ClipOval(
                    child: NetImage(
                      url: url,
                      label: '${strings.logo} ${space.name}',
                    ),
                  ),
                )
              else
                InitialAvatar(space.name, size: 64),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      space.name,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineSmall,
                    ),
                    if (place.isNotEmpty)
                      Text(
                        place,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (space.summary case final summary?)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(summary, style: theme.textTheme.bodyLarge),
          ),
        if (showOpenInRiung)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OpenInRiung(strings: strings, uri: riungLink(space.url)),
          ),
      ],
    );
  }
}

/// A titled block with "see all": loading, empty, error with retry, or rows.
class Section<T> extends StatelessWidget {
  const Section({
    super.key,
    required this.title,
    required this.emptyText,
    required this.strings,
    required this.load,
    required this.onSeeAll,
    required this.itemBuilder,
  });

  final String title;
  final String emptyText;
  final RiungStrings strings;
  final Future<List<T>> Function() load;
  final VoidCallback onSeeAll;
  final Widget Function(BuildContext context, T item) itemBuilder;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 4, 0),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            TextButton(
              onPressed: onSeeAll,
              child: Text(
                strings.seeAll,
                semanticsLabel: '${strings.seeAll}: $title',
              ),
            ),
          ],
        ),
      ),
      Loader<List<T>>(
        load: load,
        strings: strings,
        builder: (context, items) => items.isEmpty
            ? StateView(message: emptyText)
            : Column(
                children: [
                  for (final item in items) itemBuilder(context, item),
                ],
              ),
      ),
    ],
  );
}
