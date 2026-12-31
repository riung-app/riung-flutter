import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../client.dart';
import '../models.dart';
import '../strings.dart';
import 'about.dart';
import 'announcements.dart';
import 'common.dart';
import 'compose.dart';
import 'dock.dart';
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
    this.memberActions = false,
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

  /// Lets the user act in the space without leaving your app: join it, write
  /// a post, react and reply.
  ///
  /// Set it only when your backend serves the member actions
  /// (`riung.WithMemberActions()` in riung-go, with a key that has the
  /// `posts:write` and `members:join` scopes). What the user does appears in
  /// Riung under their own name. Off, the default: the screen only reads,
  /// and joining happens on Riung.
  final bool memberActions;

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

  // Name of the user in the space, for the composer.
  String? _memberName;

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
      (answer) {
        _memberName = answer.membership?.name;
        return answer.member;
      },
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
        // A reload asks for the feed again: the key may have its scope now.
        _feedUnavailable = false;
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
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(errorText(s, error)),
            // Above the floating menu, not on it.
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.fromLTRB(16, 0, 16, RiungDock.space(context)),
          ),
        );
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
  Widget build(BuildContext context) =>
      RiungTheme(child: Builder(builder: _build));

  Widget _build(BuildContext context) {
    final s = widget.strings ?? RiungStrings.of(context);
    final client = widget.client;
    final space = _space;
    final notJoined = _member == false;
    final locked = notJoined && widget.membersOnly;
    final tabs = [
      (
        label: s.home,
        shortLabel: s.home,
        icon: HugeIcons.strokeRoundedDashboardSquare01,
        body: space != null
            ? _home(space, s, notJoined: notJoined, locked: locked)
            : _loading
            ? spinner
            : ErrorView(error: _error, strings: s, onRetry: _retry),
      ),
      (
        label: s.events,
        shortLabel: s.events,
        icon: HugeIcons.strokeRoundedCalendar03,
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
        icon: HugeIcons.strokeRoundedMegaphone01,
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
          icon: HugeIcons.strokeRoundedUserGroup,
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

    // Home runs under the status bar, cover first. Every other tab starts
    // below the floating header.
    final top = MediaQuery.paddingOf(context).top;
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final flush = tab == 0 && !onTop;
    final menu = !onTop && !locked;
    final canClose = ModalRoute.of(context)?.canPop ?? false;
    final theme = Theme.of(context);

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
        memberActions: widget.memberActions && _member == true,
        memberName: _memberName,
        // The system back button goes to Home first, then leaves the screen.
        child: PopScope(
          canPop: tab == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _select(0);
          },
          child: Scaffold(
            body: Stack(
              children: [
                Positioned.fill(
                  // The lists read the room of the floating menu from here.
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      padding: EdgeInsets.only(
                        bottom: menu ? RiungDock.space(context) : 0,
                      ),
                    ),
                    child: SafeArea(
                      top: false,
                      bottom: false,
                      child: Padding(
                        padding: EdgeInsets.only(top: flush ? 0 : top + 60),
                        child: contentWidth(
                          onTop && !locked
                              ? Column(
                                  children: [
                                    SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      child: Row(
                                        spacing: 8,
                                        children: [
                                          for (final (index, item)
                                              in tabs.indexed)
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
                    ),
                  ),
                ),
                // The header floats: an X that closes the screen, and the
                // Riung logo. On Home both sit on the cover.
                Positioned(
                  top: top + 8,
                  left: 16,
                  right: 16,
                  child: Row(
                    spacing: 12,
                    children: [
                      if (canClose)
                        Glass(
                          child: SizedBox.square(
                            dimension: 44,
                            child: IconButton(
                              tooltip: s.close,
                              icon: const RiungIcon(
                                HugeIcons.strokeRoundedCancel01,
                                size: 20,
                              ),
                              color: theme.colorScheme.onSurface,
                              // Closes the screen from any tab.
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ),
                        ),
                      Expanded(
                        child: flush
                            ? const SizedBox.shrink()
                            : Text(
                                onTop ? space?.name ?? '' : tabs[tab].label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                      Glass(child: RiungLogoButton(strings: s)),
                    ],
                  ),
                ),
                // Not over a keyboard: there the menu would cover what the
                // user is typing for.
                if (menu && !typing)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: RiungDock(
                      selectedIndex: tab,
                      onSelected: _select,
                      items: [
                        for (final item in tabs)
                          (
                            label: item.label,
                            shortLabel: item.shortLabel,
                            icon: item.icon,
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _compose(RiungStrings s, String name) async {
    final receipt = await showComposer(
      context,
      strings: s,
      title: s.newPost,
      hint: s.composerHint,
      action: s.postAction,
      authorName: name,
      send: (body, requestId) =>
          widget.client.createPost(body, requestId: requestId),
    );
    if (receipt == null || !mounted) return;
    if (receipt.pendingReview) {
      showNotice(context, s.pendingReview);
    } else {
      setState(() => _generation++);
    }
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
        SpaceHeader(space: space, strings: s),
        if (notJoined)
          _JoinInvitation(
            strings: s,
            url: space.url,
            onCheckAgain: _retry,
            client: widget.memberActions ? widget.client : null,
          ),
      ],
    );

    if (!locked && space.feedOpen && !_feedUnavailable) {
      final name = _memberName;
      return PagedList<RiungPost>(
        // Reads again after the user posted.
        key: ValueKey(_generation),
        // Pulling down also reads the space again; the posts come back with
        // fresh image links.
        onRefresh: _load,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Semantics(
                header: true,
                child: Text(
                  s.posts,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            if (widget.memberActions && _member == true && name != null)
              ComposePrompt(
                name: name,
                strings: s,
                onTap: () => _compose(s, name),
              ),
          ],
        ),
        load: _loadPosts,
        emptyText: s.noPosts,
        strings: s,
        itemBuilder: (context, post) => PostTile(
          post: post,
          strings: s,
          client: widget.client,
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
        padding: EdgeInsets.only(
          bottom: 24 + MediaQuery.paddingOf(context).bottom,
        ),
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

/// Shown to a user who is not a member of the space: what to do, and the
/// way in. With a [client] the user joins here; Riung is the way in
/// otherwise, and whenever joining here is refused.
class _JoinInvitation extends StatefulWidget {
  const _JoinInvitation({
    required this.strings,
    required this.url,
    required this.onCheckAgain,
    required this.client,
  });

  final RiungStrings strings;
  final String? url;
  final VoidCallback onCheckAgain;
  final RiungClient? client;

  @override
  State<_JoinInvitation> createState() => _JoinInvitationState();
}

class _JoinInvitationState extends State<_JoinInvitation> {
  bool _joining = false;
  String? _refused;

  Future<void> _join() async {
    setState(() {
      _joining = true;
      _refused = null;
    });
    try {
      await widget.client!.join();
      // The screen reads the membership again and opens up.
      widget.onCheckAgain();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _joining = false;
        _refused = actionErrorText(widget.strings, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = widget.strings;
    final here = widget.client != null;
    final refused = _refused;
    // Stands on the page as it is, like every empty state of the Riung app:
    // no card around it.
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
      child: Column(
        children: [
          DecoratedBox(
            decoration: ShapeDecoration(
              color: softFill(scheme),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Padding(
              padding: EdgeInsets.all(14),
              child: RiungIcon(HugeIcons.strokeRoundedUserAdd01, size: 28),
            ),
          ),
          const SizedBox(height: 12),
          Semantics(
            header: true,
            child: Text(
              strings.notJoinedTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Semantics(
            liveRegion: refused != null,
            child: Text(
              refused ?? (here ? strings.notJoinedJoinHere : strings.notJoined),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (here && refused == null)
            FilledButton(
              onPressed: _joining ? null : _join,
              child: Text(strings.join),
            )
          else ...[
            OpenInRiung(
              strings: strings,
              uri: riungLink(widget.url),
              alignment: Alignment.center,
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: widget.onCheckAgain,
              child: Text(strings.checkAgain),
            ),
          ],
        ],
      ),
    );
  }
}
