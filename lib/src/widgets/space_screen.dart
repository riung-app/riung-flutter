import 'package:flutter/material.dart';

import '../client.dart';
import '../models.dart';
import '../strings.dart';
import 'about.dart';
import 'announcements.dart';
import 'common.dart';
import 'events.dart';
import 'members.dart';
import 'posts.dart';
import 'space_parts.dart';

/// Where [RiungSpaceScreen] puts its menu.
enum RiungNavigation {
  /// A navigation bar at the bottom. The default.
  bottom,

  /// A row of chips under the header. For an app that already has its own
  /// bottom navigation, so the user never sees two.
  top,
}

/// The whole space behind one menu: Home, Events, Announcements and Members.
/// The header carries the Riung logo, which opens the "What is Riung?" sheet.
///
/// Every list loads page by page, so a space with a great many rows stays
/// light.
class RiungSpaceScreen extends StatefulWidget {
  const RiungSpaceScreen({
    super.key,
    required this.client,
    this.showMembers = true,
    this.membersOnly = true,
    this.navigation = RiungNavigation.bottom,
    this.onEventTap,
    this.onAnnouncementTap,
    this.onPostTap,
    this.onOpenLink,
    this.onSignIn,
    this.strings,
  });

  final RiungClient client;

  /// Set to false to leave the Members tab out.
  final bool showMembers;

  /// What a user who is not a member of the space sees.
  ///
  /// True, the default: the identity of the space and an invitation to join
  /// on Riung; the tabs are not loaded. False: everything, with the
  /// invitation on Home.
  ///
  /// This only decides what the screen shows. It protects nothing: your
  /// backend serves the other routes to every signed-in user. The check
  /// needs `GET /membership` on your backend; without it, or when the check
  /// fails, everything is shown.
  final bool membersOnly;

  final RiungNavigation navigation;

  /// Called in place of opening [RiungEventDetail].
  final ValueChanged<RiungEvent>? onEventTap;

  /// Called in place of opening [RiungAnnouncementDetail].
  final ValueChanged<RiungAnnouncement>? onAnnouncementTap;

  /// Called in place of opening [RiungPostDetail].
  final ValueChanged<RiungPost>? onPostTap;

  /// Opens a `https://riung.app/...` address for "Open in Riung", in your
  /// app's own way. See [RiungActions.onOpenLink].
  final ValueChanged<Uri>? onOpenLink;

  /// Opens the sign-in of your app when your backend answers 401. See
  /// [RiungActions.onSignIn].
  final VoidCallback? onSignIn;

  /// [RiungStrings.en] or [RiungStrings.id] to fix the language, or your own
  /// texts. Left out, the language follows the locale of your app.
  final RiungStrings? strings;

  @override
  State<RiungSpaceScreen> createState() => _RiungSpaceScreenState();
}

class _RiungSpaceScreenState extends State<RiungSpaceScreen> {
  static const _eventsTab = 1;

  RiungSpace? _space;

  // Null while unknown: not asked yet, the backend has no such route, or the
  // check failed. Unknown never locks the user out.
  bool? _member;

  // The backend said the feed is open but cannot serve the posts: an older
  // proxy without the route, or a key without the scope. Home then shows
  // upcoming events.
  bool _feedUnavailable = false;
  Object? _error;
  bool _loading = true;

  // Raised when the space loads again, so the blocks of Home load again too.
  int _generation = 0;
  int _tab = 0;

