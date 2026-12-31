import 'package:flutter/material.dart';

import '../client.dart';
import '../models.dart';
import '../strings.dart';
import 'about.dart';
import 'common.dart';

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

/// Who wrote the post, when, and its marks.
class _PostHead extends StatelessWidget {
  const _PostHead({required this.post, required this.strings});

  final RiungPost post;
  final RiungStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      spacing: 12,
      children: [
        InitialAvatar(post.authorName, size: 40),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                post.authorName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
              Text(
                formatDate(strings, post.publishedAt),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (post.pinned)
          Icon(
            Icons.push_pin_outlined,
            size: 20,
            semanticLabel: strings.pinned,
          ),
      ],
    );
  }
}

/// The numbers of reactions and replies. The replies themselves are only on
/// Riung.
class _PostCounts extends StatelessWidget {
  const _PostCounts({required this.post, required this.strings});

  final RiungPost post;
  final RiungStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    Widget count(IconData icon, int value, String word) => Semantics(
      label: '$value $word',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(icon, size: 18, color: color),
          Text(
            '$value',
            style: theme.textTheme.labelLarge?.copyWith(color: color),
          ),
        ],
      ),
    );
    return Row(
      spacing: 16,
      children: [
        count(Icons.favorite_border, post.reactionCount, strings.reactions),
        count(Icons.chat_bubble_outline, post.replyCount, strings.replies),
      ],
    );
  }
}

/// A post in the feed: its head, the start of its text and its first image.
class PostTile extends StatelessWidget {
  const PostTile({
    super.key,
    required this.post,
    required this.strings,
    required this.onTap,
  });

  final RiungPost post;
  final RiungStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final more = post.imageUrls.length - 1;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            _PostHead(post: post, strings: strings),
            if (post.category case final category?) Pill(category),
            if (post.body.isNotEmpty)
              Text(
                post.body,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyLarge,
              ),
            if (post.imageUrls.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  alignment: AlignmentDirectional.bottomEnd,
                  children: [
                    CoverImage(
                      url: post.imageUrls.first,
                      label: post.authorName,
                    ),
                    if (more > 0)
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Pill('+$more'),
                      ),
                  ],
                ),
              ),
            _PostCounts(post: post, strings: strings),
          ],
        ),
      ),
    );
  }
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
          onTap: () => openPost(context, client, post, strings, onPostTap),
        ),
      ),
    );
  }
}

/// One post: its whole text and every image. Replies are read on Riung.
class RiungPostDetail extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final s = strings ?? RiungStrings.of(context);
    final theme = Theme.of(context);
    return RiungScreen(
      title: s.post,
      strings: s,
      showAppBar: showAppBar,
      child: Loader<RiungPost>(
        key: ValueKey(postId),
        // Read again each time, so the image links are fresh.
        load: () => client.getPost(postId),
        strings: s,
        builder: (context, post) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _PostHead(post: post, strings: s),
            const SizedBox(height: 12),
            if (post.category case final category?) ...[
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Pill(category),
              ),
              const SizedBox(height: 12),
            ],
            if (post.body.isNotEmpty) ...[
              SelectableText(post.body, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 12),
            ],
            for (final url in post.imageUrls) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CoverImage(url: url, label: post.authorName),
              ),
              const SizedBox(height: 12),
            ],
            _PostCounts(post: post, strings: s),
            const SizedBox(height: 16),
            Text(
              s.repliesHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            OpenInRiung(strings: s, uri: riungLink(post.url)),
          ],
        ),
      ),
    );
  }
}
