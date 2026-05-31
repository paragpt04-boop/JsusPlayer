import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../providers/channels_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final channelsAsync = ref.watch(allChannelsProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.mainGradient),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // ── Header ───────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      // Logo + nombre
                      Container(
                        width: 38, height: 38,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [BoxShadow(color: AppColors.accent.withOpacity(0.5), blurRadius: 12)],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset('assets/icon/app_icon.png', fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              decoration: const BoxDecoration(gradient: AppColors.accentGradient),
                              child: const Icon(Icons.play_arrow, color: Colors.white, size: 22),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ShaderMask(
                        shaderCallback: (b) => AppColors.accentGradient.createShader(b),
                        child: const Text('JsusPlayer',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.search, color: AppColors.textSecondary),
                        onPressed: () => context.go(AppRoutes.search),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, color: AppColors.accent),
                        onPressed: () => context.push(AppRoutes.addSource),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Content ──────────────────────────────────────────────
              channelsAsync.when(
                loading: () => SliverToBoxAdapter(child: _buildSkeleton()),
                error: (e, _) => SliverToBoxAdapter(child: _buildEmpty(context)),
                data: (channels) {
                  if (channels.isEmpty) return SliverToBoxAdapter(child: _buildEmpty(context));

                  final live = channels.where((c) => c.type == 'live').toList();
                  final movies = channels.where((c) => c.type == 'movie').toList();
                  final series = channels.where((c) => c.type == 'series').toList();

                  return SliverList(
                    delegate: SliverChildListDelegate([
                      const SizedBox(height: 16),

                      // Featured banner
                      if (movies.isNotEmpty || live.isNotEmpty)
                        _FeaturedBanner(items: [...movies.take(5), ...live.take(3)]),

                      const SizedBox(height: 20),

                      // Live TV
                      if (live.isNotEmpty) ...[
                        _SectionHeader(title: '📡 TV en Vivo', onSeeAll: () => context.go(AppRoutes.liveTV)),
                        _HorizontalRow(channels: live.take(15).toList(), posterMode: false),
                        const SizedBox(height: 8),
                      ],

                      // Movies
                      if (movies.isNotEmpty) ...[
                        _SectionHeader(title: '🎬 Películas', onSeeAll: () => context.go(AppRoutes.movies)),
                        _HorizontalRow(channels: movies.take(15).toList(), posterMode: true),
                        const SizedBox(height: 8),
                      ],

                      // Series
                      if (series.isNotEmpty) ...[
                        _SectionHeader(title: '📺 Series', onSeeAll: () => context.go(AppRoutes.series)),
                        _HorizontalRow(channels: series.take(15).toList(), posterMode: true),
                        const SizedBox(height: 8),
                      ],

                      const SizedBox(height: 80),
                    ]),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.7,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.bg3, AppColors.bg4]),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: const Icon(Icons.tv_off, color: AppColors.textMuted, size: 48),
            ),
            const SizedBox(height: 24),
            const Text('Sin listas configuradas',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Agrega tu primera lista M3U o panel Xtream',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.accent, AppColors.accentBlue]),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: AppColors.accent.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8))],
              ),
              child: ElevatedButton.icon(
                onPressed: () => context.push(AppRoutes.addSource),
                icon: const Icon(Icons.add),
                label: const Text('Agregar fuente', style: TextStyle(fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeleton() {
    return Shimmer.fromColors(
      baseColor: AppColors.bg2,
      highlightColor: AppColors.bg3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 200, margin: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(height: 18, width: 140, color: Colors.white),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 5,
              itemBuilder: (_, __) => Container(
                width: 100, margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Featured Banner ──────────────────────────────────────────────────────────
class _FeaturedBanner extends StatefulWidget {
  final List items;
  const _FeaturedBanner({required this.items});
  @override
  State<_FeaturedBanner> createState() => _FeaturedBannerState();
}

class _FeaturedBannerState extends State<_FeaturedBanner> {
  final _ctrl = PageController();
  int _current = 0;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 4), _autoScroll);
  }

  void _autoScroll() {
    if (!mounted) return;
    final next = (_current + 1) % widget.items.length;
    _ctrl.animateToPage(next, duration: const Duration(milliseconds: 600), curve: Curves.easeInOut);
    Future.delayed(const Duration(seconds: 4), _autoScroll);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 210,
          child: PageView.builder(
            controller: _ctrl,
            onPageChanged: (i) => setState(() => _current = i),
            itemCount: widget.items.length,
            itemBuilder: (context, i) {
              final item = widget.items[i];
              return GestureDetector(
                onTap: () => context.push(AppRoutes.player, extra: {
                  'url': item.streamUrl, 'title': item.name, 'type': item.type,
                }),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.cardBorder, width: 0.5),
                    boxShadow: [BoxShadow(color: AppColors.accent.withOpacity(0.2), blurRadius: 20)],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        item.logo != null
                            ? CachedNetworkImage(imageUrl: item.logo!, fit: BoxFit.cover,
                                errorWidget: (_, __, ___) => Container(decoration: const BoxDecoration(gradient: AppColors.mainGradient)))
                            : Container(decoration: const BoxDecoration(gradient: AppColors.mainGradient)),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter, end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black.withOpacity(0.85)],
                              stops: const [0.4, 1.0],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 16, right: 16, bottom: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(colors: [AppColors.accent, AppColors.accentBlue]),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    item.type == 'live' ? '● EN VIVO' : item.type == 'movie' ? 'PELÍCULA' : 'SERIE',
                                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                if (item.year != null) ...[
                                  const SizedBox(width: 8),
                                  Text(item.year!, style: const TextStyle(color: Colors.white60, fontSize: 11)),
                                ],
                              ]),
                              const SizedBox(height: 6),
                              Text(item.name,
                                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                                maxLines: 1, overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 10),
                              Row(children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                                    Icon(Icons.play_arrow, color: Colors.black, size: 18),
                                    SizedBox(width: 4),
                                    Text('Reproducir', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700, fontSize: 13)),
                                  ]),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.white24),
                                  ),
                                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                                    Icon(Icons.add, color: Colors.white, size: 16),
                                    SizedBox(width: 4),
                                    Text('Mi lista', style: TextStyle(color: Colors.white, fontSize: 13)),
                                  ]),
                                ),
                              ]),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.items.length, (i) => AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: _current == i ? 18 : 6,
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              gradient: _current == i ? const LinearGradient(colors: [AppColors.accent, AppColors.accentBlue]) : null,
              color: _current == i ? null : Colors.white24,
              borderRadius: BorderRadius.circular(3),
            ),
          )),
        ),
      ],
    );
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
}

