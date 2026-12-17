import '../../../core/network/json_contract.dart';

final class MemberNotification {
  const MemberNotification({
    required this.id,
    required this.kind,
    required this.title,
    this.body,
    this.animeId,
    this.episodeId,
    this.webUrl,
    this.readAt,
    required this.createdAt,
  });
  final int id;
  final String kind, title;
  final String? body, webUrl;
  final int? animeId, episodeId;
  final DateTime? readAt;
  final DateTime createdAt;
  factory MemberNotification.fromJson(Json j) => MemberNotification(
    id: integer(j['id']),
    kind: string(j['kind']),
    title: string(j['title']),
    body: optionalString(j['body']),
    animeId: optionalInt(j['anime_id']),
    episodeId: optionalInt(j['episode_id']),
    webUrl: optionalString(j['web_url']),
    readAt: optionalDate(j['read_at']),
    createdAt: DateTime.parse(string(j['created_at'])),
  );
}

final class NotificationInbox {
  const NotificationInbox(this.page, this.unreadCount);
  final Page<MemberNotification> page;
  final int unreadCount;
  factory NotificationInbox.fromJson(Object? raw) => NotificationInbox(
    Page.fromJson(raw, MemberNotification.fromJson),
    integer(object(raw)['unread_count']),
  );
}

final class NotificationPreferences {
  const NotificationPreferences({
    required this.episodes,
    required this.announcements,
    required this.push,
  });
  final bool episodes, announcements, push;
  factory NotificationPreferences.fromJson(Json j) => NotificationPreferences(
    episodes: boolean(j['episode_notifications']),
    announcements: boolean(j['announcement_notifications']),
    push: boolean(j['push_notifications']),
  );
  Json toJson() => {
    'episode_notifications': episodes,
    'announcement_notifications': announcements,
    'push_notifications': push,
  };
}