  // A tab is built on its first visit and then kept, with its scroll position.
  final _visited = {0};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // One check per load of the screen, never per tab.
    final membership = widget.client.getMembership().then<bool?>(
      (answer) => answer.member,
      // A failed check keeps the last answer.
      onError: (_) => _member,
    );
    try {
      final space = await widget.client.getSpace();
      final member = await membership;
      if (!mounted) return;
      setState(() {
        _space = space;
        _member = member;
        _error = null;
        _loading = false;
        _generation++;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
      // What is on screen stays; a failed refresh only says so.
      if (_space != null) {
        final s = widget.strings ?? RiungStrings.of(context);
        ScaffoldMessenger.maybeOf(context)
            ?.showSnackBar(SnackBar(content: Text(errorText(s, error))));
      }
    }
  }

  void _retry() {
    setState(() => _loading = true);
    _load();
  }

  void _select(int tab) => setState(() {
    _tab = tab;
    _visited.add(tab);
  });

  @override
  Widget build(BuildContext context) {
    final s = widget.strings ?? RiungStrings.of(context);
    final client = widget.client;
    final space = _space;
    final notJoined = _member == false;
    final locked = notJoined && widget.membersOnly;
    final tabs = [
      (
        label: s.home,
        shortLabel: s.home,
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
        body: space != null
            ? _home(space, s, notJoined: notJoined, locked: locked)
            : _loading
            ? spinner
            : ErrorView(error: _error, strings: s, onRetry: _retry),
      ),
      (
        label: s.events,
        shortLabel: s.events,
        icon: Icons.event_outlined,
        selectedIcon: Icons.event,
        body: RiungEventList(
          client: client,
          onEventTap: widget.onEventTap,
          strings: widget.strings,
          showAppBar: false,
        ),
      ),
      (
        label: s.announcements,
        shortLabel: s.navAnnouncements,
        icon: Icons.campaign_outlined,
        selectedIcon: Icons.campaign,
        body: RiungAnnouncementList(
          client: client,
          onAnnouncementTap: widget.onAnnouncementTap,
          strings: widget.strings,
          showAppBar: false,
        ),
      ),
      if (widget.showMembers)
        (
          label: s.members,
          shortLabel: s.members,
          icon: Icons.group_outlined,
          selectedIcon: Icons.group,
          body: RiungMemberList(
            client: client,
            strings: widget.strings,
            showAppBar: false,
          ),
        ),
    ];
    // The Members tab can be taken away while it is open.
    // A user who has not joined stays on Home, without a menu.
    final tab = !locked && _tab < tabs.length ? _tab : 0;
    final onTop = widget.navigation == RiungNavigation.top;

    final stack = IndexedStack(
      index: tab,
      children: [
        for (final (index, item) in tabs.indexed)
          _visited.contains(index) || index == tab
              ? item.body
              : const SizedBox.shrink(),
      ],
    );

    return SpaceLink(
      url: space?.url,
      child: RiungActions(
        onOpenLink: widget.onOpenLink,
        onSignIn: widget.onSignIn,
        // The system back button goes to Home first, then leaves the screen.
        child: PopScope(
          canPop: tab == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _select(0);
          },
          child: Scaffold(
            appBar: RiungAppBar(title: space?.name ?? '', strings: s),
            body: SafeArea(
              child: contentWidth(
                onTop && !locked
                    ? Column(
                        children: [
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              spacing: 8,
                              children: [
                                for (final (index, item) in tabs.indexed)
                                  ChoiceChip(
                                    label: Text(item.label),
                                    selected: index == tab,
                                    showCheckmark: false,
                                    onSelected: (_) => _select(index),
                                  ),
                              ],
                            ),
                          ),
                          Expanded(child: stack),
                        ],
                      )
                    : stack,
              ),
            ),
            bottomNavigationBar: onTop || locked
                ? null
                : NavigationBar(
                    selectedIndex: tab,
                    onDestinationSelected: _select,
                    destinations: [
                      for (final item in tabs)
                        NavigationDestination(
                          icon: Icon(item.icon),
                          selectedIcon: Icon(item.selectedIcon),
                          label: item.shortLabel,
                          tooltip: item.label,
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Future<RiungPage<RiungPost>> _loadPosts(int limit, int offset) async {
    try {
      return await widget.client.listPosts(limit: limit, offset: offset);
    } on RiungException catch (error) {
      // Sign-in and "try again later" are for the user to act on. Anything
      // else on the first page means this backend has no feed to give.
      final temporary =
          error is RiungSignInRequiredException ||
          error is RiungUnavailableException;
      if (offset == 0 && !temporary && mounted) {
        setState(() => _feedUnavailable = true);
      }
      rethrow;
    }
  }

  // Home is the identity of the space, then one main block: the feed when
  // the space shows it to the public, upcoming events otherwise.
  Widget _home(
    RiungSpace space,
    RiungStrings s, {
    required bool notJoined,
    required bool locked,
  }) {
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SpaceHeader(space: space, strings: s, showOpenInRiung: !notJoined),
        if (notJoined)
          _JoinInvitation(strings: s, url: space.url, onCheckAgain: _retry),
      ],
    );

    if (!locked && space.feedOpen && !_feedUnavailable) {
      return PagedList<RiungPost>(
        // Pulling down also reads the space again; the posts come back with
        // fresh image links.
        onRefresh: _load,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
              child: Semantics(
                header: true,
                child: Text(
                  s.posts,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          ],
        ),
        load: _loadPosts,
        emptyText: s.noPosts,
        strings: s,
        itemBuilder: (context, post) => PostTile(
          post: post,
          strings: s,
          onTap: () => openPost(
            context,
            widget.client,
            post,
            widget.strings,
            widget.onPostTap,
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          header,
          if (!locked)
            Section<RiungEvent>(
              key: ValueKey(_generation),
              title: s.upcomingEvents,
              emptyText: s.noUpcomingEvents,
              strings: s,
              load: () => upcomingEvents(widget.client, 5),
              onSeeAll: () => _select(_eventsTab),
              itemBuilder: (context, event) => EventTile(
                event: event,
                strings: s,
                onTap: () => openEvent(
                  context,
                  widget.client,
                  event,
                  widget.strings,
                  widget.onEventTap,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Shown to a user who is not a member of the space: what to do, and the way
/// into Riung.
class _JoinInvitation extends StatelessWidget {
  const _JoinInvitation({
    required this.strings,
    required this.url,
    required this.onCheckAgain,
  });

  final RiungStrings strings;
  final String? url;
  final VoidCallback onCheckAgain;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: softFill(theme.colorScheme),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Semantics(
                header: true,
                child: Text(
                  strings.notJoinedTitle,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text(
                strings.notJoined,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              OpenInRiung(strings: strings, uri: riungLink(url)),
              TextButton(
                onPressed: onCheckAgain,
                child: Text(strings.checkAgain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
