import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../client.dart';
import '../models.dart';
import '../strings.dart';
import 'common.dart';
import 'compose.dart';

// The red of a loved post in the Riung app.
const _loved = Color(0xFFFD4349);

/// Calls [onPostTap] when given, else opens [RiungPostDetail].
void openPost(
  BuildContext context,
  RiungClient client,
  RiungPost post,
  RiungStrings? strings,
  ValueChanged<RiungPost>? onPostTap,
) {
  if (onPostTap != null) return onPostTap(post);
  pushScreen(
    context,
    RiungPostDetail(client: client, postId: post.id, strings: strings),
  );
}

// Short age of a post or reply, as the Riung app writes it.
String _age(DateTime publishedAt) {
  final age = DateTime.now().toUtc().difference(publishedAt);
  if (age.inMinutes < 1) return 'now';
  if (age.inMinutes < 60) return '${age.inMinutes}m';
  if (age.inHours < 24) return '${age.inHours}h';
  if (age.inDays < 7) return '${age.inDays}d';
  return '${age.inDays ~/ 7}w';
}

/// A post as a thread row: the avatar on the left, then the name and age,
/// the text, the images and the numbers of reactions and replies.
class _PostBody extends StatelessWidget {
  const _PostBody({
    required this.post,
    required this.strings,
    required this.whole,
    this.client,
    this.onReply,
  });

  final RiungPost post;
  final RiungStrings strings;

  /// Given, the user can react; without it the numbers are only shown.
  final RiungClient? client;

  /// Opens the replies, or the reply composer.
  final VoidCallback? onReply;

  /// The post screen shows the whole text, and lets it be copied.
  final bool whole;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final small = theme.textTheme.bodySmall;
    final body = theme.textTheme.bodyMedium?.copyWith(
      height: 1.42,
      color: scheme.onSurface,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        InitialAvatar(post.authorName),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      post.authorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    _age(post.publishedAt),
                    semanticsLabel: formatDate(strings, post.publishedAt),
                    style: small?.copyWith(color: muted),
                  ),
                ],
              ),
              if (post.category case final category?) ...[
                const SizedBox(height: 2),
                Text(
                  '#$category',
                  style: small?.copyWith(color: scheme.tertiary),
                ),
              ],
              if (post.body.isNotEmpty) ...[
                const SizedBox(height: 7),
                whole
                    ? SelectableText(post.body, style: body)
                    : Text(
                        post.body,
                        maxLines: 8,
                        overflow: TextOverflow.ellipsis,
                        style: body,
                      ),
              ],
              if (post.imageUrls.isNotEmpty) ...[
                const SizedBox(height: 12),
                _Gallery(post: post),
              ],
              const SizedBox(height: 11),
              _Engagement(
                post: post,
                strings: strings,
                client: client,
                onReply: onReply,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One image wide, or several side by side to swipe through.
class _Gallery extends StatelessWidget {
  const _Gallery({required this.post});

  final RiungPost post;

  Widget _photo(String url) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: NetImage(url: url, label: post.authorName),
  );

  @override
  Widget build(BuildContext context) {
    final urls = post.imageUrls;
    if (urls.length == 1) {
      return AspectRatio(aspectRatio: 16 / 10, child: _photo(urls.single));
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth * .82;
        return SizedBox(
          height: width * 1.18,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: urls.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) =>
                SizedBox(width: width, child: _photo(urls[index])),
          ),
        );
      },
    );
  }
}

/// The heart and the replies under a post. With a client the heart reacts
/// for the user: it turns at once and goes back if the backend says no.
class _Engagement extends StatefulWidget {
  const _Engagement({
    required this.post,
    required this.strings,
    required this.client,
    required this.onReply,
  });

  final RiungPost post;
  final RiungStrings strings;
  final RiungClient? client;
  final VoidCallback? onReply;

  @override
  State<_Engagement> createState() => _EngagementState();
}

class _EngagementState extends State<_Engagement> {
  late bool _reacted = widget.post.reacted;
  late int _count = widget.post.reactionCount;
  bool _busy = false;

