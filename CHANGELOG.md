## 0.5.2

- Member search no longer blanks the list on every letter: the rows on
  screen stay, dimmed, until the answer is there, then start at the top.
- A search that finds nobody says so with a "Clear search" button, in place
  of a lone line on an empty screen.
- A search that fails shows the error and a retry, never the rows of the
  search before it.
- The floating menu steps aside while a keyboard is open. Scrolling a list,
  or a tap outside the field, puts the keyboard away.
- The example lists members with real names, so its search finds someone.

## 0.5.1

- The member search field has the Riung standard size: 44 high, a full pill.

## 0.5.0

- The member list has a search by name. `RiungClient.listMembers` takes
  `query`. Your backend needs riung-go v0.5.0, which passes `q` on; an older
  one ignores it and lists everyone.
- Members load 20 at a time as the list is scrolled, as before.
- Fix: Home hid the feed for as long as the screen stayed open once `/posts`
  had failed (a key without the `posts:read` scope answers 502). A pull to
  refresh now asks for the feed again.
- Breaking: `RiungStrings` has three new required texts: `searchMembers`,
  `clearSearch` and `noMembersFound`. `RiungStrings.en`, `.id` and `copyWith`
  are not affected.
- The identity of the space no longer carries "Open in Riung". The way to
  Riung is the "What is Riung?" sheet behind the Riung logo, and the
  "not joined yet" state.
- "Open in Riung" in that sheet fills the width.

## 0.4.0

`RiungSpaceScreen` now looks like a space in the Riung app.

- No app bar. An X that closes the screen and the Riung logo float on glass;
  on Home they sit on the cover, which starts at the top edge of the screen.
- The menu is the floating pill of the Riung app instead of a Material
  navigation bar: icons only, the active one in Riung blue with its label.
- The identity of the space follows the Riung app: wide cover (art in the colors
  of the Riung logo when the space has none), the logo hanging over its end, then name, place
  and summary.
- Rows follow the Riung app: posts as thread rows with a swipeable gallery,
  events with the date up the side, announcements with a calendar page,
  members with roles or the join date on one line.

Members act without leaving your app, with `memberActions: true` on
`RiungSpaceScreen` (or on `RiungActions` around a widget used on its own).
It needs a backend that serves the member actions: riung-go with
`riung.WithMemberActions()` and a key with the `posts:write` and
`members:join` scopes.

- Join the space from the "not joined yet" state.
- Write a post from the feed, react to a post, reply to a post.
- The post screen lists the published replies.
- The sheets that write a post and a reply are laid out like the composer of
  the Riung app.
- A pinned post no longer carries a pin icon; it still comes first.
- New on `RiungClient`: `listReplies`, `createPost`, `createReply`,
  `setReaction`, `join`, `newRequestId`. New `RiungReply`, `RiungReceipt`,
  `RiungReaction`, `RiungPost.reacted`, and `RiungRefusedException` with
  `RiungRefusal` for a refusal the user can act on.

- Icons are HugeIcons, as in the Riung app.
- An event is laid out like an event in the Riung app: floating back button,
  square cover, status and format, title, date tile, and the text under
  "About".
- Events, announcements and posts are shown whole and no longer carry an
  "Open in Riung" button. It stays on the identity of the space, the "not
  joined yet" state and the "What is Riung?" sheet.
- "Open in Riung" sits at the end of the row of the logo, as an ink button.
- The "not joined yet" state stands on the page without a card.

**Changed**

- The screens no longer take the colors of your theme. They wear the Riung
  look: white surfaces, ink text and buttons, Riung blue as the accent. The
  brightness and the font of your theme still apply.
- New dependency: `hugeicons`.
- `RiungStrings` has new required texts: `close`, `about`, `upcoming`,
  `live`, `ended`, `online`, `inPerson`, `hybrid`, `noDescription`, and for
  the member actions `join`, `notJoinedJoinHere`, `joinNoAccount`,
  `joinNotOpen`, `joinFirst`, `newPost`, `composerHint`, `postAction`,
  `reply`, `replyHint`, `replyingTo`, `noReplies`, `cancel`, `pendingReview`,
  `actionFailed`, `notAllowed`, `contentRejected`, `love`. It no
  longer has `repliesHint`. Code that builds its own
  with `RiungStrings.en.copyWith(...)` is not affected.
