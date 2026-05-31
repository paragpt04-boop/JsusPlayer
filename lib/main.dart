import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/models/hive/models_all.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  final appDir = await getApplicationDocumentsDirectory();
  await Hive.initFlutter(appDir.path);
  Hive.registerAdapter(PlaylistHiveAdapter());
  Hive.registerAdapter(ProfileHiveAdapter());
  Hive.registerAdapter(FavoriteHiveAdapter());
  Hive.registerAdapter(HistoryHiveAdapter());
  Hive.registerAdapter(ChannelHiveAdapter());

  await Hive.openBox<PlaylistHive>('playlists');
  await Hive.openBox<ProfileHive>('profiles');
  await Hive.openBox<FavoriteHive>('favorites');
  await Hive.openBox<HistoryHive>('history');
  await Hive.openBox('settings');

  tz.initializeTimeZones();

  runApp(const ProviderScope(child: JsusPlayerApp()));
}

class JsusPlayerApp extends ConsumerWidget {
  const JsusPlayerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: 'JsusPlayer',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
    );
  }
}
