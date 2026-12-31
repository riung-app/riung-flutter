// Building blocks shared by the screens. Only [RiungActions] is exported.
import 'dart:async';
import 'dart:math';

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../client.dart';
import '../models.dart';
import '../strings.dart';
import 'about.dart';

/// What the Riung screens below may ask your app to do.
///
/// [RiungSpaceScreen] sets this up from its own parameters. Wrap another
/// Riung widget in it yourself when you use that widget on its own:
///
/// ```dart
/// RiungActions(
///   onOpenLink: (uri) => launchUrl(uri),
///   onSignIn: () => context.push('/login'),
///   child: RiungMemberList(client: riung),
/// )
/// ```
class RiungActions extends InheritedWidget {
  const RiungActions({
    super.key,
    this.onOpenLink,
    this.onSignIn,
    this.memberActions = false,
    this.memberName,
    required super.child,
  });

  /// Opens an "Open in Riung" link. Open it in the system browser or as an
  /// external application, never in a web view inside your app: a web view
  /// does not hand the link to the Riung app. With url_launcher that is
  /// `launchUrl(uri, mode: LaunchMode.externalApplication)`.
  ///
  /// On a phone with the Riung app the system opens the app; otherwise the
  /// browser opens the page, which offers the app. Without this callback the
  /// address is shown as text that can be copied.
  final ValueChanged<Uri>? onOpenLink;

  /// Opens the sign-in of your app. Without it a 401 shows a message and a
  /// retry button only.
  final VoidCallback? onSignIn;

  /// Lets the user react to posts and reply to them from your app. Set it
  /// only when your backend serves the member actions
  /// (`riung.WithMemberActions()` in riung-go) and the user is a member.
  final bool memberActions;

  /// Name of the user in the space, shown beside what they write.
  /// `RiungSpaceScreen` fills it from `/membership`.
  final String? memberName;

  static RiungActions? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RiungActions>();

  @override
  bool updateShouldNotify(RiungActions old) =>
      onOpenLink != old.onOpenLink ||
      onSignIn != old.onSignIn ||
      memberActions != old.memberActions ||
      memberName != old.memberName;
}

/// Whether the user can react and reply here. See
/// [RiungActions.memberActions].
bool canAct(BuildContext context) =>
    RiungActions.maybeOf(context)?.memberActions ?? false;

/// The "Open in Riung" link of the space, for the "What is Riung?" sheet of
/// every screen below. Not exported.
class SpaceLink extends InheritedWidget {
  const SpaceLink({super.key, required this.url, required super.child});

  final String? url;

  static String? urlOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SpaceLink>()?.url;

  @override
  bool updateShouldNotify(SpaceLink old) => url != old.url;
}

/// Pushes [screen] on the nearest Navigator. The new route keeps the
/// [RiungActions] and the [SpaceLink] of [context].
void pushScreen(BuildContext context, Widget screen) {
  final actions = RiungActions.maybeOf(context);
  final spaceUrl = SpaceLink.urlOf(context);
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SpaceLink(
        url: spaceUrl,
        child: RiungActions(
          onOpenLink: actions?.onOpenLink,
          onSignIn: actions?.onSignIn,
          memberActions: actions?.memberActions ?? false,
          memberName: actions?.memberName,
          child: screen,
        ),
      ),
    ),
  );
}

String errorText(RiungStrings strings, Object? error) => switch (error) {
  RiungRefusedException(:final reason) => switch (reason) {
    RiungRefusal.notMember => strings.joinFirst,
    RiungRefusal.notAllowed => strings.notAllowed,
    RiungRefusal.noAccount => strings.joinNoAccount,
    RiungRefusal.joinNotOpen => strings.joinNotOpen,
    RiungRefusal.contentRejected => strings.contentRejected,
  },
  RiungSignInRequiredException() => strings.signInRequired,
  RiungNotFoundException() => strings.notFound,
  RiungUnavailableException() => strings.tryAgainLater,
  // The message of the backend is for logs, not for the user.
  RiungRequestException() => strings.notAvailable,
  _ => strings.loadFailed,
};

/// What to tell the user when an action of theirs failed.
String actionErrorText(RiungStrings strings, Object? error) => switch (error) {
  RiungRefusedException() ||
  RiungSignInRequiredException() ||
  RiungUnavailableException() => errorText(strings, error),
  _ => strings.actionFailed,
};

/// A short message at the bottom of the screen.
void showNotice(BuildContext context, String text) =>
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
      );

/// Date in the device's local time, in the language of [strings].
String formatDate(RiungStrings strings, DateTime utc) {
  final local = utc.toLocal();
  return '${local.day} ${strings.months[local.month - 1]} ${local.year}';
}

