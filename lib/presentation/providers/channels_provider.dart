import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../core/services/m3u_parser_service.dart';
import '../../core/services/xtream_service.dart';
import '../../data/models/hive/models_all.dart';

// ─── Playlists ────────────────────────────────────────────────────────────────
final playlistsProvider = StateNotifierProvider<PlaylistsNotifier, List<PlaylistHive>>((ref) {
  return PlaylistsNotifier();
});

class PlaylistsNotifier extends StateNotifier<List<PlaylistHive>> {
  PlaylistsNotifier() : super([]) { _load(); }

  void _load() {
    final box = Hive.box<PlaylistHive>('playlists');
    state = box.values.toList();
  }

  Future<void> addPlaylist(PlaylistHive p) async {
    final box = Hive.box<PlaylistHive>('playlists');
    await box.put(p.id, p);
    state = box.values.toList();
  }

  Future<void> deletePlaylist(String id) async {
    final box = Hive.box<PlaylistHive>('playlists');
    await box.delete(id);
    state = box.values.toList();
  }
}

// ─── Channels ─────────────────────────────────────────────────────────────────
final channelsProvider = StateNotifierProvider<ChannelsNotifier, AsyncValue<List<ChannelHive>>>((ref) {
  return ChannelsNotifier(ref);
});

final allChannelsProvider = Provider<AsyncValue<List<ChannelHive>>>((ref) {
  return ref.watch(channelsProvider);
});

final liveChannelsProvider = Provider<List<ChannelHive>>((ref) {
  return ref.watch(channelsProvider).maybeWhen(
    data: (ch) => ch.where((c) => c.type == 'live').toList(), orElse: () => []);
});

final moviesProvider = Provider<List<ChannelHive>>((ref) {
  return ref.watch(channelsProvider).maybeWhen(
    data: (ch) => ch.where((c) => c.type == 'movie').toList(), orElse: () => []);
});

final seriesChannelsProvider = Provider<List<ChannelHive>>((ref) {
  return ref.watch(channelsProvider).maybeWhen(
    data: (ch) => ch.where((c) => c.type == 'series').toList(), orElse: () => []);
});

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = Provider<List<ChannelHive>>((ref) {
  final query = ref.watch(searchQueryProvider).toLowerCase();
  if (query.isEmpty) return [];
  return ref.watch(channelsProvider).maybeWhen(
    data: (ch) => ch.where((c) =>
      c.name.toLowerCase().contains(query) ||
      (c.group?.toLowerCase().contains(query) ?? false)
    ).take(100).toList(),
    orElse: () => [],
  );
});

final liveCategoriesProvider = Provider<List<String>>((ref) {
  final ch = ref.watch(liveChannelsProvider);
  final cats = ch.map((c) => c.group ?? 'Sin categoría').toSet().toList()..sort();
  return cats;
});

final movieCategoriesProvider = Provider<List<String>>((ref) {
  final ch = ref.watch(moviesProvider);
  final cats = ch.map((c) => c.group ?? 'Sin categoría').toSet().toList()..sort();
  return cats;
});

class ChannelsNotifier extends StateNotifier<AsyncValue<List<ChannelHive>>> {
  final Ref _ref;
  final _m3u = M3uParserService();
  final _xtream = XtreamService();
  final Map<String, List<ChannelHive>> _byPlaylist = {};

  ChannelsNotifier(this._ref) : super(const AsyncValue.loading()) {
    _loadAll();
  }

  List<ChannelHive> get _all => _byPlaylist.values.expand((x) => x).toList();

  void _loadAll() {
    final playlists = Hive.box<PlaylistHive>('playlists').values.toList();
    if (playlists.isEmpty) { state = const AsyncValue.data
