import 'package:hive/hive.dart';

part 'models_all.g.dart';

@HiveType(typeId: 0)
class ChannelHive extends HiveObject {
  @HiveField(0) String id;
  @HiveField(1) String name;
  @HiveField(2) String streamUrl;
  @HiveField(3) String? logo;
  @HiveField(4) String? group;
  @HiveField(5) String? tvgId;
  @HiveField(6) String? tvgName;
  @HiveField(7) String? language;
  @HiveField(8) String? country;
  @HiveField(9) String? description;
  @HiveField(10) String? year;
  @HiveField(11) double? rating;
  @HiveField(12) String? genre;
  @HiveField(13) String type;
  @HiveField(14) String playlistId;
  @HiveField(15) int? seriesId;
  @HiveField(16) int? seasonNum;
  @HiveField(17) int? episodeNum;
  @HiveField(18) String? episodeTitle;
  @HiveField(19) int? duration;

  ChannelHive({
    required this.id, required this.name, required this.streamUrl,
    this.logo, this.group, this.tvgId, this.tvgName, this.language,
    this.country, this.description, this.year, this.rating, this.genre,
    this.type = 'live', required this.playlistId, this.seriesId,
    this.seasonNum, this.episodeNum, this.episodeTitle, this.duration,
  });
}

@HiveType(typeId: 1)
class PlaylistHive extends HiveObject {
  @HiveField(0) String id;
  @HiveField(1) String name;
  @HiveField(2) String type;
  @HiveField(3) String? url;
  @HiveField(4) String? localPath;
  @HiveField(5) String? xtreamHost;
  @HiveField(6) String? xtreamUser;
  @HiveField(7) String? xtreamPass;
  @HiveField(8) DateTime? lastUpdated;
  @HiveField(9) int updateInterval;
  @HiveField(10) bool autoUpdate;
  @HiveField(11) bool isActive;
  @HiveField(12) int channelCount;
  @HiveField(13) String? epgUrl;

  PlaylistHive({
    required this.id, required this.name, required this.type,
    this.url, this.localPath, this.xtreamHost, this.xtreamUser,
    this.xtreamPass, this.lastUpdated, this.updateInterval = 24,
    this.autoUpdate = true, this.isActive = true,
    this.channelCount = 0, this.epgUrl,
  });
}

@HiveType(typeId: 2)
class ProfileHive extends HiveObject {
  @HiveField(0) String id;
  @HiveField(1) String name;
  @HiveField(2) String? avatar;
  @HiveField(3) String? pin;
  @HiveField(4) bool parentalControl;
  @HiveField(5) bool isDefault;
  @HiveField(6) DateTime createdAt;

  ProfileHive({
    required this.id, required this.name, this.avatar, this.pin,
    this.parentalControl = false, this.isDefault = false,
    required this.createdAt,
  });
}

@HiveType(typeId: 3)
class FavoriteHive extends HiveObject {
  @HiveField(0) String channelId;
  @HiveField(1) String profileId;
  @HiveField(2) DateTime addedAt;
  @HiveField(3) String type;

  FavoriteHive({
    required this.channelId, required this.profileId,
    required this.addedAt, required this.type,
  });
}

@HiveType(typeId: 4)
class HistoryHive extends HiveObject {
  @HiveField(0) String channelId;
  @HiveField(1) String profileId;
  @HiveField(2) DateTime watchedAt;
  @HiveField(3) int positionSeconds;
  @HiveField(4) int? durationSeconds;
  @HiveField(5) String type;

  HistoryHive({
    required this.channelId, required this.profileId,
    required this.watchedAt, this.positionSeconds = 0,
    this.durationSeconds, this.type = 'live',
  });

  double get progress {
    if (durationSeconds == null || durationSeconds == 0) return 0;
    return positionSeconds / durationSeconds!;
  }
}