// 24-hour time reads the same in every language.
String _formatTime(DateTime utc) {
  final local = utc.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.hour)}:${two(local.minute)}';
}

/// Start and end of an event in the device's local time, with the date.
String formatEventTime(RiungStrings strings, RiungEvent event) {
  final from =
      '${formatDate(strings, event.startsAt)}, ${_formatTime(event.startsAt)}';
  final sameDay = DateUtils.isSameDay(
    event.startsAt.toLocal(),
    event.endsAt.toLocal(),
  );
  final to = sameDay
      ? _formatTime(event.endsAt)
      : '${formatDate(strings, event.endsAt)}, ${_formatTime(event.endsAt)}';
  return '$from – $to';
}

/// The hours of an event in local time: `15:20 – 17:20`.
String formatEventHours(RiungEvent event) =>
    '${_formatTime(event.startsAt)} – ${_formatTime(event.endsAt)}';

String initialOf(String name) {
  final trimmed = name.trim();
  return trimmed.isEmpty ? '?' : trimmed.characters.first.toUpperCase();
}

/// A soft fill that shows on the surface of any host theme.
Color softFill(ColorScheme scheme) =>
    Color.alphaBlend(scheme.onSurface.withValues(alpha: 0.06), scheme.surface);

/// The header of every screen, in the shape of the Riung app: a round back
/// button with an arrow, the title at the start, and the Riung logo, which
/// opens the "What is Riung?" sheet.
class RiungAppBar extends StatelessWidget implements PreferredSizeWidget {
  const RiungAppBar({super.key, required this.title, required this.strings});

  final String title;
  final RiungStrings strings;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: false,
      toolbarHeight: 56,
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leadingWidth: 68,
      titleSpacing: canPop ? 0 : 16,
      leading: canPop
          ? Padding(
              padding: const EdgeInsets.only(left: 16, right: 8),
              child: Center(
                child: SizedBox.square(
                  dimension: 44,
                  child: IconButton(
                    tooltip: strings.back,
                    style: IconButton.styleFrom(
                      backgroundColor: softFill(scheme),
                      foregroundColor: scheme.onSurface,
                      shape: const CircleBorder(),
                      // The 44 px circle keeps a 48 px touch area.
                      tapTargetSize: MaterialTapTargetSize.padded,
                    ),
                    icon: const RiungIcon(
                      HugeIcons.strokeRoundedArrowLeft02,
                      size: 20,
                    ),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ),
            )
          : null,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        RiungLogoButton(strings: strings),
        const SizedBox(width: 4),
      ],
    );
  }
}

/// The look of the Riung app, in light or dark after the theme of the host
/// app. Every screen of this package sits under one. The font stays the one
/// of the host app.
class RiungTheme extends StatelessWidget {
  const RiungTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final host = Theme.of(context);
    final dark = host.brightness == Brightness.dark;
    final ink = dark ? const Color(0xFFF5F5F5) : const Color(0xFF0F172A);
    final onInk = dark ? const Color(0xFF0A0A0A) : Colors.white;
    final muted = dark ? const Color(0xFFA3A3A3) : const Color(0xFF64748B);
    final surface = dark ? const Color(0xFF000000) : Colors.white;
    final soft = dark ? const Color(0xFF1F1F1F) : const Color(0xFFF1F5F9);
    final border = dark ? const Color(0xFF2A2A2A) : const Color(0xFFCBD5E1);
    final scheme = ColorScheme(
      brightness: host.brightness,
      // Actions are ink; the blue of the Riung logo is the accent.
      primary: ink,
      onPrimary: onInk,
      secondary: ink,
      onSecondary: onInk,
      secondaryContainer: soft,
      onSecondaryContainer: ink,
      tertiary: dark ? const Color(0xFF7FA2F5) : const Color(0xFF0048FF),
      onTertiary: Colors.white,
      error: host.colorScheme.error,
      onError: host.colorScheme.onError,
      surface: surface,
      onSurface: ink,
      onSurfaceVariant: muted,
      outline: border,
      outlineVariant: border,
      surfaceContainerHighest: soft,
    );
    const label = TextStyle(fontWeight: FontWeight.w600);
    return Theme(
      data: host.copyWith(
        colorScheme: scheme,
        scaffoldBackgroundColor: surface,
        textTheme: host.textTheme.apply(bodyColor: ink, displayColor: ink),
        iconTheme: IconThemeData(color: ink),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: ink,
            foregroundColor: onInk,
            shape: const StadiumBorder(),
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            textStyle: label,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: ink,
            shape: const StadiumBorder(),
            textStyle: label,
          ),
        ),
        progressIndicatorTheme: ProgressIndicatorThemeData(color: ink),
        bottomSheetTheme: BottomSheetThemeData(
          backgroundColor: surface,
          surfaceTintColor: Colors.transparent,
        ),
        dividerTheme: DividerThemeData(color: soft),
      ),
      child: child,
    );
  }
}

