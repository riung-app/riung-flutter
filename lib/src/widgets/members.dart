import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';

import '../client.dart';
import '../models.dart';
import '../strings.dart';
import 'common.dart';

/// One member: avatar, name, roles as labels, then the join date.
///
/// Laid out by hand, so a list tile theme of the host app cannot shift it.
class MemberTile extends StatelessWidget {
  const MemberTile({super.key, required this.member, required this.strings});

  final RiungMember member;
  final RiungStrings strings;

  // Up to three role names; the rest collapse into a count.
  static String _roles(List<String> names) => names.length <= 3
      ? names.join(', ')
      : '${names.take(3).join(', ')}, ... (${names.length - 3}+)';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detail = member.roles.isNotEmpty
        ? _roles(member.roles)
        : switch (member.joinedAt) {
            final joinedAt? =>
              '${strings.joined} ${formatDate(strings, joinedAt)}',
            null => null,
          };
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          spacing: 12,
          children: [
            InitialAvatar(member.name),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    member.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (detail != null)
                    Text(
                      detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The member directory of the space: name, roles and join date, with a
/// search by name. Members load 20 at a time, as the list is scrolled.
class RiungMemberList extends StatefulWidget {
  const RiungMemberList({
    super.key,
    required this.client,
    this.strings,
    this.showAppBar = true,
  });

  final RiungClient client;
  final RiungStrings? strings;

  /// Set to false to embed the list under your own app bar.
  final bool showAppBar;

  @override
  State<RiungMemberList> createState() => _RiungMemberListState();
}

class _RiungMemberListState extends State<RiungMemberList> {
  // The server takes no more.
  static const _maxQuery = 100;

  final _field = TextEditingController();
  Timer? _wait;
  String _query = '';

  @override
  void dispose() {
    _wait?.cancel();
    _field.dispose();
    super.dispose();
  }

  // Searches once typing pauses, so a name costs one request, not one a letter.
  void _typed(String text) {
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 400), () => _search(text));
    setState(() {}); // the clear button comes and goes
  }

  void _search(String text) {
    _wait?.cancel();
    final query = text.trim();
    if (mounted && query != _query) setState(() => _query = query);
  }

  void _clear() {
    _field.clear();
    _search('');
    setState(() {}); // the clear button goes
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings ?? RiungStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    return RiungScreen(
      title: s.members,
      strings: s,
      showAppBar: widget.showAppBar,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            // The Riung search field: 44 high, a full pill, no border.
            child: SizedBox(
              height: 44,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: scheme.surfaceContainerHighest,
                  shape: const StadiumBorder(),
                ),
                child: TextField(
                  controller: _field,
                  onChanged: _typed,
                  onSubmitted: _search,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(_maxQuery),
                  ],
                  textInputAction: TextInputAction.search,
                  textAlignVertical: TextAlignVertical.center,
                  autocorrect: false,
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  decoration: InputDecoration(
                    hintText: s.searchMembers,
                    hintStyle: TextStyle(color: scheme.onSurfaceVariant),
                    prefixIcon: Center(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: 14,
                          end: 10,
                        ),
                        child: RiungIcon(
                          HugeIcons.strokeRoundedSearch01,
                          size: 19,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    prefixIconConstraints: const BoxConstraints.tightFor(
                      width: 44,
                      height: 44,
                    ),
                    suffixIcon: _field.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: s.clearSearch,
                            onPressed: _clear,
                            icon: const RiungIcon(
                              HugeIcons.strokeRoundedCancel01,
                              size: 18,
                            ),
                          ),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: PagedList<RiungMember>(
              query: _query,
              load: (limit, offset) => widget.client.listMembers(
                limit: limit,
                offset: offset,
                query: _query,
              ),
              emptyText: s.noMembers,
              // Nothing found is no dead end: one tap lists everyone again.
              empty: _query.isEmpty
                  ? null
                  : StateView(
                      message: s.noMembersFound.replaceAll('{query}', _query),
                      actionLabel: s.clearSearch,
                      onAction: _clear,
                    ),
              strings: s,
              itemBuilder: (context, member) =>
                  MemberTile(member: member, strings: s),
            ),
          ),
        ],
      ),
    );
  }
}
