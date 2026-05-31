import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../providers/channels_provider.dart';

class MoviesScreen extends ConsumerStatefulWidget {
  const MoviesScreen({super.key});
  @override
  ConsumerState<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends ConsumerState<MoviesScreen> {
  String _selectedCat = 'Todas';
  String _search = '';
  final _searchCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final movies = ref.watch(moviesProvider);
    final categories = ['Todas', ...ref.watch(movieCategoriesProvider)];
    final filtered = movies.where((m) {
      final matchCat = _selectedCat == 'Todas' || m.group == _selectedCat;
      final matchSearch = _search.isEmpty || m.name.toLowerCase().contains(_search.toLowerCase());
      return matchCat && matchSearch;
    }).toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.mainGradient),
        child: SafeArea(child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: ShaderMask(
              shaderCallback: (b) => AppColors.accentGradient.createShader(b),
              child: const Text('🎬 Películas',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Container(
              decoration: BoxDecoration(color: AppColors.bg3, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.cardBorder)),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _search = v),
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Buscar película...',
                  hintStyle: const TextStyle(color: AppColors.textMuted),
                  prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
                  suffixIcon: _search.isNotEmpty ? IconButton(
                    icon: const Icon(Icons.clear, color: AppColors.textMuted),
                    onPressed: () { _searchCtrl.clear(); setState(() => _search = ''); },
                  ) : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              itemBuilder: (_, i) {
                final cat = categories[i];
                final sel = cat == _selectedCat;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCat = cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: sel ? const LinearGradient(colors: [AppColors.accent, AppColors.accentBlue]) : null,
                      color: sel ? null : AppColors.bg3,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: sel ? Colors.transparent : AppColors.cardBorder),
                    ),
                    child: Text(cat, style: TextStyle(
                      color: sel ? Colors.white : AppColors.textSecondary,
                      fontSize: 12, fontWeight: sel ? FontWeight.w700 : FontWeight.normal,
                    )),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('Sin películas', style: TextStyle(color: AppColors.textMuted)))
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3, childAspectRatio: 0.62,
                      crossAxisSpacing: 8, mainAxisSpacing: 8,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final m = filtered[i];
                      return GestureDetector(
                        onTap: () => context.push(AppRoutes.player, extra: {
                          'url': m.streamUrl, 'title': m.name, 'type': 'movie',
                        }),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Stack(fit: StackFit.expand, children: [
                            m.logo != null
                                ? CachedNetworkImage(imageUrl: m.logo!, fit: BoxFit.cover,
                                    placeholder: (_, __) => Shimmer.fromColors(
                                      baseColor: AppColors.bg2, highlightColor: AppColors.bg3,
                                      child: Container(color: Colors.white)),
                                    errorWidget: (_, __, ___) => Container(
                                      decoration: const BoxDecoration(gradient: AppColors.mainGradient),
                                      child: const Icon(Icons.movie, color: AppColors.textMuted, size: 32)))
                                : Container(
                                    decoration: const BoxDecoration(gradient: AppColors.mainGradient),
                                    child: const Icon(Icons.movie, color: AppColors.textMuted, size: 32)),
                            Positioned(
                              bottom: 0, left: 0, right: 0,
                              child: Container(
                                padding: const EdgeInsets.fromLTRB(6, 16, 6, 6),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter, end: Alignment.topCenter,
                                    colors: [Colors.black.withOpacity(0.9), Colors.transparent],
                                  ),
                                ),
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                                  if (m.rating != null) Row(children: [
                                    const Icon(Icons.star, color: Color(0xFFFFD700), size: 10),
                                    const SizedBox(width: 2),
                                    Text(m.rating!.toStringAsFixed(1), style: const TextStyle(color: Color(0xFFFFD700), fontSize: 10)),
                                  ]),
                                  Text(m.name, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
                                    maxLines: 2, overflow: TextOverflow.ellipsis),
                                  if (m.year != null) Text(m.year!, style: const TextStyle(color: Colors.white60, fontSize: 9)),
                                ]),
                              ),
                            ),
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