/// The one way this package draws an icon: a HugeIcons line icon, at the line
/// weight of the Riung app.
class RiungIcon extends StatelessWidget {
  const RiungIcon(
    this.icon, {
    super.key,
    this.size = 24,
    this.color,
    this.strokeWidth = 1.5,
    this.semanticLabel,
  });

  final List<List<dynamic>> icon;
  final double size;

  /// Defaults to the color of the icon theme around it, as a Material icon.
  final Color? color;
  final double strokeWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    child: ExcludeSemantics(
      child: HugeIcon(
        icon: icon,
        size: size,
        color:
            color ??
            IconTheme.of(context).color ??
            Theme.of(context).colorScheme.onSurface,
        strokeWidth: strokeWidth * .8,
      ),
    ),
  );
}

/// The glass of the Riung app: a blurred backdrop under a translucent
/// surface, for a control that floats over a cover.
class Glass extends StatelessWidget {
  const Glass({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: scheme.surface.withValues(alpha: dark ? .7 : .6),
            shape: StadiumBorder(
              side: BorderSide(
                color: Colors.white.withValues(alpha: dark ? .1 : .84),
              ),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ponytail: one fixed composition in the colors of the Riung logo. The Riung
// app draws seeded art per space; port its painter if spaces must differ.
class CoverArt extends CustomPainter {
  const CoverArt();

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.height;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF0048FF),
    );
    canvas.drawCircle(
      Offset(size.width - unit * .25, unit * .95),
      unit * .62,
      Paint()..color = const Color(0xFF7FA2F5),
    );
    canvas.drawCircle(
      Offset(size.width - unit * .25, unit * .95),
      unit * .9,
      Paint()
        ..color = Colors.white.withValues(alpha: .22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * .04,
    );
    canvas.drawCircle(
      Offset(size.width - unit * .78, unit * .3),
      unit * .09,
      Paint()..color = const Color(0xFFFFD34A),
    );
  }

  @override
  bool shouldRepaint(CoverArt old) => false;
}

/// Keeps content readable on a tablet.
Widget contentWidth(Widget child) => Align(
  alignment: Alignment.topCenter,
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 720),
    child: child,
  ),
);

class RiungScreen extends StatelessWidget {
  const RiungScreen({
    super.key,
    required this.title,
    required this.strings,
    required this.showAppBar,
    required this.child,
  });

  final String title;
  final RiungStrings strings;
  final bool showAppBar;
  final Widget child;

  @override
  Widget build(BuildContext context) => RiungTheme(
    child: Scaffold(
      appBar: showAppBar ? RiungAppBar(title: title, strings: strings) : null,
      body: SafeArea(child: contentWidth(child)),
    ),
  );
}

const Widget spinner = Center(
  child: Padding(
    padding: EdgeInsets.all(24),
    child: CircularProgressIndicator(),
  ),
);

/// A message, with a button when [onAction] is given and a second, quieter
/// one when [onSecondAction] is given.
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.actionEnabled = true,
    this.secondActionLabel,
    this.onSecondAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool actionEnabled;
  final String? secondActionLabel;
  final VoidCallback? onSecondAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (onAction != null) ...[
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: actionEnabled ? onAction : null,
                child: Text(actionLabel ?? ''),
              ),
            ],
            if (onSecondAction != null)
              TextButton(
                onPressed: onSecondAction,
                child: Text(secondActionLabel ?? ''),
              ),
          ],
        ),
      ),
    );
  }
}

/// What went wrong, with a retry button.
///
/// After a 401 it invites the user to sign in when the host app gave
/// [RiungActions.onSignIn]. After a 503 with `Retry-After` the retry button
/// stays off until that time has passed.
class ErrorView extends StatefulWidget {
  const ErrorView({
    super.key,
    required this.error,
    required this.strings,
    required this.onRetry,
  });

  final Object? error;
  final RiungStrings strings;
  final VoidCallback onRetry;

  @override
  State<ErrorView> createState() => _ErrorViewState();
}

class _ErrorViewState extends State<ErrorView> {
  // A wrong header must not lock the button for long.
  static const _longestWait = 120;

