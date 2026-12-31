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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          spacing: 12,
          children: [
            InitialAvatar(member.name),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    member.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  if (member.roles.isNotEmpty)
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [for (final role in member.roles) Pill(role)],
                    ),
                  if (member.joinedAt case final joinedAt?)
                    Text(
                      '${strings.joined} ${formatDate(strings, joinedAt)}',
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
