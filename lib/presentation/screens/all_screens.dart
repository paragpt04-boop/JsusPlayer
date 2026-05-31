import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'package:file_picker/file_picker.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../providers/channels_provider.dart';
import '../../data/models/hive/models_all.dart';

// ─── Series Screen ────────────────────────────────────────────────────────────
class SeriesScreen extends ConsumerStatefulWidget {
  const SeriesScreen({super.key});
  @override
  ConsumerState<SeriesScreen> createState() => _SeriesScreenState();
}

class _SeriesScreenState extends ConsumerState<SeriesScreen> {
  String _search = '';
  final _ctrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final series = ref.watch(seriesChannelsProvider);
    final filtered = series.where((s) =>
      _search.isEmpty || s.name.toLowerCase().contains(_search.toLowerCase())).toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.mainGradient),
        child: SafeArea(child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: ShaderMask(
              shaderCallback: (b) => AppColors.accentGradient.createShader(b),
              child: const Text('📺 Series',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Container(
              decoration: BoxDecoration(color: AppColors.bg3, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.cardBorder)),
              child: TextField(
                controller: _ctrl,
                onChanged: (v) => setState(() => _search = v),
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Buscar serie...',
                  hintStyle: TextStyle(color: AppColors.textMuted),
                  prefixIcon: Icon(Icons.search, color: AppColors.textMuted),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('Sin series', style: TextStyle(color: AppColors.textMuted)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final s = filtered[i];
                      return GestureDetector(
                        onTap: () => context.push(AppRoutes.player, extra: {
                          'url': s.streamUrl, 'title': s.name, 'type': 'series',
                        }),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.cardBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.cardBorder, width: 0.5),
                          ),
                          child: Row(children: [
                            Container(
                              width: 42, height: 42,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [AppColors.accent, AppColors.accentBlue]),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.tv, color: Colors.white, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(s.name, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                                maxLines: 2, overflow: TextOverflow.ellipsis),
                              if (s.group != null) Text(s.group!, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                            ])),
                            const Icon(Icons.play_circle_outline, color: AppColors.accent, size: 28),
                          ]),
                        ),
                      );
                    },
                  ),
          ),
        ])),
      ),
    );
  }
}

// ─── Search Screen ────────────────────────────────────────────────────────────
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _ctrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(searchResultsProvider);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.mainGradient),
        child: SafeArea(child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(color: AppColors.bg3, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.accent.withOpacity(0.4))),
              child: TextField(
                controller: _ctrl,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Buscar canales, películas, series...',
                  hintStyle: const TextStyle(color: AppColors.textMuted),
                  prefixIcon: const Icon(Icons.search, color: AppColors.accent),
                  suffixIcon: _ctrl.text.isNotEmpty ? IconButton(
                    icon: const Icon(Icons.clear, color: AppColors.textMuted),
                    onPressed: () { _ctrl.clear(); ref.read(searchQueryProvider.notifier).state = ''; setState(() {}); },
                  ) : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onChanged: (v) { ref.read(searchQueryProvider.notifier).state = v; setState(() {}); },
              ),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.search, color: AppColors.textMuted, size: 64),
                    const SizedBox(height: 16),
                    Text(_ctrl.text.isEmpty ? 'Escribe para buscar' : 'Sin resultados',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
                  ]))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: results.length,
                    itemBuilder: (_, i) {
                      final ch = results[i];
                      final icon = ch.type == 'live' ? Icons.live_tv : ch.type == 'movie' ? Icons.movie : Icons.tv;
                      return ListTile(
                        leading: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [AppColors.accent, AppColors.accentBlue]),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(icon, color: Colors.white, size: 20),
                        ),
                        title: Text(ch.name, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14)),
                        subtitle: Text('${ch.type.toUpperCase()} • ${ch.group ?? ''}',
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                        trailing: const Icon(Icons.play_arrow, color: AppColors.accent),
                        onTap: () => context.push(AppRoutes.player, extra: {
                          'url': ch.streamUrl, 'title': ch.name, 'type': ch.type,
                        }),
                      );
                    },
                  ),
          ),
        ])),
      ),
    );
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
}

// ─── Favorites Screen ─────────────────────────────────────────────────────────
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(gradient: AppColors.mainGradient),
      child: const SafeArea(child: Center(
        child: Text('Sin favoritos aún', style: TextStyle(color: AppColors.textSecondary)),
      )),
    ),
  );
}

// ─── Profiles Screen ──────────────────────────────────────────────────────────
class ProfilesScreen extends StatelessWidget {
  const ProfilesScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(gradient: AppColors.mainGradient),
      child: const SafeArea(child: Center(
        child: Text('Perfiles próximamente', style: TextStyle(color: AppColors.textSecondary)),
      )),
    ),
  );
}