  Timer? _timer;
  int _wait = 0;

  @override
  void initState() {
    super.initState();
    _startWait();
  }

  @override
  void didUpdateWidget(ErrorView old) {
    super.didUpdateWidget(old);
    if (!identical(old.error, widget.error)) _startWait();
  }

  void _startWait() {
    _timer?.cancel();
    final error = widget.error;
    _wait = error is RiungUnavailableException
        ? min(error.retryAfter?.inSeconds ?? 0, _longestWait)
        : 0;
    if (_wait <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _wait--);
      if (_wait <= 0) timer.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final message = errorText(s, widget.error);
    final onSignIn = widget.error is RiungSignInRequiredException
        ? RiungActions.maybeOf(context)?.onSignIn
        : null;
    if (onSignIn != null) {
      return StateView(
        message: message,
        actionLabel: s.signIn,
        onAction: onSignIn,
        secondActionLabel: s.retry,
        onSecondAction: widget.onRetry,
      );
    }
    return StateView(
      message: message,
      actionLabel: _wait > 0
          ? s.retryIn.replaceFirst('{seconds}', '$_wait')
          : s.retry,
      onAction: widget.onRetry,
      actionEnabled: _wait <= 0,
    );
  }
}

/// Loads one value and shows loading, error with retry, or [builder].
class Loader<T> extends StatefulWidget {
  const Loader({
    super.key,
    required this.load,
    required this.strings,
    required this.builder,
  });

  final Future<T> Function() load;
  final RiungStrings strings;
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<Loader<T>> createState() => _LoaderState<T>();
}

class _LoaderState<T> extends State<Loader<T>> {
  late Future<T> _future = widget.load();

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: _future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) return spinner;
      if (snapshot.hasError) {
        return ErrorView(
          error: snapshot.error,
          strings: widget.strings,
          onRetry: () => setState(() {
            _future = widget.load();
          }),
        );
      }
      return widget.builder(context, snapshot.data as T);
    },
  );
}

/// A thin line between the rows of a list.
class RowDivider extends StatelessWidget {
  const RowDivider({super.key});

  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    indent: 20,
    endIndent: 20,
    color: softFill(Theme.of(context).colorScheme),
  );
}

/// A date as a small calendar page: the month on a dark band, the day, and
/// the year.
class CalendarTile extends StatelessWidget {
  const CalendarTile({
    super.key,
    required this.date,
    required this.strings,
    this.size = 52,
    this.year = true,
  });

  final DateTime date;
  final RiungStrings strings;
  final double size;

  /// False where the full date stands beside the tile.
  final bool year;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final local = date.toLocal();
    return Semantics(
      label: formatDate(strings, date),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: ColoredBox(
            color: softFill(scheme),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColoredBox(
                  color: scheme.onSurface,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      strings.months[local.month - 1].toUpperCase(),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontSize: 9.5,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                        color: scheme.surface,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${local.day}',
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface,
                        ),
                      ),
                      if (year) const SizedBox(height: 2),
                      if (year)
                        Text(
                          '${local.year}',
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            fontSize: 9.5,
                            height: 1,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurfaceVariant,
                          ),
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
}

/// A list that loads 20 rows, then the next page near its end until `total`
/// is reached. Pull down to refresh. Rows already shown stay when a refresh
/// or a next page fails.
class PagedList<T> extends StatefulWidget {
  const PagedList({
    super.key,
    required this.load,
    required this.itemBuilder,
    required this.emptyText,
    required this.strings,
    this.header,
    this.onRefresh,
    this.query,
    this.empty,
  });

  final Future<RiungPage<T>> Function(int limit, int offset) load;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyText;
  final RiungStrings strings;

  /// Scrolls away above the rows, and stays above the empty and error states.
  final Widget? header;

  /// Runs with a pull to refresh, next to the reload of the first page.
  final Future<void> Function()? onRefresh;

  /// What [load] searches for. When it changes the list loads again from its
  /// first page: the rows on screen stay, dimmed, until the answer is there,
  /// so typing never blanks the list.
  final Object? query;

  /// Shown in place of [emptyText] when there are no rows.
  final Widget? empty;

  @override
  State<PagedList<T>> createState() => _PagedListState<T>();
}

class _PagedListState<T> extends State<PagedList<T>> {
  static const _pageSize = 20;

  List<T> _items = [];
  int? _total;
  Object? _error;
  bool _loading = false;

  // Raised by a refresh, so the answer of an older request is dropped.
  int _generation = 0;

  // A new query is loading: the rows on screen belong to the old one.
  bool _searching = false;

