import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/hive/models_all.dart';

class XtreamService {
  static const _uuid = Uuid();
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 60),
  ));

  String _base(String host, String user, String pass) {
    final h = host.endsWith('/') ? host : '$host/';
    return '${h}player_api.php?username=$user&password=$pass';
  }

  Future<Map<String, dynamic>> authenticate(String host, String user, String pass) async {
    final res = await _dio.get<String>(_base(host, user, pass),
        options: Options(responseType: ResponseType.plain));
    final data = jsonDecode(res.data ?? '{}');
    if (data['user_info'] == null) throw Exception('Credenciales inválidas');
    return data;
  }

  Future<List<ChannelHive>> getLiveStreams(String host, String user, String pass, String playlistId) async {
    final base = _base(host, user, pass);
    final catRes = await _dio.get<String>('$base&action=get_live_categories',
        options: Options(responseType: ResponseType.plain));
    final catMap = _parseCats(catRes.data ?? '[]');
    final res = await _dio.get<String>('$base&action=get_live_streams',
        options: Options(responseType: ResponseType.plain));
    final list = jsonDecode(res.data ?? '[]') as List;
    return list.map((s) => ChannelHive(
      id: _uuid.v4(), name: s['name'] ?? 'Sin nombre',
      streamUrl: '$host/live/$user/$pass/${s['stream_id']}.ts',
      logo: s['stream_icon'],
      group: catMap[s['category_id']?.toString()] ?? 'Sin categoría',
      tvgId: s['epg_channel_id'], type: 'live', playlistId: playlistId,
    )).toList();
  }

  Future<List<ChannelHive>> getVodStreams(String host, String user, String pass, String playlistId) async {
    final base = _base(host, user, pass);
    final catRes = await _dio.get<String>('$base&action=get_vod_categories',
        options: Options(responseType: ResponseType.plain));
    final catMap = _parseCats(catRes.data ?? '[]');
    final res = await _dio.get<String>('$base&action=get_vod_streams',
        options: Options(responseType: ResponseType.plain));
    final list = jsonDecode(res.data ?? '[]') as List;
    return list.map((v) {
      final ext = v['container_extension'] ?? 'mp4';
      return ChannelHive(
        id: _uuid.v4(), name: v['name'] ?? 'Sin nombre',
        streamUrl: '$host/movie/$user/$pass/${v['stream_id']}.$ext',
        logo: v['stream_icon'],
        group: catMap[v['category_id']?.toString()] ?? 'Sin categoría',
        description: v['plot'], year: v['year'],
        rating: double.tryParse(v['rating']?.toString() ?? ''),
        genre: v['genre'], type: 'movie', playlistId: playlistId,
      );
    }).toList();
  }

  Map<String, String> _parseCats(String json) {
    try {
      final list = jsonDecode(json) as List;
      return {for (var c in list) c['category_id'].toString(): c['category_name'] as String? ?? ''};
    } catch (_) { return {}; }
  }
}
