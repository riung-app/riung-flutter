import 'package:flutter/material.dart';

import '../client.dart';
import '../models.dart';
import '../strings.dart';
import 'announcements.dart';
import 'common.dart';
import 'events.dart';
import 'members.dart';

/// The space: cover, logo, name, summary and place, then upcoming events,
/// announcements and members, each with a "see all" into its list.
class RiungSpaceDetail extends StatefulWidget {
  const RiungSpaceDetail({
    super.key,
    required this.client,
    this.showMembers = true,
    this.onEventTap,
    this.onAnnouncementTap,
    this.strings,
    this.showAppBar = true,
  });

  final RiungClient client;

  /// Set to false to leave the member section out.
  final bool showMembers;

  /// Called in place of opening [RiungEventDetail].
  final ValueChanged<RiungEvent>? onEventTap;

  /// Called in place of opening [RiungAnnouncementDetail].
  final ValueChanged<RiungAnnouncement>? onAnnouncementTap;

  /// Texts to show in place of the built-in Indonesian or English.
  final RiungStrings? strings;

  /// Set to false to embed the screen under your own app bar.
  final bool showAppBar;

  @override
  State<RiungSpaceDetail> createState() => _RiungSpaceDetailState();
}

class _RiungSpaceDetailState extends State<RiungSpaceDetail> {
  late Future<RiungSpace> _space = widget.client.getSpace();

  // Raised by a reload, so the sections load again too.
  int _generation = 0;

  Future<void> _reload() {
    setState(() {
      _generation++;
      _space = widget.client.getSpace();
    });
    return _space.then<void>((_) {}, onError: (_) {});
  }

  // ponytail: looks at the newest 100 occurrences only, because the contract
  // has no "upcoming" filter. Add one to the API when a space plans more ahead.
  Future<List<RiungEvent>> _upcomingEvents() async {
    final page = await widget.client.listEvents(limit: 100);
    final now = DateTime.now();
    final upcoming = page.items.where((e) => e.endsAt.isAfter(now)).toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return upcoming.take(3).toList();
  }

  void _push(Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final s = widget.strings ?? RiungStrings.of(context);
    return FutureBuilder<RiungSpace>(
      future: _space,
      builder: (context, snapshot) {
        final space = snapshot.hasError ? null : snapshot.data;
        return RiungScreen(
          title: space?.name ?? '',
          showAppBar: widget.showAppBar,
          child: space != null
              ? RefreshIndicator(onRefresh: _reload, child: _content(space, s))
              : snapshot.connectionState != ConnectionState.done
              ? spinner
              : StateView(
                  message: errorText(s, snapshot.error),
                  retryLabel: s.retry,
                  onRetry: _reload,
                ),
        );
      },
    );
  }

  Widget _content(RiungSpace space, RiungStrings s) {
    final theme = Theme.of(context);
    final client = widget.client;
    final place = [?space.city, ?space.region].join(', ');
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (space.coverImageUrl case final url?)
          CoverImage(url: url, label: '${s.cover} ${space.name}'),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            spacing: 16,
            children: [
              SizedBox.square(
                dimension: 64,
                child: space.logoUrl == null
                    ? CircleAvatar(
                        child: ExcludeSemantics(
                          child: Text(initialOf(space.name)),
                        ),
                      )
                    : ClipOval(
                        child: NetImage(
                          url: space.logoUrl!,
                          label: '${s.logo} ${space.name}',
                        ),
                      ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(space.name, style: theme.textTheme.headlineSmall),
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
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(summary, style: theme.textTheme.bodyLarge),
          ),
        _Section<RiungEvent>(
          key: ValueKey('events$_generation'),
          title: s.upcomingEvents,
          emptyText: s.noUpcomingEvents,
          strings: s,
          load: _upcomingEvents,
          onSeeAll: () => _push(
            RiungEventList(
              client: client,
              onEventTap: widget.onEventTap,
              strings: widget.strings,
            ),
          ),
          itemBuilder: (context, event) => EventTile(
            event: event,
            strings: s,
            onTap: () => openEvent(
              context,
              client,
              event,
              widget.strings,
              widget.onEventTap,
            ),
          ),
        ),
        _Section<RiungAnnouncement>(
          key: ValueKey('announcements$_generation'),
          title: s.announcements,
          emptyText: s.noAnnouncements,
          strings: s,
          load: () async => (await client.listAnnouncements(limit: 3)).items,
          onSeeAll: () => _push(
            RiungAnnouncementList(
              client: client,
              onAnnouncementTap: widget.onAnnouncementTap,
              strings: widget.strings,
            ),
          ),
          itemBuilder: (context, announcement) => AnnouncementTile(
            announcement: announcement,
            strings: s,
            onTap: () => openAnnouncement(
              context,
              client,
              announcement,
              widget.strings,
              widget.onAnnouncementTap,
            ),
          ),
        ),
        if (widget.showMembers)
          _Section<RiungMember>(
            key: ValueKey('members$_generation'),
            title: s.members,
            emptyText: s.noMembers,
            strings: s,
            load: () async => (await client.listMembers(limit: 5)).items,
            onSeeAll: () =>
                _push(RiungMemberList(client: client, strings: widget.strings)),
            itemBuilder: (context, member) =>
                MemberTile(member: member, strings: s),
          ),
      ],
    );
  }
}

class _Section<T> extends StatelessWidget {
  const _Section({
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
