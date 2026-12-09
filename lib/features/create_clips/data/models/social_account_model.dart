/// Mirrors an entry from `GET /api/v1/social-accounts`:
/// ```json
/// {
///   "id": "33512a93-...",
///   "platform": "youtube",
///   "platform_user_id": "UCyVscw4w-OTk5QbCSHIkE_A",
///   "handle": "@nocommentary-lo7wg",
///   "channel_name": "No commentary",
///   "subscribers": 13,
///   "connected_at": "2026-10-01T14:02:41.625258Z",
///   "last_synced_at": "2026-10-01T14:02:41.624048Z"
/// }
/// ```
class SocialAccountModel {
  final String id;
  final String platform;
  final String? platformUserId;
  final String? handle;
  final String? channelName;
  final int? subscribers;
  final DateTime? connectedAt;
  final DateTime? lastSyncedAt;

  const SocialAccountModel({
    required this.id,
    required this.platform,
    this.platformUserId,
    this.handle,
    this.channelName,
    this.subscribers,
    this.connectedAt,
    this.lastSyncedAt,
  });

  factory SocialAccountModel.fromJson(Map<String, dynamic> json) {
    return SocialAccountModel(
      id: json['id'] as String,
      platform: json['platform'] as String,
      platformUserId: json['platform_user_id'] as String?,
      handle: json['handle'] as String?,
      channelName: json['channel_name'] as String?,
      subscribers: (json['subscribers'] as num?)?.toInt(),
      connectedAt: _parseDate(json['connected_at']),
      lastSyncedAt: _parseDate(json['last_synced_at']),
    );
  }
}

DateTime? _parseDate(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;
