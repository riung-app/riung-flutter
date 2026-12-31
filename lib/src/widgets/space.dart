import 'package:flutter/material.dart';

import '../client.dart';
import '../models.dart';
import '../strings.dart';
import 'announcements.dart';
import 'common.dart';
import 'events.dart';
import 'members.dart';
import 'space_screen.dart';
import 'space_parts.dart';

/// The space on one scrolling page: cover, logo, name, summary and place,
/// then upcoming events, announcements and members, each with a "see all"
/// into its list.
///
/// Prefer [RiungSpaceScreen], which puts the same content behind a bottom
/// navigation bar.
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

  @override
  Widget build(BuildContext context) {
    final s = widget.strings ?? RiungStrings.of(context);
    return FutureBuilder<RiungSpace>(
      future: _space,
      builder: (context, snapshot) {
        final space = snapshot.hasError ? null : snapshot.data;
        return SpaceLink(
          url: space?.url,
          child: RiungScreen(
            title: space?.name ?? '',
            strings: s,
            showAppBar: widget.showAppBar,
            child: space != null
                ? RefreshIndicator(
                    onRefresh: _reload,
                    // Built under the SpaceLink, so screens opened from here
                    // keep the link of the space.
                    child: Builder(
                      builder: (context) => _content(context, space, s),
                    ),
                  )
                : snapshot.connectionState != ConnectionState.done
                ? spinner
                : ErrorView(
                    error: snapshot.error,
                    strings: s,
                    onRetry: _reload,
                  ),
          ),
        );
      },
    );
  }

  Widget _content(BuildContext context, RiungSpace space, RiungStrings s) {
    final client = widget.client;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        SpaceHeader(space: space, strings: s),
        Section<RiungEvent>(
          key: ValueKey('events$_generation'),
          title: s.upcomingEvents,
          emptyText: s.noUpcomingEvents,
          strings: s,
          load: () => upcomingEvents(client, 3),
          onSeeAll: () => pushScreen(
            context,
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
        Section<RiungAnnouncement>(
          key: ValueKey('announcements$_generation'),
          title: s.announcements,
          emptyText: s.noAnnouncements,
          strings: s,
          load: () async => (await client.listAnnouncements(limit: 3)).items,
          onSeeAll: () => pushScreen(
            context,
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
          Section<RiungMember>(
            key: ValueKey('members$_generation'),
            title: s.members,
            emptyText: s.noMembers,
            strings: s,
            load: () async => (await client.listMembers(limit: 5)).items,
            onSeeAll: () => pushScreen(
              context,
              RiungMemberList(client: client, strings: widget.strings),
            ),
            itemBuilder: (context, member) =>
                MemberTile(member: member, strings: s),
          ),
      ],
    );
  }
}