  @override
  void didUpdateWidget(_Engagement old) {
    super.didUpdateWidget(old);
    // A fresh read of the post wins over what was tapped here.
    if (!identical(old.post, widget.post)) {
      _reacted = widget.post.reacted;
      _count = widget.post.reactionCount;
    }
  }

  Future<void> _toggle() async {
    final client = widget.client;
    if (client == null || _busy) return;
    final before = (_reacted, _count);
    setState(() {
      _busy = true;
      _reacted = !_reacted;
      _count = (_count + (_reacted ? 1 : -1)).clamp(0, 1 << 31);
    });
    try {
      final answer = await client.setReaction(
        widget.post.id,
        reacted: _reacted,
      );
      if (!mounted) return;
      setState(() {
        _reacted = answer.reacted;
        _count = answer.reactionCount;
        _busy = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _reacted = before.$1;
        _count = before.$2;
        _busy = false;
      });
      showNotice(context, actionErrorText(widget.strings, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return Row(
      spacing: 20,
      children: [
        _Count(
          icon: HugeIcons.strokeRoundedFavourite,
          value: _count,
          word: s.reactions,
          color: _reacted ? _loved : null,
          action: s.love,
          selected: _reacted,
          onTap: widget.client == null ? null : _toggle,
        ),
        _Count(
          icon: HugeIcons.strokeRoundedMessageMultiple01,
          value: widget.post.replyCount,
          word: s.replies,
          action: s.reply,
          onTap: widget.onReply,
        ),
      ],
    );
  }
}

/// A number of reactions or replies. Zero shows the icon alone. With [onTap]
/// it is a button named [action].
class _Count extends StatelessWidget {
  const _Count({
    required this.icon,
    required this.value,
    required this.word,
    required this.action,
    this.color,
    this.selected,
    this.onTap,
  });

  final List<List<dynamic>> icon;
  final int value;
  final String word;
  final String action;
  final Color? color;
  final bool? selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Semantics(
      button: onTap != null,
      selected: onTap == null ? null : selected,
      label: onTap == null ? '$value $word' : '$action, $value $word',
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 22,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              RiungIcon(icon, size: 21, color: color ?? muted),
              if (value > 0)
                Text(
                  '$value',
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A post in the feed.
class PostTile extends StatelessWidget {
  const PostTile({
    super.key,
    required this.post,
    required this.strings,
    required this.onTap,
    this.client,
  });

  final RiungPost post;
  final RiungStrings strings;
  final VoidCallback onTap;

  /// Given, and with [RiungActions.memberActions] on, the heart reacts.
  final RiungClient? client;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: _PostBody(
        post: post,
        strings: strings,
        whole: false,
        client: canAct(context) ? client : null,
        onReply: canAct(context) ? onTap : null,
      ),
    ),
  );
}

/// The public posts of the space, pinned first, page by page.
class RiungPostList extends StatelessWidget {
  const RiungPostList({
    super.key,
    required this.client,
    this.onPostTap,
    this.strings,
    this.showAppBar = true,
  });

  final RiungClient client;

  /// Called in place of opening [RiungPostDetail].
  final ValueChanged<RiungPost>? onPostTap;
  final RiungStrings? strings;

  /// Set to false to embed the list under your own app bar.
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? RiungStrings.of(context);
    return RiungScreen(
      title: s.posts,
      strings: s,
      showAppBar: showAppBar,
      child: PagedList<RiungPost>(
        load: (limit, offset) => client.listPosts(limit: limit, offset: offset),
        emptyText: s.noPosts,
        strings: s,
        itemBuilder: (context, post) => PostTile(
          post: post,
          strings: s,
          client: client,
          onTap: () => openPost(context, client, post, strings, onPostTap),
        ),
      ),
    );
  }
}

/// One post: its whole text and every image, then its replies. With
/// [RiungActions.memberActions] on, the user can react and reply.
class RiungPostDetail extends StatefulWidget {
  const RiungPostDetail({
    super.key,
    required this.client,
    required this.postId,
    this.strings,
    this.showAppBar = true,
  });

  final RiungClient client;
  final String postId;
  final RiungStrings? strings;
  final bool showAppBar;

  @override
  State<RiungPostDetail> createState() => _RiungPostDetailState();
}

class _RiungPostDetailState extends State<RiungPostDetail> {
  // Raised after a reply, so the post and its replies are read again.
  int _generation = 0;

  // Who the reply sheet says the user replies to.
  String? _author;

  Future<void> _reply(RiungStrings s) async {
    final receipt = await showComposer(
      context,
      strings: s,
      title: s.reply,
      hint: s.replyHint,
      action: s.reply,
      authorName: RiungActions.maybeOf(context)?.memberName,
      replyingTo: _author,
      maxLength: 2000,
      send: (body, requestId) =>
          widget.client.createReply(widget.postId, body, requestId: requestId),
    );
    if (receipt == null || !mounted) return;
    if (receipt.pendingReview) showNotice(context, s.pendingReview);
    setState(() => _generation++);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings ?? RiungStrings.of(context);
    final client = widget.client;
    return RiungScreen(
      title: s.post,
      strings: s,
      showAppBar: widget.showAppBar,
      child: Builder(
        builder: (context) {
          final act = canAct(context);
          return Column(
            children: [
              Expanded(
                child: Loader<RiungPost>(
                  key: ValueKey((widget.postId, _generation)),
                  // Read again each time, so the image links are fresh.
                  load: () async {
                    final post = await client.getPost(widget.postId);
                    _author = post.authorName;
                    return post;
                  },
                  strings: s,
                  builder: (context, post) => ListView(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _PostBody(
                          post: post,
                          strings: s,
                          whole: true,
                          client: act ? client : null,
                          onReply: act ? () => _reply(s) : null,
                        ),
                      ),
                      _Replies(client: client, post: post, strings: s),
                    ],
                  ),
                ),
              ),
              if (act)
                SafeArea(
                  top: false,
                  minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => _reply(s),
                      child: Text(s.reply),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// The published replies of a post, oldest first. A backend that does not
/// serve them leaves the post as it is.
class _Replies extends StatefulWidget {
  const _Replies({
    required this.client,
    required this.post,
    required this.strings,
  });

  final RiungClient client;
  final RiungPost post;
  final RiungStrings strings;

  @override
  State<_Replies> createState() => _RepliesState();
}

class _RepliesState extends State<_Replies> {
  // ponytail: the first 100 replies; page on scroll when a thread grows past.
  late final Future<RiungPage<RiungReply>> _replies = widget.client.listReplies(
    widget.post.id,
    limit: 100,
  );

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _replies,
    builder: (context, snapshot) {
      final page = snapshot.data;
      if (page == null) {
        return snapshot.connectionState == ConnectionState.done
            ? const SizedBox.shrink()
            : const Padding(padding: EdgeInsets.all(24), child: spinner);
      }
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      final muted = scheme.onSurfaceVariant;
      final s = widget.strings;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          const RowDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
            child: Row(
              spacing: 6,
              children: [
                RiungIcon(
                  HugeIcons.strokeRoundedMessageMultiple01,
                  size: 18,
                  color: muted,
                ),
                Semantics(
                  header: true,
                  child: Text(
                    '${page.total} ${s.replies}',
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ),
              ],
            ),
          ),
          if (page.items.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Center(
                child: Text(
                  s.noReplies,
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
              ),
            ),
          for (final reply in page.items)
            Padding(
              // A reply to a reply sits under the text of the one above.
              padding: EdgeInsets.fromLTRB(
                reply.parentId == null ? 20 : 68,
                10,
                20,
                8,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  InitialAvatar(
                    reply.authorName,
                    size: reply.parentId == null ? 36 : 28,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                reply.authorName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              _age(reply.createdAt),
                              semanticsLabel: formatDate(s, reply.createdAt),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        SelectableText(
                          reply.body,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.42,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );
}
