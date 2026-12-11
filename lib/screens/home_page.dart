import 'dart:async';
import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../models/models.dart';
import '../widgets/kost_card.dart';

class HomePage extends StatefulWidget {
  final void Function(String query, String city, String type) onSearch;
  final VoidCallback onSeeAll;
  final void Function(Kost) onOpenDetail;
  const HomePage({super.key, required this.onSearch, required this.onSeeAll, required this.onOpenDetail});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchCtrl = TextEditingController();
  String _city = 'Semua Kota';
  String _type = 'Semua Tipe';
  final PageController _pageCtrl = PageController(viewportFraction: 0.88);
  int _carouselIndex = 0;
  Timer? _timer;

  List<Kost> get _featured => AppData.instance.kosts.take(4).toList();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageCtrl.hasClients) return;
      final next = (_carouselIndex + 1) % _featured.length;
      _pageCtrl.animateToPage(next, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final compact = MediaQuery.sizeOf(context).width < 700;
    final cities = ['Semua Kota', ...{for (final k in AppData.instance.kosts) k.city}];
    final types = ['Semua Tipe', 'Putra', 'Putri', 'Campur'];
    final recommendations = AppData.instance.kosts.take(6).toList();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero
          Container(
            width: double.infinity,
            padding: compact
                ? const EdgeInsets.fromLTRB(20, 32, 20, 40)
                : const EdgeInsets.fromLTRB(40, 48, 40, 56),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1F6A5A), Color(0xFF3FAE93)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Temukan Kost Impianmu',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 30 : 42,
                        fontWeight: FontWeight.w900,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Cari kost nyaman, aman, dan sesuai budget di berbagai kota Indonesia.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: compact ? 15 : 17,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 24, offset: const Offset(0, 8))],
                      ),
                      child: LayoutBuilder(builder: (context, c) {
                        final wide = c.maxWidth > 800;
                        final searchField = TextField(
                          controller: _searchCtrl,
                          decoration: InputDecoration(
                            hintText: 'Cari nama kost atau lokasi...',
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: const Color(0xFFF5F7F6),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          ),
                          onSubmitted: (_) => _submitSearch(),
                        );
                        final cityDrop = _DropdownBox<String>(
                          value: _city,
                          items: cities,
                          icon: Icons.location_city,
                          onChanged: (v) => setState(() => _city = v!),
                        );
                        final typeDrop = _DropdownBox<String>(
                          value: _type,
                          items: types,
                          icon: Icons.category_outlined,
                          onChanged: (v) => setState(() => _type = v!),
                        );
                        final btn = FilledButton.icon(
                          onPressed: _submitSearch,
                          icon: const Icon(Icons.search),
                          label: const Text('Cari Kost', style: TextStyle(fontWeight: FontWeight.w700)),
                          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                        );
                        if (wide) {
                          return Row(children: [
                            Expanded(flex: 4, child: searchField),
                            const SizedBox(width: 12),
                            Expanded(flex: 2, child: cityDrop),
                            const SizedBox(width: 12),
                            Expanded(flex: 2, child: typeDrop),
                            const SizedBox(width: 12),
                            btn,
                          ]);
                        }
                        return Column(children: [
                          searchField,
                          const SizedBox(height: 10),
                          Row(children: [Expanded(child: cityDrop), const SizedBox(width: 10), Expanded(child: typeDrop)]),
                          const SizedBox(height: 10),
                          SizedBox(width: double.infinity, child: btn),
                        ]);
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Carousel
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 36, 24, 0),
                child: Column(
                  children: [
                    _SectionHeader(
                      title: 'Kost Pilihan',
                      subtitle: 'Rekomendasi terbaik untuk kamu',
                      action: TextButton.icon(onPressed: widget.onSeeAll, icon: const Icon(Icons.arrow_forward), label: const Text('Lihat semua')),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: compact ? 300 : 340,
                      child: PageView.builder(
                        controller: _pageCtrl,
                        itemCount: _featured.length,
                        onPageChanged: (i) => setState(() => _carouselIndex = i),
                        itemBuilder: (context, i) {
                          final k = _featured[i];
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            child: _CarouselCard(kost: k, onTap: () => widget.onOpenDetail(k)),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_featured.length, (i) {
                        final active = i == _carouselIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: active ? 28 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: active ? cs.primary : Colors.grey.shade400,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Keunggulan
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 40),
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: LayoutBuilder(builder: (context, c) {
                  final items = const [
                    _Feature(icon: Icons.verified_outlined, title: 'Terverifikasi', desc: 'Data kost dikelola langsung oleh pemilik terpercaya.'),
                    _Feature(icon: Icons.search, title: 'Pencarian Mudah', desc: 'Filter berdasarkan kota, tipe, dan nama kost dengan cepat.'),
                    _Feature(icon: Icons.savings_outlined, title: 'Sesuai Budget', desc: 'Temukan kost dengan harga transparan sesuai kebutuhanmu.'),
                  ];
                  if (c.maxWidth > 800) {
                    return Row(children: items.map((e) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: e))).toList());
                  }
                  return Column(children: items.map((e) => Padding(padding: const EdgeInsets.only(bottom: 20), child: e)).toList());
                }),
              ),
            ),
          ),

          // Rekomendasi grid
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 40, 24, 48),
                child: Column(
                  children: [
                    _SectionHeader(
                      title: 'Rekomendasi Untukmu',
                      subtitle: 'Pilihan kost populer di berbagai kota',
                      action: TextButton.icon(onPressed: widget.onSeeAll, icon: const Icon(Icons.arrow_forward), label: const Text('Lihat semua')),
                    ),
                    const SizedBox(height: 18),
                    LayoutBuilder(builder: (context, c) {
                      int cols = 3;
                      if (c.maxWidth < 900) cols = 2;
                      if (c.maxWidth < 600) cols = 1;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: recommendations.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                          childAspectRatio: cols == 1 ? 0.82 : (cols == 2 ? 0.72 : 0.78),
                        ),
                        itemBuilder: (_, i) => KostCard(kost: recommendations[i], onTap: () => widget.onOpenDetail(recommendations[i])),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),

          // Footer
          Container(
            width: double.infinity,
            color: const Color(0xFF1F2D2A),
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  children: [
                    const Text('Pencarian Kost', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text('Temukan kost terbaik dengan mudah dan cepat.', style: TextStyle(color: Colors.white.withValues(alpha: 0.75))),
                    const SizedBox(height: 14),
                    Text('© 2026 Pencarian Kost. All rights reserved.', style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 12)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _submitSearch() {
    widget.onSearch(_searchCtrl.text.trim(), _city, _type);
  }
}

class _DropdownBox<T> extends StatelessWidget {
  final T value;
  final List<T> items;
  final IconData icon;
  final ValueChanged<T?> onChanged;
  const _DropdownBox({required this.value, required this.items, required this.icon, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: const Color(0xFFF5F7F6), borderRadius: BorderRadius.circular(10)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down),
          items: items.map((e) => DropdownMenuItem<T>(value: e, child: Row(children: [Icon(icon, size: 18, color: Colors.grey.shade700), const SizedBox(width: 8), Flexible(child: Text('$e', overflow: TextOverflow.ellipsis))]))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? action;
  const _SectionHeader({required this.title, required this.subtitle, this.action});

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontSize: compact ? 20 : 26, fontWeight: FontWeight.w800, color: const Color(0xFF1F2D2A))),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(color: Colors.grey.shade700, fontSize: compact ? 13 : 14)),
          ]),
        ),
        if (action != null) action!,
      ],
    );
  }
}

class _CarouselCard extends StatelessWidget {
  final Kost kost;
  final VoidCallback onTap;
  const _CarouselCard({required this.kost, required this.onTap});

  String _formatPrice(int p) {
    final s = p.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final pos = s.length - i;
      buf.write(s[i]);
      if (pos > 1 && pos % 3 == 1) buf.write('.');
    }
    return 'Rp $buf';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              kost.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: Colors.grey.shade300, child: const Icon(Icons.home, size: 60)),
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xAA000000)],
                  stops: [0.35, 1.0],
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white30)),
                    child: Text('Kost ${kost.type}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 10),
                  Text(kost.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.white70, size: 16),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${kost.area}, ${kost.city}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('${_formatPrice(kost.price)}/bulan', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  const _Feature({required this.icon, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: cs.primary, size: 26),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(desc, style: TextStyle(color: Colors.grey.shade700, height: 1.5)),
          ]),
        ),
      ],
    );
  }
}