- `RiungException` has a new subclass, `RiungRefusedException`: a `switch`
  over every subclass needs the new case. A refusal with one of its codes
  used to be a `RiungRequestException` or `RiungNotFoundException`.
- The "What is Riung?" sheet no longer says the access is read-only.
- A member row shows its roles as one line of text, not as labels, and the
  join date only when the member has no roles.
- An announcement row previews one line of its text, not two.

## 0.3.0

- Feed: Home of `RiungSpaceScreen` shows the public posts of the space when
  `feed_open` of `/space` is true, page by page, and upcoming events
  otherwise. A backend without `feed_open` or without `/posts` keeps showing
  upcoming events.
- New `RiungPostList`, `RiungPostDetail`, `RiungPost`, `RiungSpace.feedOpen`,
  `RiungClient.listPosts()` and `getPost()`, and `onPostTap` on
  `RiungSpaceScreen`.

**Changed**

- `RiungStrings` has new required texts: `posts`, `post`, `noPosts`,
  `reactions`, `replies`, `repliesHint`. Code that builds its own with
  `RiungStrings.en.copyWith(...)` is not affected.

## 0.2.0

- New `RiungSpaceScreen`: the space behind one menu with Home, Events,
  Announcements and Members. The menu is a bottom navigation bar, or a row of
  chips under the header with `navigation: RiungNavigation.top`.
  `RiungSpaceDetail` stays.
- Every screen has the header of the Riung app: a round back button with an
  arrow, the title at the start, and the Riung logo. A tap on the logo opens a
  "What is Riung?" sheet.
- "Open in Riung" on the identity of the space, an event, an announcement and
  in the sheet. `onOpenLink` hands the address to your app; open it outside
  the app, not in a web view. Without the callback the address is shown with
  a "Copy link" button. The address is the new `url` of `RiungSpace`,
  `RiungEvent` and `RiungAnnouncement`, or `https://riung.app/app` when the
  data has none.
- `onSignIn`: a 401 shows a "Sign in" button that calls it.
- Members and non-members: `RiungSpaceScreen` asks `GET /membership` once. A
  user who has not joined sees the identity of the space and an invitation
  with "Open in Riung"; `membersOnly: false` shows everything. A backend
  without the route, or a failed check, shows everything as before. New
  `RiungClient.getMembership()` and `RiungMembership`.
- New `RiungActions`, to give `onOpenLink` and `onSignIn` to a widget used on
  its own.
- The member list has a new row: a filled avatar, the name, roles as labels,
  then the join date. Lists have a thin line between rows.
- Announcement bodies and event descriptions are shown as formatted text.
  Markdown marks and escapes such as `\.` no longer appear.
- After a 503 the retry button waits for `Retry-After`.
- A refresh that fails keeps what is on screen.
- An error of the backend other than 401, 404 and 503 shows a neutral message
  that no longer blames the connection.
- Long titles are cut with an ellipsis. The canceled mark of an event moved
  under its time. Content is at most 720 px wide on a tablet.
- **Changed:** English is now the default language. `RiungStrings.of` gives
  Indonesian for an Indonesian locale only. Pass `strings: RiungStrings.id` to
  keep Indonesian in an app without `flutter_localizations`.
- **Changed:** dates are worded by `RiungStrings.months` in 24-hour time, not
  by the `MaterialLocalizations` of the app.
- **Changed:** `RiungStrings` has new required texts. Build your own from
  `RiungStrings.en.copyWith(...)`. The wording of the 401, 404 and 503
  messages changed.

## 0.1.2

- README: use an `https://` address for `baseUrl` in production. No code changes.

## 0.1.1

- Published on pub.dev. No code changes.

## 0.1.0

- First version: models, `RiungClient` and ready-made screens for a space,
  its events, announcements and members.
