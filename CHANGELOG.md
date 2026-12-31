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
