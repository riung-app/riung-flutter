// The Riung logo of the header, the "What is Riung?" sheet it opens, and the
// "Open in Riung" action.
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:flutter/services.dart';

import '../strings.dart';
import 'common.dart';

/// The "Open in Riung" address for a `url` of the data.
///
/// The link is used as given, never built from a slug or an ID, and its host
/// is not checked: outside production it is not riung.app. Without a link
/// this is the address that opens the Riung app, or its store page on a
/// phone without the app.
Uri riungLink(String? url) {
  final uri = url == null ? null : Uri.tryParse(url);
  return uri != null && uri.hasScheme
      ? uri
      : Uri.parse('https://riung.app/app');
}

/// The Riung wordmark, in the version that reads on [background].
class RiungLogo extends StatelessWidget {
  const RiungLogo({super.key, required this.background, required this.height});

  final Color background;
  final double height;

  @override
  Widget build(BuildContext context) {
    final onDark =
        ThemeData.estimateBrightnessForColor(background) == Brightness.dark;
    return Image.asset(
      onDark ? 'assets/riung-logo-white.png' : 'assets/riung-logo.png',
      package: 'riung_flutter',
      height: height,
      excludeFromSemantics: true,
    );
  }
}

/// The logo in the header. A tap opens the "What is Riung?" sheet.
class RiungLogoButton extends StatelessWidget {
  const RiungLogoButton({super.key, required this.strings});

  final RiungStrings strings;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: strings.aboutRiung,
    child: Tooltip(
      message: strings.aboutRiung,
      excludeFromSemantics: true,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => showAboutRiung(context, strings),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              widthFactor: 1,
              child: RiungLogo(
                background: Theme.of(context).colorScheme.surface,
                height: 18,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> showAboutRiung(BuildContext context, RiungStrings strings) {
  final actions = RiungActions.maybeOf(context);
  final spaceUrl = SpaceLink.urlOf(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    // The sheet lives outside the screen, so the actions are handed over.
    builder: (_) => RiungTheme(
      child: RiungActions(
        onOpenLink: actions?.onOpenLink,
        onSignIn: actions?.onSignIn,
        child: _AboutSheet(strings: strings, spaceUrl: spaceUrl),
      ),
    ),
  );
}

class _AboutSheet extends StatelessWidget {
  const _AboutSheet({required this.strings, required this.spaceUrl});

  final RiungStrings strings;
  final String? spaceUrl;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final theme = Theme.of(context);
    final background =
        theme.bottomSheetTheme.modalBackgroundColor ??
        theme.bottomSheetTheme.backgroundColor ??
        theme.colorScheme.surface;
    final body = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    Widget section(String title, String text) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: theme.textTheme.titleSmall),
        ),
        Text(text, style: body),
      ],
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Semantics(
            label: 'Riung',
            image: true,
            child: RiungLogo(background: background, height: 28),
          ),
          Semantics(
            header: true,
            child: Text(s.aboutTitle, style: theme.textTheme.titleLarge),
          ),
          Text(s.aboutWhat, style: theme.textTheme.bodyLarge),
          section(s.aboutDataTitle, s.aboutData),
          section(s.aboutPartnershipTitle, s.aboutPartnership),
          OpenInRiung(strings: s, uri: riungLink(spaceUrl), wide: true),
        ],
      ),
    );
  }
}

/// "Open in Riung" for [uri].
///
/// With [RiungActions.onOpenLink] it is a button that hands [uri] to the host
/// app. Without, it shows the address and a button that copies it, so there
/// is never a button that does nothing.
class OpenInRiung extends StatefulWidget {
  const OpenInRiung({
    super.key,
    required this.strings,
    required this.uri,
    this.alignment = AlignmentDirectional.centerStart,
    this.wide = false,
  });

  final RiungStrings strings;
  final Uri uri;
  final AlignmentGeometry alignment;

  /// The button fills the width, as the one action of a sheet.
  final bool wide;

  @override
  State<OpenInRiung> createState() => _OpenInRiungState();
}

class _OpenInRiungState extends State<OpenInRiung> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: '${widget.uri}'));
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final onOpenLink = RiungActions.maybeOf(context)?.onOpenLink;
    if (onOpenLink != null) {
      final button = FilledButton.icon(
        onPressed: () => onOpenLink(widget.uri),
        icon: const RiungIcon(HugeIcons.strokeRoundedLinkSquare02, size: 18),
        label: Text(s.openInRiung),
      );
      return widget.wide
          ? SizedBox(width: double.infinity, child: button)
          : Align(alignment: widget.alignment, child: button);
    }
    final theme = Theme.of(context);
    // The address without its scheme and trailing slash, as people say it.
    final address = '${widget.uri.host}${widget.uri.path}'.replaceFirst(
      RegExp(r'/$'),
      '',
    );
    // Wraps on a narrow screen with large text.
    return Wrap(
      alignment: widget.alignment == AlignmentDirectional.centerStart
          ? WrapAlignment.start
          : WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        SelectableText(
          address,
          maxLines: 1,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.tertiary,
            fontWeight: FontWeight.w600,
          ),
        ),
        TextButton.icon(
          onPressed: _copy,
          icon: RiungIcon(
            _copied
                ? HugeIcons.strokeRoundedTick02
                : HugeIcons.strokeRoundedCopy01,
            size: 18,
          ),
          label: Text(_copied ? s.linkCopied : s.copyLink),
        ),
      ],
    );
  }
}
