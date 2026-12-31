# riung_flutter

Ready-made Flutter screens for a [Riung](https://riung.app) space: the space
itself, its events, announcements, members and feed. Members can join, post,
react and reply without leaving your app. You do not build any UI. You
drop in a widget and it follows the theme of your app.

## How it is secured

```
your Flutter app  ->  your own backend  ->  Riung
(this package)        (holds the API key)
```

- The Riung API key lives on **your server only**. It is never in the app.
- This package has no Riung address and no API key parameter. It cannot call
  Riung. It calls your backend, with the session token of your own app.
- Your backend checks that token the way it checks every other request, then
  asks Riung with the key. The [`riung-go`](https://github.com/riung-app/riung-go) package does this for
  a Go backend in a few lines.
- Use an `https://` address for `baseUrl` in production. The session token
  of your app travels to your backend with every request. Plain `http://` is
  for a local backend during development only.

## Install

```
flutter pub add riung_flutter
```

Or straight from the repository, pinned to a release tag:

```yaml
dependencies:
  riung_flutter:
    git:
      url: https://github.com/riung-app/riung-flutter.git
      ref: v0.4.0
```

## Show the space

```dart
import 'package:riung_flutter/riung_flutter.dart';

final riung = RiungClient(
  // Where YOUR backend mounts the Riung routes.
  baseUrl: 'https://api.partner.example/riung',
  // The session token of YOUR app, or null when nobody is signed in.
  tokenProvider: () => myAuth.currentToken(),
);

// Anywhere in your app:
Navigator.of(context).push(
  MaterialPageRoute(builder: (_) => RiungSpaceScreen(client: riung)),
);
```

`RiungSpaceScreen` is the whole space behind the floating menu of the Riung
app: Home,
Events, Announcements and Members. Create the client once and reuse it. Call
`riung.close()` when it is no longer needed.

### `tokenProvider`

`tokenProvider` is called before every request, so it can refresh an expired
token first. Its result is sent to your backend as
`Authorization: Bearer <token>`. When it returns `null`, no `Authorization`
header is sent.

```dart
tokenProvider: () async {
  final session = await myAuth.freshSession(); // your own sign-in
  return session?.accessToken;
}
```

Never return a Riung API key here.

## Widgets

| Widget | Shows |
| --- | --- |
| `RiungSpaceScreen(client:)` | The whole space, laid out like a space in the Riung app. Start here. |
| `RiungEventList(client:)` | All events, newest first. A canceled event stays in the list, marked. |
| `RiungEventDetail(client:, eventId:)` | One event, laid out like an event in the Riung app: cover, status, format, date, and the text under "About". |
| `RiungAnnouncementList(client:)` | All announcements, pinned first. |
| `RiungAnnouncementDetail(client:, announcementId:)` | One announcement. |
| `RiungPostList(client:)` | The public posts of the feed, pinned first. |
| `RiungPostDetail(client:, postId:)` | One post, with every image and the numbers of reactions and replies. |
| `RiungMemberList(client:)` | Member directory: name, roles and join date, with a search by name. Loads 20 at a time as it is scrolled. No email address or phone number. |
| `RiungSpaceDetail(client:)` | The space on one scrolling page, without navigation. The first design; prefer `RiungSpaceScreen`. |

`RiungSpaceScreen` has four tabs:

- **Home**: cover, logo, name, place and summary of the space, then its
  feed, or its upcoming events when the feed is closed.
- **Events**, **Announcements**, **Members**: the lists above. A tab loads on
  its first visit and keeps its place afterwards.

Options:

- `showMembers: false` leaves the Members tab (or section) out.
- `onEventTap` and `onAnnouncementTap` let your own router open the detail.
  Without them the widget pushes a `MaterialPageRoute` on the nearest
  `Navigator`.
- `strings:` sets the language or your own texts, see below.
- `showAppBar: false` on a list or detail widget removes its header, to embed
  it in your own screen.
- `navigation: RiungNavigation.top` on `RiungSpaceScreen` puts the menu in a
  row of chips under the header. Use it when your app already has a bottom
  navigation bar, so the user never sees two.
- `onOpenLink` and `onSignIn` on `RiungSpaceScreen`, see "Open in Riung" and
  "States".

The system back button on a tab other than Home goes to Home first, then
leaves the screen.

### Look

`RiungSpaceScreen` is laid out like a space in the Riung app:

- **Cover first.** Home starts at the top edge of the screen, under the status
  bar, with the cover of the space. A space without a cover gets art in the
  colors of the Riung logo. The logo hangs over the end of the cover.
- **Floating header.** There is no app bar. An X that closes the screen (when
  there is a screen to go back to) and the Riung logo float on glass: over
  the cover on Home, beside the title of the tab elsewhere.
- **Floating menu.** A frosted pill, as wide as its icons and centered, above the content. An idle destination is
  an icon; the active one takes the Riung blue and shows its label.
- **Rows.** A post is a thread row with the avatar on the left; an event
  carries its date up the side; an announcement has a calendar page; a member
  is a name with roles or the join date.

A list or detail widget used on its own, and every screen opened from the
space, keeps a header with a round back arrow, the title and the Riung logo.

### States

Every screen and every tab handles these itself:

| Situation | What the user sees |
| --- | --- |
| Loading | A progress indicator. |
| Nothing to show | A short text, for example "No events yet." |
| No connection or a timeout | "Could not load. Check your connection and try again." and a "Try again" button. |
| 502 or any other error of your backend | "This is not available right now. Try again later." The `error.message` of the backend is never shown. |
| A body that is not the expected JSON | The same neutral message. |
| 401 from your backend | "Sign in to see this community." With `onSignIn`, a "Sign in" button that calls it, and "Try again" under it. |
| 404 | "This is no longer available." |
| 503 | "The service is busy." The button counts down the `Retry-After` of your backend (at most 120 seconds) before it can be pressed. |
| An image that cannot be loaded | A placeholder icon. |
| A very long name or text | Titles are cut with an ellipsis, bodies wrap. |

Lists load 20 rows, load the next page near the end, and refresh when pulled
down. Home refreshes when pulled down too. When a refresh fails, what is
already on screen stays. Event times are shown in the local
time of the device, with the date. The layouts hold on a 320 px wide screen
with text scaled to 200 %, in light and dark mode.

Announcement bodies and event descriptions are written in Markdown on Riung.
The widgets show bold, italic, headings, bullets and quotes, and drop the rest
of the marks. Tables are shown as plain lines.

### The Riung logo

The header of every screen carries the Riung logo. A tap opens a sheet that
tells the user what Riung is, that the data comes from the space of the
community on Riung and is read through the server of your app, and that what
the user does here shows in the space under their name. The logo and the sheet are part of the package; there is
nothing to set up.

### Open in Riung

The "What is Riung?" sheet behind the Riung logo and the "not joined yet"
state offer "Open in Riung". The identity of the space does not. Events, announcements and posts are shown whole
in your app and do not send the user away. The package has no dependency for opening links,
so it hands the address to your app:

```dart
RiungSpaceScreen(
  client: riung,
  onOpenLink: (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
  onSignIn: () => context.push('/login'),
)
```

Open the link in the system browser or as an external application, as above.
Do **not** open it in a web view inside your app: a web view never hands the
link to the Riung app.

You do not have to check whether the Riung app is installed. On a phone that
has it, the system opens the app on that space or event. On any other, the
browser opens the same page, which offers the app.

The address is the `url` of the space. When the data has no `url` (a private
space, or a backend that does not send it yet) the address is
`https://riung.app/app`, which opens the app, or its store page on a phone
without it. The package never builds a link from a slug or an ID. The `url`
of an event, an announcement or a post is on its model, for your own use.

Without `onOpenLink` there is no button. The address is shown as text with a
"Copy link" button.

To use a list or detail widget on its own with the same actions, wrap it:

```dart
RiungActions(
  onOpenLink: (uri) => launchUrl(uri),
  onSignIn: () => context.push('/login'),
  child: RiungMemberList(client: riung),
)
```

### Feed

Home shows one of two things under the identity of the space:

- **The feed**, when the space shows it to the public (`feed_open` of
  `/space` is true): public posts, pinned first, loaded page by page. An open
  feed without posts says "No posts yet."
- **Upcoming events**, when the feed is closed, when your backend does not
  send `feed_open`, or when it cannot serve `/posts` (404, or 502 for a key
  without the scope). `/posts` is not called when `feed_open` is false.

A post shows the name of its author, its text, images and the numbers of
reactions and replies. The post screen lists the published replies, oldest
first (the first 100). A backend without `/posts/{postId}/replies` shows the
post without them. `onPostTap` replaces the post screen with your own.

### Joining, posting, reacting and replying

```dart
RiungSpaceScreen(client: client, memberActions: true)
```

With `memberActions: true` the user acts in the space without leaving your
app:

- **Join.** The "not joined yet" state carries a "Join space" button. When
  Riung refuses (no Riung account uses the email of the user, or the space
  takes members by application or invitation), the reason is shown with
  "Open in Riung" and "Check again".
- **Post.** A member sees a "What's new?" row on top of the feed. It opens a
  sheet to write a post of up to 5000 characters.
- **React.** The heart under a post turns at once, and goes back with a
  message when the backend says no.
- **Reply.** The post screen has a "Reply" button that opens the same sheet.

In a space that reviews first, a post or reply shows "Pending manager
review" and appears once a manager approves it.

Turn it on only when your backend serves the member actions
(`riung.WithMemberActions()` in riung-go) with a key that has the
`posts:write` and `members:join` scopes, which Riung grants per space. It is
off by default, and then the screens only read.

**What the user does appears in Riung under their own name.** The app sends
the text and nothing about who the user is: your backend takes the verified
email of the user from its own session and Riung acts as the member with
that email. Never send an email from the app for this.

A post or reply list widget used on its own takes the switch from
`RiungActions`:

```dart
RiungActions(
  memberActions: true,
  child: RiungPostDetail(client: client, postId: id),
)
```

Image links of posts stop working about one hour after the answer. Do not
store them. A pull to refresh reads fresh ones, and an image that cannot load
shows a placeholder.

### Members and non-members

When the screen opens, `RiungSpaceScreen` asks your backend once whether the
user is a member of the space (`GET /membership`). Your backend knows who the
user is from the session token; the app sends nothing else.

- **A member** sees everything.
- **Not a member** sees the identity of the space and an invitation to join
  on Riung, with "Open in Riung" and "Check again" (or a "Join space" button
  with `memberActions: true`). The tabs are not loaded.
  With `membersOnly: false` such a user sees everything, with the invitation
  on Home.
- **Unknown** shows everything: your backend does not serve the route (404),
  or the check failed. A failed check never locks a user out.

"Not a member" is one state for every reason: no Riung account, an account
that has not joined, or an email address not yet verified on Riung. The
package cannot tell them apart, on purpose.

This decides what the screen shows and nothing more. It is not access
control: your backend serves the other routes to every user it lets through.

### Known limits

- Home finds upcoming events among the newest 100 occurrences. A space with
  more than 100 occurrences planned ahead may miss the nearest ones on Home.
  The Events tab always has them all.
- The membership check belongs to `RiungSpaceScreen`. A list or detail widget
  used on its own does not ask.

## Theming

The screens of this package wear the look of the Riung app, not the colors of
your theme: white surfaces, ink text and buttons, and the blue of the Riung
logo as the accent. Icons are [HugeIcons](https://pub.dev/packages/hugeicons).

Two things come from your app:

- **Light or dark**: the brightness of your theme picks the light or the dark
  Riung look.
- **Font**: the text uses the font of your theme.

## Language

English and Indonesian are built in. English is the default.

```dart
// Fixed by your app:
RiungSpaceScreen(client: riung, strings: RiungStrings.id)

// Or leave `strings` out to follow the locale of your app: Indonesian for an
// Indonesian locale, English for every other.
RiungSpaceScreen(client: riung)
```

Following the locale needs `flutter_localizations` in your app, because a
Flutter app without it always runs in English. Passing `strings` works in
every app.

Dates are worded by the same `RiungStrings` object, so month names always
match the texts. For your own wording, change what you need:

```dart
RiungSpaceScreen(
  client: riung,
  strings: RiungStrings.en.copyWith(noEvents: 'Nothing planned yet.'),
)
```

## Use the data without the widgets

```dart
final space = await riung.getSpace();
final membership = await riung.getMembership(); // .member, .membership
final events = await riung.listEvents(limit: 20, offset: 0);
final event = await riung.getEvent(events.items.first.id);
```

| Exception | When |
| --- | --- |
| `RiungSignInRequiredException` | 401: the session of your app is missing or expired. |
| `RiungNotFoundException` | 404. |
| `RiungUnavailableException` | 503: try again later, see `retryAfter`. |
| `RiungRequestException` | Anything else, with `statusCode` and `code`. |

All extend `RiungException`. A network failure surfaces as the exception of
`package:http`.

## Routes your backend must serve

All relative to `baseUrl`, all `GET` but the member actions. The [`riung-go`](https://github.com/riung-app/riung-go) package
serves exactly these.

| Route | Answer (status 200) |
| --- | --- |
| `/space` | The space object. |
| `/membership` | Optional. `{"member": true, "membership": {...}}` or `{"member": false, "membership": null}`. Answer 404 when you do not offer it. |
| `/members?limit=&offset=&q=` | A page of members. With `q`, only names that contain it, and `total` counts those. riung-go v0.5.0 does this. |
| `/events?limit=&offset=` | A page of events. |
| `/events/{eventId}` | One event. |
| `/posts?limit=&offset=` | Optional. A page of public posts. |
| `/posts/{postId}` | Optional. One post. |
| `/posts/{postId}/replies?limit=&offset=` | Optional. A page of replies. |
| `/announcements?limit=&offset=` | A page of announcements. |
| `/announcements/{announcementId}` | One announcement. |

Only with `memberActions: true`. The body is JSON, and your backend, not the
app, says who the user is:

| Route | Body | Answer (status 200) |
| --- | --- | --- |
| `POST /posts` | `{"body": "...", "request_id": "<uuid>"}` | `{"id": "...", "status": "published"}` or `"pending_review"` |
| `POST /posts/{postId}/replies` | `{"body": "...", "request_id": "<uuid>"}` | the same |
| `PUT /posts/{postId}/reaction` | `{"reacted": true}` | `{"reacted": true, "reaction_count": 4}` |
| `POST /join` | `{}` | as `/membership` |

With these on, a post carries `reacted` for the user. A refusal the user can
act on has one of the codes `NOT_A_MEMBER` (403), `FORBIDDEN` (403),
`ACCOUNT_NOT_FOUND` (404), `JOIN_NOT_OPEN` (409), `CONTENT_REJECTED` (422).

- The body is the plain data, without an envelope. A page is
  `{"items": [...], "total": n, "limit": n, "offset": n}`; `limit` is 1 to 100.
- Field names and types are those of the Riung Open API (`open.yaml`).
- An error is `{"error": {"code": "...", "message": "..."}}` with status 401,
  404, 422, 502, or 503 with a `Retry-After` header in seconds.

## Example

`example/` runs every screen against a fake in-memory backend:

```bash
cd example
flutter run
```