// ─── History Screen ───────────────────────────────────────────────────────────
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(gradient: AppColors.mainGradient),
      child: const SafeArea(child: Center(
        child: Text('Sin historial aún', style: TextStyle(color: AppColors.textSecondary)),
      )),
    ),
  );
}

// ─── Pin Screen ───────────────────────────────────────────────────────────────
class PinScreen extends StatelessWidget {
  final String mode;
  const PinScreen({super.key, this.mode = 'verify'});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(gradient: AppColors.mainGradient),
      child: const SafeArea(child: Center(
        child: Text('Control Parental próximamente', style: TextStyle(color: AppColors.textSecondary)),
      )),
    ),
  );
}

// ─── Settings Screen ──────────────────────────────────────────────────────────
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(playlistsProvider);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.mainGradient),
        child: SafeArea(child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                onPressed: () => context.pop(),
              ),
              ShaderMask(
                shaderCallback: (b) => AppColors.accentGradient.createShader(b),
                child: const Text('⚙️ Configuración',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
              ),
            ]),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.symmetric(horizontal: 16), children: [
              _SectionTitle('FUENTES'),
              ...playlists.map((p) => _PlaylistTile(playlist: p, ref: ref)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => context.push(AppRoutes.addSource),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.accent.withOpacity(0.4)),
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.accent.withOpacity(0.05),
                  ),
                  child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.add, color: AppColors.accent),
                    SizedBox(width: 8),
                    Text('Agregar fuente', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700)),
                  ]),
                ),
              ),
              const SizedBox(height: 24),
              _SectionTitle('CUENTA'),
              _SettingTile(icon: Icons.people_outline, label: 'Perfiles', color: AppColors.accent,
                onTap: () => context.push(AppRoutes.profiles)),
              _SettingTile(icon: Icons.history, label: 'Historial', color: AppColors.green,
                onTap: () => context.push(AppRoutes.history)),
              _SettingTile(icon: Icons.favorite_border, label: 'Favoritos', color: AppColors.red,
                onTap: () => context.push(AppRoutes.favorites)),
              const SizedBox(height: 24),
              _SectionTitle('INFO'),
              const _SettingTile(icon: Icons.info_outline, label: 'Versión 1.0.0', color: AppColors.textMuted),
              const SizedBox(height: 40),
            ]),
          ),
        ])),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
    child: Text(title, style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
  );
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  const _SettingTile({required this.icon, required this.label, required this.color, this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.cardBorder, width: 0.5)),
      child: Row(children: [
        Container(width: 36, height: 36,
          decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 20)),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14))),
        if (onTap != null) const Icon(Icons.chevron_right, color: AppColors.textMuted),
      ]),
    ),
  );
}

class _PlaylistTile extends StatelessWidget {
  final PlaylistHive playlist;
  final WidgetRef ref;
  const _PlaylistTile({required this.playlist, required this.ref});
  @override
  Widget build(BuildContext context) {
    final icon = playlist.type == 'xtream' ? Icons.cloud_outlined : playlist.type == 'm3u_file' ? Icons.folder_outlined : Icons.link;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.cardBorder, width: 0.5)),
      child: Row(children: [
        Container(width: 36, height: 36,
          decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: AppColors.accent, size: 20)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(playlist.name, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
          Text('${playlist.channelCount} canales', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
        ])),
        PopupMenuButton(
          icon: const Icon(Icons.more_vert, color: AppColors.textMuted),
          color: AppColors.bg2,
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'refresh', child: Text('Actualizar', style: TextStyle(color: Colors.white))),
            const PopupMenuItem(value: 'delete', child: Text('Eliminar', style: TextStyle(color: Colors.red))),
          ],
          onSelected: (v) async {
            if (v == 'refresh') await ref.read(channelsProvider.notifier).loadPlaylist(playlist);
            else if (v == 'delete') {
              await ref.read(playlistsProvider.notifier).deletePlaylist(playlist.id);
              await ref.read(channelsProvider.notifier).deletePlaylistChannels(playlist.id);
            }
          },
        ),
      ]),
    );
  }
}

// ─── Add Source Screen ────────────────────────────────────────────────────────
class AddSourceScreen extends ConsumerStatefulWidget {
  final String initialTab;
  const AddSourceScreen({super.key, this.initialTab = 'm3u'});
  @override
  ConsumerState<AddSourceScreen> createState() => _AddSourceScreenState();
}

