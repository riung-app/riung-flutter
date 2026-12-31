// Parts shared by RiungSpaceScreen and RiungSpaceDetail. Not exported.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../client.dart';
import '../models.dart';
import '../strings.dart';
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
  const SpaceHeader({super.key, required this.space, required this.strings});

  final RiungSpace space;
  final RiungStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final place = [?space.city, ?space.region].join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            // Full width, and tall enough to run under the status bar. A
            // space without a cover gets art in the colors of the Riung logo.
            LayoutBuilder(
              builder: (context, box) => SizedBox(
                // Not taller than a phone shows it, on a wide screen.
                height: math.min(box.maxWidth / 1.7, 280),
                width: double.infinity,
                child: switch (space.coverImageUrl) {
                  final url? => NetImage(
                    url: url,
                    label: '${strings.cover} ${space.name}',
                  ),
                  null => const CustomPaint(painter: CoverArt()),
                },
              ),
            ),
            // The logo hangs half over the end of the cover.
            Positioned(
              left: 20,
              bottom: -36,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: scheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(23),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: SizedBox.square(
                      dimension: 72,
                      child: switch (space.logoUrl) {
                        final url? => NetImage(
                          url: url,
                          label: '${strings.logo} ${space.name}',
                        ),
                        null => ColoredBox(
                          color: Color.alphaBlend(
                            scheme.tertiary.withValues(alpha: .16),
                            scheme.surface,
                          ),
                          child: Center(
                            child: ExcludeSemantics(
                              child: Text(
                                initialOf(space.name),
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: scheme.tertiary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        Padding(
          // The way to Riung is the sheet behind the Riung logo, not here.
          padding: const EdgeInsets.fromLTRB(20, 48, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                space.name,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (place.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  spacing: 6,
                  children: [
                    RiungIcon(
                      HugeIcons.strokeRoundedLocation01,
                      size: 16,
                      color: muted,
                    ),
                    Expanded(
                      child: Text(
                        place,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (space.summary case final summary?) ...[
                const SizedBox(height: 12),
                Text(
                  summary,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: muted,
                    height: 1.55,
                  ),
                ),
              ],
            ],
          ),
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
