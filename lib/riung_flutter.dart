/// Ready-made screens for a Riung space, served through your own backend.
///
/// This package never calls Riung and never holds a Riung API key. It calls
/// the backend of your own app, which holds the key.
library;

export 'src/client.dart';
export 'src/models.dart';
export 'src/strings.dart';
export 'src/widgets/common.dart' show RiungActions;
export 'src/widgets/announcements.dart'
    show RiungAnnouncementDetail, RiungAnnouncementList;
export 'src/widgets/events.dart' show RiungEventDetail, RiungEventList;
export 'src/widgets/members.dart' show RiungMemberList;
export 'src/widgets/posts.dart' show RiungPostDetail, RiungPostList;
export 'src/widgets/space.dart' show RiungSpaceDetail;
export 'src/widgets/space_screen.dart' show RiungNavigation, RiungSpaceScreen;
