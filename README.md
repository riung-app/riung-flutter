# riung_flutter

Ready-made Flutter screens for a [Riung](https://riung.app) space: the space
itself, its events, announcements and members. You do not build any UI. You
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
      ref: v0.1.2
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
  MaterialPageRoute(builder: (_) => RiungSpaceDetail(client: riung)),
);
```

Create the client once and reuse it. Call `riung.close()` when it is no longer
needed.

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

Every widget is a full screen with loading, empty and error states. The error
state has a retry button.

| Widget | Shows |
| --- | --- |
| `RiungSpaceDetail(client:)` | Cover, logo, name, summary and place, then upcoming events, announcements and members, each with "see all". |
| `RiungEventList(client:)` | All events, newest first. A canceled event stays in the list, marked. |
| `RiungEventDetail(client:, eventId:)` | One event. |
| `RiungAnnouncementList(client:)` | All announcements, pinned first. |
| `RiungAnnouncementDetail(client:, announcementId:)` | One announcement. |
| `RiungMemberList(client:)` | Member directory: name, roles and join date. No email address or phone number. |

Options:

- `showMembers: false` on `RiungSpaceDetail` leaves the member section out.
- `showAppBar: false` on any widget removes its app bar, to embed it in a tab
  or under your own app bar.
- `onEventTap` and `onAnnouncementTap` let your own router open the detail.
  Without them the widget pushes a `MaterialPageRoute` on the nearest
  `Navigator`.
- `strings:` replaces the built-in texts.

Lists load 20 rows, load the next page near the end, and refresh when pulled
down. Event times are shown in the local time of the device, with the date.

## Theming

The widgets read `Theme.of(context)` only: color scheme, text theme and shapes.
There are no brand colors, no logo and no fonts in this package, so the screens
look like the rest of your app in light and dark mode.

## Language

Texts follow the locale of your app (`Localizations.localeOf(context)`):
English for an English locale, Indonesian for every other locale. No
localization delegate is needed.

A Flutter app without `flutter_localizations` always runs in `en_US`, so it
gets English. For Indonesian in such an app, pass the texts yourself:

```dart
RiungSpaceDetail(client: riung, strings: RiungStrings.id)
```

`strings:` also takes a `RiungStrings` object with your own wording.

Dates and times are worded by the `MaterialLocalizations` of your app. Add
`GlobalMaterialLocalizations` from `flutter_localizations` to your app if you
want Indonesian month names.

## Use the data without the widgets

```dart
final space = await riung.getSpace();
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

All relative to `baseUrl`, all `GET`. The [`riung-go`](https://github.com/riung-app/riung-go) package
serves exactly these.

| Route | Answer (status 200) |
| --- | --- |
| `/space` | The space object. |
| `/members?limit=&offset=` | A page of members. |
| `/events?limit=&offset=` | A page of events. |
| `/events/{eventId}` | One event. |
| `/announcements?limit=&offset=` | A page of announcements. |
| `/announcements/{announcementId}` | One announcement. |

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
