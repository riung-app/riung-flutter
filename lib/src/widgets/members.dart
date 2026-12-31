import 'package:flutter/material.dart';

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

/// The member directory of the space: name, roles and join date.
class RiungMemberList extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final s = strings ?? RiungStrings.of(context);
    return RiungScreen(
      title: s.members,
      strings: s,
      showAppBar: showAppBar,
      child: PagedList<RiungMember>(
        load: (limit, offset) =>
            client.listMembers(limit: limit, offset: offset),
        emptyText: s.noMembers,
        strings: s,
        itemBuilder: (context, member) =>
            MemberTile(member: member, strings: s),
      ),
    );
  }
}
