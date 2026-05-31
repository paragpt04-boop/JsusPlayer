import 'dart:io';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/hive/models_all.dart';

class M3uParserService {
  static const _uuid = Uuid();
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 120),
  ));

  Future<List<ChannelHive>> parseFromUrl(String url, String playlistId,
      {void Function(int, int)? onProgress}) async {
    final response = await _dio.get<String>(url,
        options: Options(responseType: ResponseType.plain),
        onReceiveProgress: onProgress);
    return _parse(response.data ?? '', playlistId);
  }

  Future<List<ChannelHive>> parseFromFile(String path, String playlistId) async {
    final content = await File(path).readAsString();
    return _parse(content, playlistId);
  }

  List<ChannelHive> _parse(String content, String playlistId) {
    final channels = <ChannelHive>[];
    final lines = content.split('\n');
    if (lines.isEmpty || !lines.first.trim().startsWith('#EXTM3U'))
      throw Exception('Formato M3U inválido');

    String? name, logo, group, tvgId, tvgName, language, country;
    String? description, year, genre, type;
    double? rating;

    for (final raw in lines) {
      final line = raw.trim();
      if (line.isEmpty) continue;

      if (line.startsWith('#EXTINF:')) {
        name = logo = group = tvgId = tvgName = language = country = null;
        description = year = genre = type = null;
        rating = null;

        tvgId = _attr(line, 'tvg-id');
        tvgName = _attr(line, 'tvg-name');
        logo = _attr(line, 'tvg-logo');
        group = _attr(line, 'group-title');
        language = _attr(line, 'tvg-language');
        country = _attr(line, 'tvg-country');
        description = _attr(line, 'tvg-description') ?? _attr(line, 'description');
        year = _attr(line, 'tvg-year') ?? _attr(line, 'year');
        genre = _attr(line, 'tvg-genre') ?? _attr(line, 'genre');
        final r = _attr(line, 'tvg-rating') ?? _attr(line, 'rating');
        if (r != null) rating = double.tryParse(r);
        final ci = line.lastIndexOf(',');
        if (ci != -1 && ci < line.length - 1) name = line.substring(ci + 1).trim();
        type = _detectType(group ?? '', name ?? '');
      } else if (!line.startsWith('#') && line.isNotEmpty && name != null) {
        channels.add(ChannelHive(
          id: _uuid.v4(), name: name, streamUrl: line,
          logo: logo, group: group, tvgId: tvgId, tvgName: tvgName,
          language: language, country: country, description: description,
          year: year, rating: rating, genre: genre,
          type: type ?? 'live', playlistId: playlistId,
        ));
        name = null;
      }
    }
    return channels;
  }

  String? _attr(String line, String key) {
    for (final re in [RegExp('$key="([^"]*)"'), RegExp("$key='([^']*)'")]) {
      final m = re.firstMatch(line);
      if (m != null) return m.group(1);
    }
    return null;
  }

  String _detectType(String group, String name) {
    final g = group.toLowerCase();
    final n = name.toLowerCase();
    if (g.contains('movie') || g.contains('pelicul') || g.contains('vod')) return 'movie';
    if (g.contains('series') || g.contains('serie') || g.contains('season') ||
        n.contains('s01') || n.contains('s02')) return 'series';
    return 'live';
  }
}