class _AddSourceScreenState extends ConsumerState<AddSourceScreen> with SingleTickerProviderStateMixin {
  late final TabController _tab;
  bool _loading = false;
  String? _error;
  double _progress = 0;

  final _nameCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  final _epgCtrl = TextEditingController();
  final _xtNameCtrl = TextEditingController();
  final _xtHostCtrl = TextEditingController();
  final _xtUserCtrl = TextEditingController();
  final _xtPassCtrl = TextEditingController();
  final _fileNameCtrl = TextEditingController();
  String? _filePath;
  int _updateInterval = 24;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this,
      initialIndex: ['m3u', 'file', 'xtream'].indexOf(widget.initialTab));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.mainGradient),
        child: SafeArea(child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 16, 0),
            child: Row(children: [
              IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary), onPressed: () => context.pop()),
              ShaderMask(
                shaderCallback: (b) => AppColors.accentGradient.createShader(b),
                child: const Text('Agregar fuente', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
              ),
            ]),
          ),
          TabBar(
            controller: _tab,
            indicatorColor: AppColors.accent,
            labelColor: AppColors.accent,
            unselectedLabelColor: AppColors.textMuted,
            tabs: const [Tab(text: 'M3U URL'), Tab(text: 'Archivo'), Tab(text: 'Xtream')],
          ),
          Expanded(
            child: TabBarView(controller: _tab, children: [
              _buildM3uTab(),
              _buildFileTab(),
              _buildXtreamTab(),
            ]),
          ),
        ])),
      ),
    );
  }

  Widget _buildM3uTab() => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(children: [
      _field('Nombre', _nameCtrl, 'Mi lista IPTV'),
      const SizedBox(height: 14),
      _field('URL M3U', _urlCtrl, 'http://servidor.com/lista.m3u', keyboard: TextInputType.url),
      const SizedBox(height: 14),
      _field('URL EPG (opcional)', _epgCtrl, 'http://servidor.com/epg.xml', keyboard: TextInputType.url),
      const SizedBox(height: 16),
      Row(children: [
        const Text('Auto-actualizar', style: TextStyle(color: AppColors.textPrimary)),
        const Spacer(),
        DropdownButton<int>(
          value: _updateInterval,
          dropdownColor: AppColors.bg2,
          style: const TextStyle(color: AppColors.textPrimary),
          items: const [
            DropdownMenuItem(value: 12, child: Text('12h')),
            DropdownMenuItem(value: 24, child: Text('24h')),
            DropdownMenuItem(value: 48, child: Text('48h')),
            DropdownMenuItem(value: 0, child: Text('Manual')),
          ],
          onChanged: (v) => setState(() => _updateInterval = v ?? 24),
        ),
      ]),
      const SizedBox(height: 24),
      if (_error != null) _errorBox(),
      if (_loading) _progressBox(),
      if (!_loading) _submitBtn('Agregar lista M3U', _submitM3u),
    ]),
  );

  Widget _buildFileTab() => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(children: [
      _field('Nombre', _fileNameCtrl, 'Mi lista local'),
      const SizedBox(height: 16),
      GestureDetector(
        onTap: _pickFile,
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            color: AppColors.bg3,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _filePath != null ? AppColors.accent : AppColors.cardBorder),
          ),
          child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(_filePath != null ? Icons.check_circle : Icons.upload_file,
              color: _filePath != null ? AppColors.accent : AppColors.textMuted, size: 32),
            const SizedBox(height: 8),
            Text(_filePath != null ? _filePath!.split('/').last : 'Seleccionar archivo .m3u',
              style: TextStyle(color: _filePath != null ? AppColors.textPrimary : AppColors.textMuted, fontSize: 13)),
          ])),
        ),
      ),
      const SizedBox(height: 24),
      if (_error != null) _errorBox(),
      if (_loading) _progressBox(),
      if (!_loading) _submitBtn('Agregar desde archivo', _submitFile),
    ]),
  );

  Widget _buildXtreamTab() => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(children: [
      _field('Nombre', _xtNameCtrl, 'Mi panel Xtream'),
      const SizedBox(height: 14),
      _field('URL servidor', _xtHostCtrl, 'http://servidor.com:8080', keyboard: TextInputType.url),
      const SizedBox(height: 14),
      _field('Usuario', _xtUserCtrl, 'usuario'),
      const SizedBox(height: 14),
      _field('Contraseña', _xtPassCtrl, '••••••••', obscure: true),
      const SizedBox(height: 24),
      if (_error != null) _errorBox(),
      if (_loading) _progressBox(),
      if (!_loading) _submitBtn('Conectar Xtream', _submitXtream),
    ]),
  );

  Widget _field(String label, TextEditingController ctrl, String hint,
      {TextInputType keyboard = TextInputType.text, bool obscure = false}) =>
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
      const SizedBox(height: 6),
      Container(
        decoration: BoxDecoration(color: AppColors.bg3, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.cardBorder)),
        child: TextField(
          controller: ctrl, keyboardType: keyboard, obscureText: obscure,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(hintText: hint, hintStyle: const TextStyle(color: AppColors.textMuted), border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
        ),
      ),
    ]);

  Widget _errorBox() => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: AppColors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.red.withOpacity(0.3))),
    child: Row(children: [
      const Icon(Icons.error_outline, color: AppColors.red, size: 18),
      const SizedBox(width: 8),
      Expanded(child: Text(_error!, style: const TextStyle(color: AppColors.red, fontSize: 13))),
    ]),
  );

  Widget _progressBox() => Column(children: [
    ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: _progress > 0 ? _progress : null,
        backgroundColor: AppColors.bg3,
        valueColor: const AlwaysStoppedAnimation(AppColors.accent),
        minHeight: 6,
      ),
    ),
    const SizedBox(height: 10),
    Text(_progress > 0 ? 'Cargando... ${(_progress * 100).toInt()}%' : 'Procesando...',
      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
    const SizedBox(height: 16),
  ]);

  Widget _submitBtn(String label, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.accent, AppColors.accentBlue]),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: AppColors.accent.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Text(label, textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
    ),
  );

  Future<void> _pickFile() async {
    final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['m3u', 'm3u8', 'txt']);
    if (r != null && r.files.isNotEmpty) setState(() => _filePath = r.files.first.path);
  }

  Future<void> _submitM3u() async {
    if (_nameCtrl.text.isEmpty || _urlCtrl.text.isEmpty) { setState(() => _error = 'Completa nombre y URL'); return; }
    setState(() { _loading = true; _error = null; });
    try {
      final p = PlaylistHive(id: const Uuid().v4(), name: _nameCtrl.text.trim(), type: 'm3u_url',
        url: _urlCtrl.text.trim(), epgUrl: _epgCtrl.text.trim().isEmpty ? null : _epgCtrl.text.trim(),
        updateInterval: _updateInterval, autoUpdate: _updateInterval > 0);
      await ref.read(playlistsProvider.notifier).addPlaylist(p);
      await ref.read(channelsProvider.notifier).loadPlaylist(p,
        onProgress: (l, t) { if (t > 0) setState(() => _progress = l / t); });
      if (mounted) context.pop();
    } catch (e) { setState(() { _error = e.toString(); _loading = false; }); }
  }

  Future<void> _submitFile() async {
    if (_filePath == null) { setState(() => _error = 'Selecciona un archivo'); return; }
    setState(() { _loading = true; _error = null; });
    try {
      final p = PlaylistHive(id: const Uuid().v4(),
        name: _fileNameCtrl.text.trim().isEmpty ? _filePath!.split('/').last : _fileNameCtrl.text.trim(),
        type: 'm3u_file', localPath: _filePath, autoUpdate: false);
      await ref.read(playlistsProvider.notifier).addPlaylist(p);
      await ref.read(channelsProvider.notifier).loadPlaylist(p);
      if (mounted) context.pop();
    } catch (e) { setState(() { _error = e.toString(); _loading = false; }); }
  }

  Future<void> _submitXtream() async {
    if (_xtNameCtrl.text.isEmpty || _xtHostCtrl.text.isEmpty || _xtUserCtrl.text.isEmpty || _xtPassCtrl.text.isEmpty) {
      setState(() => _error = 'Completa todos los campos'); return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final p = PlaylistHive(id: const Uuid().v4(), name: _xtNameCtrl.text.trim(), type: 'xtream',
        xtreamHost: _xtHostCtrl.text.trim(), xtreamUser: _xtUserCtrl.text.trim(),
        xtreamPass: _xtPassCtrl.text.trim(), autoUpdate: true, updateInterval: 24);
      await ref.read(playlistsProvider.notifier).addPlaylist(p);
      await ref.read(channelsProvider.notifier).loadPlaylist(p);
      if (mounted) context.pop();
    } catch (e) { setState(() { _error = e.toString(); _loading = false; }); }
  }

  @override
  void dispose() {
    _tab.dispose(); _nameCtrl.dispose(); _urlCtrl.dispose(); _epgCtrl.dispose();
    _xtNameCtrl.dispose(); _xtHostCtrl.dispose(); _xtUserCtrl.dispose();
    _xtPassCtrl.dispose(); _fileNameCtrl.dispose();
    super.dispose();
  }
}