// ─── Section Header ───────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;
  const _SectionHeader({required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
    child: Row(
      children: [
        Expanded(child: Text(title,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700))),
        if (onSeeAll != null)
          GestureDetector(
            onTap: onSeeAll,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.accent.withOpacity(0.5)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('Ver todo', style: TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ),
      ],
    ),
  );
}

// ─── Horizontal Row ───────────────────────────────────────────────────────────
class _HorizontalRow extends StatelessWidget {
  final List channels;
  final bool posterMode;
  const _HorizontalRow({required this.channels, required this.posterMode});

  @override
  Widget build(BuildContext context) {
    final h = posterMode ? 160.0 : 110.0;
    final w = posterMode ? 110.0 : 150.0;
    return SizedBox(
      height: h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: channels.length,
        itemBuilder: (context, i) {
          final ch = channels[i];
          return GestureDetector(
            onTap: () => context.push(AppRoutes.player, extra: {
              'url': ch.streamUrl, 'title': ch.name, 'type': ch.type,
            }),
            child: Container(
              width: w,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder, width: 0.5),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 8)],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ch.logo != null
                        ? CachedNetworkImage(imageUrl: ch.logo!, fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => _PlaceholderCard(name: ch.name))
                        : _PlaceholderCard(name: ch.name),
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
                        child: Text(ch.name,
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
                          maxLines: 2, overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    if (ch.type == 'live')
                      Positioned(
                        top: 6, right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
                          child: const Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PlaceholderCard extends StatelessWidget {
  final String name;
  const _PlaceholderCard({required this.name});
  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(gradient: AppColors.mainGradient),
    child: Center(child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.live_tv, color: AppColors.textMuted, size: 28),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(name, style: const TextStyle(color: AppColors.textMuted, fontSize: 9),
            textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
      ],
    )),
  );
}
