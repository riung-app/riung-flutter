import 'package:flutter/material.dart';

import '../client.dart';
import '../models.dart';
import '../strings.dart';
import 'common.dart';

class MemberTile extends StatelessWidget {
  const MemberTile({super.key, required this.member, required this.strings});

  final RiungMember member;
  final RiungStrings strings;

  @override
  Widget build(BuildContext context) {
    final details = [
      if (member.roles.isNotEmpty) member.roles.join(', '),
      if (member.joinedAt case final joinedAt?)
        '${strings.joined} ${formatDate(context, joinedAt)}',
    ];
    return ListTile(
      leading: CircleAvatar(
        child: ExcludeSemantics(child: Text(initialOf(member.name))),
      ),
      title: Text(member.name),
      subtitle: details.isEmpty ? null : Text(details.join(' · ')),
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
