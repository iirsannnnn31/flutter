import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../models/models.dart';
import '../widgets/kost_card.dart';

class SearchPage extends StatefulWidget {
  final String initialQuery;
  final String initialCity;
  final String initialType;
  final void Function(Kost) onOpenDetail;
  const SearchPage({super.key, this.initialQuery = '', this.initialCity = 'Semua Kota', this.initialType = 'Semua Tipe', required this.onOpenDetail});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late TextEditingController _ctrl;
  late String _city;
  late String _type;
  String _sort = 'Terbaru';
  RangeValues _priceRange = const RangeValues(0, 3000000);

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialQuery);
    _city = widget.initialCity;
    _type = widget.initialType;
  }

  @override
  void didUpdateWidget(covariant SearchPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialQuery != widget.initialQuery || oldWidget.initialCity != widget.initialCity || oldWidget.initialType != widget.initialType) {
      _ctrl.text = widget.initialQuery;
      _city = widget.initialCity;
      _type = widget.initialType;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _formatPrice(num p) {
    final s = p.toInt().toString();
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
    final cs = Theme.of(context).colorScheme;
    final all = AppData.instance.kosts;
    final cities = ['Semua Kota', ...{for (final k in all) k.city}];
    final types = ['Semua Tipe', 'Putra', 'Putri', 'Campur'];
    if (!cities.contains(_city)) _city = 'Semua Kota';
    if (!types.contains(_type)) _type = 'Semua Tipe';

    final q = _ctrl.text.trim().toLowerCase();
    var results = all.where((k) {
      final matchQ = q.isEmpty || k.name.toLowerCase().contains(q) || k.city.toLowerCase().contains(q) || k.area.toLowerCase().contains(q);
      final matchCity = _city == 'Semua Kota' || k.city == _city;
      final matchType = _type == 'Semua Tipe' || k.type == _type;
      final matchPrice = k.price >= _priceRange.start && k.price <= _priceRange.end;
      return matchQ && matchCity && matchType && matchPrice;
    }).toList();

    switch (_sort) {
      case 'Harga Terendah':
        results.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Harga Tertinggi':
        results.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Nama A-Z':
        results.sort((a, b) => a.name.compareTo(b.name));
        break;
      default:
        break;
    }

    return Container(
      color: const Color(0xFFF6F8F7),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1300),
          child: LayoutBuilder(
            builder: (context, c) {
              final narrow = c.maxWidth < 900;
              if (narrow) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _filtersCard(cs, cities, types),
                      const SizedBox(height: 16),
                      _resultsHeader(results.length, narrow: true),
                      const SizedBox(height: 14),
                      _grid(results, shrinkWrap: true),
                    ],
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 290, child: _filtersCard(cs, cities, types)),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _resultsHeader(results.length, narrow: false),
                          const SizedBox(height: 18),
                          Expanded(child: _grid(results, shrinkWrap: false)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _filtersCard(ColorScheme cs, List<String> cities, List<String> types) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.tune, color: cs.primary),
                const SizedBox(width: 8),
                const Text('Filter Pencarian', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Kata kunci', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            TextField(
              controller: _ctrl,
              decoration: InputDecoration(
                hintText: 'Nama / lokasi...',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                filled: true,
                fillColor: const Color(0xFFF7F9F8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            const Text('Kota', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            _drop<String>(value: _city, items: cities, onChanged: (v) => setState(() => _city = v!)),
            const SizedBox(height: 16),
            const Text('Tipe Kost', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            _drop<String>(value: _type, items: types, onChanged: (v) => setState(() => _type = v!)),
            const SizedBox(height: 16),
            const Text('Rentang Harga (per bulan)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 4),
            RangeSlider(
              values: _priceRange,
              min: 0,
              max: 3000000,
              divisions: 30,
              labels: RangeLabels(_formatPrice(_priceRange.start), _formatPrice(_priceRange.end)),
              onChanged: (v) => setState(() => _priceRange = v),
            ),
            Text(
              '${_formatPrice(_priceRange.start)} - ${_formatPrice(_priceRange.end)}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _ctrl.clear();
                    _city = 'Semua Kota';
                    _type = 'Semua Tipe';
                    _priceRange = const RangeValues(0, 3000000);
                    _sort = 'Terbaru';
                  });
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Reset Filter'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultsHeader(int count, {required bool narrow}) {
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Hasil Pencarian Kost', style: TextStyle(fontSize: narrow ? 20 : 26, fontWeight: FontWeight.w800, color: const Color(0xFF1F2D2A))),
        const SizedBox(height: 4),
        Text('$count kost ditemukan', style: TextStyle(color: Colors.grey.shade700, fontSize: narrow ? 13 : 14)),
      ],
    );
    final sort = _drop<String>(
      value: _sort,
      items: const ['Terbaru', 'Harga Terendah', 'Harga Tertinggi', 'Nama A-Z'],
      onChanged: (v) => setState(() => _sort = v!),
    );
    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          const SizedBox(height: 10),
          sort,
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: title),
        SizedBox(width: 200, child: sort),
      ],
    );
  }

  Widget _grid(List<Kost> results, {required bool shrinkWrap}) {
    if (results.isEmpty) {
      final empty = Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 72, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text('Kost tidak ditemukan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('Coba ubah kata kunci atau filter pencarian.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      );
      return shrinkWrap ? empty : Center(child: empty);
    }
    return LayoutBuilder(builder: (context, c) {
      int cols = 3;
      if (c.maxWidth < 950) cols = 2;
      if (c.maxWidth < 600) cols = 1;
      return GridView.builder(
        shrinkWrap: shrinkWrap,
        physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
        itemCount: results.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          childAspectRatio: cols == 1 ? 0.82 : (cols == 2 ? 0.72 : 0.78),
        ),
        itemBuilder: (_, i) => KostCard(kost: results[i], onTap: () => widget.onOpenDetail(results[i])),
      );
    });
  }

  Widget _drop<T>({required T value, required List<T> items, required ValueChanged<T?> onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: const Color(0xFFF7F9F8), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          items: items.map((e) => DropdownMenuItem<T>(value: e, child: Text('$e', overflow: TextOverflow.ellipsis))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
