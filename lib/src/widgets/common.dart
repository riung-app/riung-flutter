// Building blocks shared by the screens. Only [RiungActions] is exported.
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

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

  static RiungActions? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RiungActions>();

  @override
  bool updateShouldNotify(RiungActions old) =>
      onOpenLink != old.onOpenLink || onSignIn != old.onSignIn;
}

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
          child: screen,
        ),
      ),
    ),
  );
}

String errorText(RiungStrings strings, Object? error) => switch (error) {
  RiungSignInRequiredException() => strings.signInRequired,
  RiungNotFoundException() => strings.notFound,
  RiungUnavailableException() => strings.tryAgainLater,
  // The message of the backend is for logs, not for the user.
  RiungRequestException() => strings.notAvailable,
  _ => strings.loadFailed,
};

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
                    icon: const Icon(Icons.arrow_back, size: 20),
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
  Widget build(BuildContext context) => Scaffold(
    appBar: showAppBar ? RiungAppBar(title: title, strings: strings) : null,
    body: SafeArea(child: contentWidth(child)),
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
    indent: 16,
    endIndent: 16,
    color: softFill(Theme.of(context).colorScheme),
  );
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
  });

  final Future<RiungPage<T>> Function(int limit, int offset) load;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyText;
  final RiungStrings strings;

  /// Scrolls away above the rows, and stays above the empty and error states.
  final Widget? header;

  /// Runs with a pull to refresh, next to the reload of the first page.
  final Future<void> Function()? onRefresh;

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

  bool get _hasMore => _total == null || _items.length < _total!;

  // Rows the header takes at the start of the list.
  int get _lead => widget.header == null ? 0 : 1;

  @override
  void initState() {
    super.initState();
    _load();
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
      });
    } catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = error;
        _loading = false;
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
        slivers: [
          if (widget.header case final header?)
            SliverToBoxAdapter(child: header),
          SliverFillRemaining(
            hasScrollBody: false,
            child: _error != null
                ? _errorView()
                : _total == null
                ? spinner
                : StateView(message: widget.emptyText),
          ),
        ],
      );
    } else {
      child = ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        // A header brings its own space at the top.
        padding: EdgeInsets.only(top: _lead == 0 ? 8 : 0, bottom: 8),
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
      child: child,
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
            child: Icon(
              Icons.broken_image_outlined,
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