  // Raised with the answer to a new query, so its rows start at the top.
  int _answers = 0;

  bool get _hasMore => _total == null || _items.length < _total!;

  // Rows the header takes at the start of the list.
  int get _lead => widget.header == null ? 0 : 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(PagedList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) {
      _searching = true;
      // With no rows to keep, wait on a spinner, not on "nothing found".
      if (_items.isEmpty) _total = null;
      _load(reset: true);
    }
  }

  Future<void> _load({bool reset = false}) async {
    if (_loading && !reset) return;
    final generation = reset ? ++_generation : _generation;
    _loading = true;
    _error = null;
    try {
      final page = await widget.load(_pageSize, reset ? 0 : _items.length);
      if (!mounted || generation != _generation) return;
      setState(() {
        _items = reset ? page.items : [..._items, ...page.items];
        // An empty page ends the list even when `total` says otherwise.
        _total = page.items.isEmpty ? _items.length : page.total;
        _loading = false;
        if (_searching) _answers++;
        _searching = false;
      });
    } catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = error;
        _loading = false;
        if (_searching) {
          // The rows on screen answer another query: an error, not those.
          _items = [];
          _total = null;
          _searching = false;
        }
      });
    }
  }

  Widget _errorView() => ErrorView(
    error: _error,
    strings: widget.strings,
    onRetry: () => setState(() {
      _load();
    }),
  );

  @override
  Widget build(BuildContext context) {
    final Widget child;
    if (_items.isEmpty) {
      child = CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          if (widget.header case final header?)
            SliverToBoxAdapter(child: header),
          SliverFillRemaining(
            hasScrollBody: false,
            child: _error != null
                ? _errorView()
                : _total == null
                ? spinner
                : widget.empty ?? StateView(message: widget.emptyText),
          ),
        ],
      );
    } else {
      child = ListView.builder(
        key: ValueKey(_answers),
        physics: const AlwaysScrollableScrollPhysics(),
        // Scrolling the rows puts a keyboard away.
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        // A header brings its own space at the top. The bottom keeps clear
        // of a floating menu, which the space screen reports as padding.
        padding: EdgeInsets.only(
          top: _lead == 0 ? 8 : 0,
          bottom: 8 + MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: _lead + _items.length + (_hasMore || _error != null ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < _lead) return widget.header!;
          index -= _lead;
          if (index < _items.length) {
            final item = widget.itemBuilder(context, _items[index]);
            return index == 0
                ? item
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [const RowDivider(), item],
                  );
          }
          if (_error != null) return _errorView();
          // The footer is built shortly before it scrolls into view.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _load();
          });
          return spinner;
        },
      );
    }
    return RefreshIndicator(
      onRefresh: () =>
          Future.wait([_load(reset: true), ?widget.onRefresh?.call()]),
      child: AnimatedOpacity(
        opacity: _searching && _items.isNotEmpty ? .4 : 1,
        duration: const Duration(milliseconds: 150),
        child: child,
      ),
    );
  }
}

/// A network image on a soft fill, which shows while the image loads. It
/// falls back to an icon when the image cannot be loaded.
class NetImage extends StatelessWidget {
  const NetImage({super.key, required this.url, required this.label});

  final String url;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: softFill(scheme),
      child: Image.network(
        url,
        fit: BoxFit.cover,
        semanticLabel: label,
        errorBuilder: (context, _, _) => Semantics(
          label: label,
          image: true,
          child: Center(
            child: RiungIcon(
              HugeIcons.strokeRoundedImage01,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class CoverImage extends StatelessWidget {
  const CoverImage({super.key, required this.url, required this.label});

  final String url;
  final String label;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 16 / 9,
    child: NetImage(url: url, label: label),
  );
}

/// A small filled label: a role, or in the error colors a canceled event.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.error = false});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: error ? scheme.errorContainer : softFill(scheme),
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium?.copyWith(
            color: error ? scheme.onErrorContainer : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// The first letter of a name in a filled circle. Its colors come from
/// `primary`, so it stays visible on any surface color of the host theme.
class InitialAvatar extends StatelessWidget {
  const InitialAvatar(this.name, {super.key, this.size = 44});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        shape: const CircleBorder(),
        color: Color.alphaBlend(
          scheme.primary.withValues(alpha: 0.14),
          scheme.surface,
        ),
      ),
      child: ExcludeSemantics(
        child: Text(
          initialOf(name),
          textAlign: TextAlign.center,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            color: scheme.primary,
            fontSize: size * 0.4,
            fontWeight: FontWeight.w600,
            height: 1,
          ),
        ),
      ),
    );
  }
}
