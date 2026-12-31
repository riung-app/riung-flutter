import 'package:flutter/material.dart';

import '../client.dart';
import '../models.dart';
import '../strings.dart';
import 'common.dart';

// The gray of the line above the text in the composer of the Riung app.
const _quiet = Color(0xFF9C9C9F);

/// Opens the sheet that writes a post or a reply. It is the composer of the
/// Riung app: a sheet as tall as the screen with 32 px top corners, Cancel
/// and the title in a 74 px header, a 40 px avatar beside the text, and the
/// button at the bottom right. Completes with the receipt once [send]
/// succeeded, or null when the user left.
Future<RiungReceipt?> showComposer(
  BuildContext context, {
  required RiungStrings strings,
  required String title,
  required String hint,
  required String action,
  required Future<RiungReceipt> Function(String body, String requestId) send,
  String? authorName,
  String? replyingTo,
  int maxLength = 5000,
}) => showModalBottomSheet<RiungReceipt>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: false,
  backgroundColor: Colors.transparent,
  builder: (_) => RiungTheme(
    child: _Composer(
      strings: strings,
      title: title,
      hint: hint,
      action: action,
      send: send,
      authorName: authorName,
      replyingTo: replyingTo,
      maxLength: maxLength,
    ),
  ),
);

class _Composer extends StatefulWidget {
  const _Composer({
    required this.strings,
    required this.title,
    required this.hint,
    required this.action,
    required this.send,
    required this.authorName,
    required this.replyingTo,
    required this.maxLength,
  });

  final RiungStrings strings;
  final String title;
  final String hint;
  final String action;
  final Future<RiungReceipt> Function(String body, String requestId) send;
  final String? authorName;

  /// A reply names who it answers above the text; a post names its author.
  final String? replyingTo;
  final int maxLength;

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final _body = TextEditingController();

  // One id for the life of the sheet, so a retry never publishes twice.
  final _requestId = RiungClient.newRequestId();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _body.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final receipt = await widget.send(text, _requestId);
      if (mounted) Navigator.of(context).pop(receipt);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = actionErrorText(widget.strings, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = widget.strings;
    final replyingTo = widget.replyingTo;
    final above = replyingTo != null
        ? s.replyingTo.replaceFirst('{name}', replyingTo)
        : widget.authorName;
    return Material(
      color: scheme.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          children: [
            SizedBox(
              height: 74,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(s.cancel),
                      ),
                    ),
                  ),
                  Semantics(
                    header: true,
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, thickness: 1, color: softFill(scheme)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    // Without the name of the user there is no avatar.
                    if (widget.authorName case final name?)
                      InitialAvatar(name, size: 40),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (above != null) ...[
                            Text(
                              above,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: replyingTo != null
                                  ? theme.textTheme.bodySmall?.copyWith(
                                      color: _quiet,
                                    )
                                  : theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                            ),
                            const SizedBox(height: 4),
                          ],
                          TextField(
                            controller: _body,
                            autofocus: true,
                            enabled: !_sending,
                            minLines: 1,
                            maxLines: 8,
                            maxLength: widget.maxLength,
                            textCapitalization: TextCapitalization.sentences,
                            onChanged: (_) => setState(() {}),
                            style: TextStyle(
                              color: scheme.onSurface,
                              fontSize: 16,
                              height: 1.4,
                            ),
                            decoration: InputDecoration(
                              hintText: widget.hint,
                              hintStyle: TextStyle(
                                color: scheme.onSurfaceVariant,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              disabledBorder: InputBorder.none,
                              filled: false,
                              contentPadding: EdgeInsets.zero,
                              // The limit holds; no counter under the text.
                              counterText: '',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    error,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.error,
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: _body.text.trim().isEmpty || _sending
                      ? null
                      : _submit,
                  child: Text(
                    widget.action,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The row on top of the feed that opens the composer: the avatar of the
/// user and the question, as a post about to be written.
class ComposePrompt extends StatelessWidget {
  const ComposePrompt({
    super.key,
    required this.name,
    required this.strings,
    required this.onTap,
  });

  final String name;
  final RiungStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: strings.newPost,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            spacing: 12,
            children: [
              InitialAvatar(name),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      strings.composerHint,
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
      ),
    );
  }
}
