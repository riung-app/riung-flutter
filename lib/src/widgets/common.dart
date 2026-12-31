// Building blocks shared by the screens. Not exported.
import 'package:flutter/material.dart';

import '../client.dart';
import '../models.dart';
import '../strings.dart';

String errorText(RiungStrings strings, Object? error) => switch (error) {
  RiungSignInRequiredException() => strings.signInRequired,
  RiungNotFoundException() => strings.notFound,
  RiungUnavailableException() => strings.tryAgainLater,
  _ => strings.loadFailed,
};

/// Date in the device's local time, worded by the host app's localizations.
String formatDate(BuildContext context, DateTime utc) =>
    MaterialLocalizations.of(context).formatShortDate(utc.toLocal());

String _formatTime(BuildContext context, DateTime utc) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(utc.toLocal()),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

/// Start and end of an event in the device's local time, with the date.
String formatEventTime(BuildContext context, RiungEvent event) {
  final start = event.startsAt.toLocal();
  final end = event.endsAt.toLocal();
  final sameDay = DateUtils.isSameDay(start, end);
  final from =
      '${formatDate(context, event.startsAt)} ${_formatTime(context, event.startsAt)}';
  final to = sameDay
      ? _formatTime(context, event.endsAt)
      : '${formatDate(context, event.endsAt)} ${_formatTime(context, event.endsAt)}';
  return '$from – $to';
}

String initialOf(String name) {
  final trimmed = name.trim();
  return trimmed.isEmpty ? '?' : trimmed.characters.first.toUpperCase();
}

class RiungScreen extends StatelessWidget {
  const RiungScreen({
    super.key,
    required this.title,
    required this.showAppBar,
    required this.child,
  });

  final String title;
  final bool showAppBar;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: showAppBar ? AppBar(title: Text(title)) : null,
    body: SafeArea(child: child),
  );
}

const Widget spinner = Center(
  child: Padding(
    padding: EdgeInsets.all(24),
    child: CircularProgressIndicator(),
  ),
);

/// A message, with a retry button when [onRetry] is given.
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.message,
    this.retryLabel,
    this.onRetry,
  });

  final String message;
  final String? retryLabel;
  final VoidCallback? onRetry;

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
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: onRetry,
                child: Text(retryLabel ?? ''),
              ),
            ],
          ],
        ),
      ),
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
        return StateView(
          message: errorText(widget.strings, snapshot.error),
          retryLabel: widget.strings.retry,
          onRetry: () => setState(() {
            _future = widget.load();
          }),
        );
      }
      return widget.builder(context, snapshot.data as T);
    },
  );
}

/// A list that loads 20 rows, then the next page near its end until `total`
/// is reached. Pull down to refresh.
class PagedList<T> extends StatefulWidget {
  const PagedList({
    super.key,
    required this.load,
    required this.itemBuilder,
    required this.emptyText,
    required this.strings,
  });

  final Future<RiungPage<T>> Function(int limit, int offset) load;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyText;
  final RiungStrings strings;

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

  Widget _errorView() => StateView(
    message: errorText(widget.strings, _error),
    retryLabel: widget.strings.retry,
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
        itemCount: _items.length + (_hasMore || _error != null ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < _items.length) {
            return widget.itemBuilder(context, _items[index]);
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
    return RefreshIndicator(onRefresh: () => _load(reset: true), child: child);
  }
}

/// A network image that falls back to an icon when it cannot be loaded.
class NetImage extends StatelessWidget {
  const NetImage({super.key, required this.url, required this.label});

  final String url;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Image.network(
      url,
      fit: BoxFit.cover,
      semanticLabel: label,
      errorBuilder: (context, _, _) => Semantics(
        label: label,
        image: true,
        child: ColoredBox(
          color: scheme.surfaceContainerHighest,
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

/// A small label in the error colors of the theme, for a canceled event.
class ErrorBadge extends StatelessWidget {
  const ErrorBadge(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: theme.colorScheme.errorContainer,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          text,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onErrorContainer,
          ),
        ),
      ),
    );
  }
}
