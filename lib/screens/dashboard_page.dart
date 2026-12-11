import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../main.dart' show AppScope;
import '../models/models.dart';
import '../services/auth_service.dart';

class DashboardPage extends StatefulWidget {
  final void Function(Kost) onOpenDetail;
  const DashboardPage({super.key, required this.onOpenDetail});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String _query = '';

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

  List<Kost> _visibleKosts() {
    final auth = AppScope.of(context);
    final all = AppData.instance.kosts;
    final mine = auth.isAdmin ? all : all.where((k) => k.ownerUsername == auth.currentUser?.username).toList();
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return mine;
    return mine.where((k) => k.name.toLowerCase().contains(q) || k.city.toLowerCase().contains(q) || k.area.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final compact = MediaQuery.sizeOf(context).width < 700;
    if (!auth.isLoggedIn) {
      return const Center(child: Text('Silakan login terlebih dahulu.'));
    }
    final list = _visibleKosts();
    final allMine = auth.isAdmin
        ? AppData.instance.kosts
        : AppData.instance.kosts.where((k) => k.ownerUsername == auth.currentUser?.username).toList();
    final available = allMine.where((k) => k.isAvailable).length;

    return Container(
      color: const Color(0xFFF6F8F7),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1300),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (compact)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _headerTitle(auth, compact),
                      const SizedBox(height: 12),
                      SizedBox(width: double.infinity, child: _addButton()),
                    ],
                  )
                else
                  Row(
                    children: [
                      Expanded(child: _headerTitle(auth, compact)),
                      _addButton(),
                    ],
                  ),
                const SizedBox(height: 20),
                LayoutBuilder(builder: (context, c) {
                  final cards = [
                    _StatCard(label: 'Total Kost', value: '${allMine.length}', icon: Icons.home_work, color: cs.primary),
                    _StatCard(label: 'Tersedia', value: '$available', icon: Icons.check_circle, color: Colors.green.shade700),
                    _StatCard(label: 'Penuh', value: '${allMine.length - available}', icon: Icons.cancel, color: Colors.orange.shade700),
                    _StatCard(label: 'Peran', value: auth.isAdmin ? 'Admin' : 'Pemilik', icon: Icons.badge, color: Colors.blue.shade700),
                  ];
                  if (c.maxWidth > 900) {
                    return Row(children: cards.map((e) => Expanded(child: Padding(padding: const EdgeInsets.only(right: 14), child: e))).toList());
                  }
                  return Wrap(spacing: 14, runSpacing: 14, children: cards.map((e) => SizedBox(width: (c.maxWidth - 14) / 2, child: e)).toList());
                }),
                const SizedBox(height: 20),
                Expanded(
                  child: Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (compact)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text('Daftar Kost', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 10),
                                _searchField(),
                              ],
                            )
                          else
                            Row(
                              children: [
                                const Expanded(child: Text('Daftar Kost', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
                                SizedBox(width: 280, child: _searchField()),
                              ],
                            ),
                          const SizedBox(height: 14),
                          const Divider(height: 1),
                          Expanded(
                            child: list.isEmpty
                                ? Center(
                                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                                      Icon(Icons.home_work_outlined, size: 64, color: Colors.grey.shade400),
                                      const SizedBox(height: 10),
                                      const Text('Belum ada data kost', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                                      const SizedBox(height: 4),
                                      Text('Klik "Tambah Kost" untuk menambahkan data.', style: TextStyle(color: Colors.grey.shade600)),
                                    ]),
                                  )
                                : SingleChildScrollView(
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: DataTable(
                                        columnSpacing: 28,
                                        headingRowColor: WidgetStateProperty.all(const Color(0xFFF7F9F8)),
                                        columns: const [
                                          DataColumn(label: Text('Nama Kost')),
                                          DataColumn(label: Text('Kota')),
                                          DataColumn(label: Text('Tipe')),
                                          DataColumn(label: Text('Harga/Bulan')),
                                          DataColumn(label: Text('Status')),
                                          DataColumn(label: Text('Aksi')),
                                        ],
                                        rows: list.map((k) => DataRow(cells: [
                                          DataCell(Row(children: [
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(6),
                                              child: Image.network(k.imageUrl, width: 44, height: 36, fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) => Container(width: 44, height: 36, color: Colors.grey.shade200, child: const Icon(Icons.image, size: 16))),
                                            ),
                                            const SizedBox(width: 10),
                                            Text(k.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                          ])),
                                          DataCell(Text('${k.area}, ${k.city}')),
                                          DataCell(_typeBadge(k.type)),
                                          DataCell(Text(_formatPrice(k.price))),
                                          DataCell(_statusBadge(k.isAvailable)),
                                          DataCell(Row(children: [
                                            IconButton(tooltip: 'Lihat', icon: const Icon(Icons.visibility_outlined, size: 20), onPressed: () => widget.onOpenDetail(k)),
                                            IconButton(tooltip: 'Edit', icon: Icon(Icons.edit_outlined, size: 20, color: cs.primary), onPressed: () => _openForm(existing: k)),
                                            IconButton(tooltip: 'Hapus', icon: Icon(Icons.delete_outline, size: 20, color: Colors.red.shade600), onPressed: () => _confirmDelete(k)),
                                          ])),
                                        ])).toList(),
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _headerTitle(AuthService auth, bool compact) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          auth.isAdmin ? 'Dashboard Admin' : 'Dashboard Pemilik Kost',
          style: TextStyle(fontSize: compact ? 22 : 28, fontWeight: FontWeight.w800, color: const Color(0xFF1F2D2A)),
        ),
        const SizedBox(height: 4),
        Text(
          auth.isAdmin
              ? 'Kelola semua data kost yang terdaftar di platform.'
              : 'Kelola daftar kost milik ${auth.currentUser?.displayName}.',
          style: TextStyle(color: Colors.grey.shade700, fontSize: compact ? 13 : 14),
        ),
      ],
    );
  }

  Widget _addButton() {
    return FilledButton.icon(
      onPressed: () => _openForm(),
      icon: const Icon(Icons.add),
      label: const Text('Tambah Kost'),
      style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16)),
    );
  }

  Widget _searchField() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Cari kost...',
        prefixIcon: const Icon(Icons.search),
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFF7F9F8),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
      ),
      onChanged: (v) => setState(() => _query = v),
    );
  }

  Widget _typeBadge(String type) {
    Color c;
    switch (type) {
      case 'Putra': c = const Color(0xFF1976D2); break;
      case 'Putri': c = const Color(0xFFD81B60); break;
      default: c = const Color(0xFF7B1FA2);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(type, style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }

  Widget _statusBadge(bool ok) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: ok ? Colors.green.shade50 : Colors.red.shade50, borderRadius: BorderRadius.circular(20)),
      child: Text(ok ? 'Tersedia' : 'Penuh', style: TextStyle(color: ok ? Colors.green.shade700 : Colors.red.shade700, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }

  void _confirmDelete(Kost k) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Hapus Kost'),
      content: Text('Yakin ingin menghapus "${k.name}"?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
          onPressed: () {
            setState(() => AppData.instance.kosts.removeWhere((x) => x.id == k.id));
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kost berhasil dihapus.')));
          },
          child: const Text('Hapus'),
        ),
      ],
    ));
  }

  void _openForm({Kost? existing}) {
    final name = TextEditingController(text: existing?.name ?? '');
    final city = TextEditingController(text: existing?.city ?? '');
    final area = TextEditingController(text: existing?.area ?? '');
    final price = TextEditingController(text: existing?.price.toString() ?? '');
    final desc = TextEditingController(text: existing?.description ?? '');
    final facilities = TextEditingController(text: existing?.facilities.join(', ') ?? '');
    final image = TextEditingController(text: existing?.imageUrl ?? '');
    String type = existing?.type ?? 'Campur';
    bool available = existing?.isAvailable ?? true;
    final formKey = GlobalKey<FormState>();

    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setLocal) {
      final compactForm = MediaQuery.sizeOf(ctx).width < 600;
      return Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: compactForm ? 16 : 40, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(existing == null ? 'Tambah Kost Baru' : 'Edit Kost', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 18),
                  _field(name, 'Nama Kost', Icons.home),
                  const SizedBox(height: 12),
                  if (compactForm) ...[
                    _field(city, 'Kota', Icons.location_city),
                    const SizedBox(height: 12),
                    _field(area, 'Area', Icons.map_outlined),
                  ] else
                    Row(children: [
                      Expanded(child: _field(city, 'Kota', Icons.location_city)),
                      const SizedBox(width: 12),
                      Expanded(child: _field(area, 'Area', Icons.map_outlined)),
                    ]),
                  const SizedBox(height: 12),
                  if (compactForm) ...[
                    _field(price, 'Harga per bulan (angka)', Icons.payments_outlined, number: true),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: type,
                      decoration: _dec('Tipe Kost', Icons.category_outlined),
                      items: const ['Putra', 'Putri', 'Campur'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) => setLocal(() => type = v!),
                    ),
                  ] else
                    Row(children: [
                      Expanded(child: _field(price, 'Harga per bulan (angka)', Icons.payments_outlined, number: true)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: type,
                          decoration: _dec('Tipe Kost', Icons.category_outlined),
                          items: const ['Putra', 'Putri', 'Campur'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                          onChanged: (v) => setLocal(() => type = v!),
                        ),
                      ),
                    ]),
                  const SizedBox(height: 12),
                  _field(desc, 'Deskripsi', Icons.description_outlined, maxLines: 3),
                  const SizedBox(height: 12),
                  _field(facilities, 'Fasilitas (pisahkan dengan koma)', Icons.checklist),
                  const SizedBox(height: 12),
                  _field(image, 'URL Gambar', Icons.image_outlined),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Tersedia', style: TextStyle(fontWeight: FontWeight.w600)),
                    value: available,
                    onChanged: (v) => setLocal(() => available = v),
                  ),
                  const SizedBox(height: 10),
                  Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: () {
                        if (!formKey.currentState!.validate()) return;
                        final auth = AppScope.of(context);
                        final facs = facilities.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
                        if (existing == null) {
                          AppData.instance.kosts.insert(0, Kost(
                            id: AppData.instance.nextId(),
                            name: name.text.trim(),
                            city: city.text.trim(),
                            area: area.text.trim(),
                            price: int.parse(price.text.trim()),
                            type: type,
                            description: desc.text.trim(),
                            facilities: facs,
                            imageUrl: image.text.trim().isEmpty ? 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=1200&q=80&auto=format&fit=crop' : image.text.trim(),
                            ownerUsername: auth.currentUser?.username ?? 'owner1',
                            isAvailable: available,
                          ));
                        } else {
                          setState(() {
                            existing.name = name.text.trim();
                            existing.city = city.text.trim();
                            existing.area = area.text.trim();
                            existing.price = int.parse(price.text.trim());
                            existing.type = type;
                            existing.description = desc.text.trim();
                            existing.facilities = facs;
                            existing.imageUrl = image.text.trim().isEmpty ? existing.imageUrl : image.text.trim();
                            existing.isAvailable = available;
                          });
                        }
                        setState(() {});
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(existing == null ? 'Kost berhasil ditambahkan.' : 'Kost berhasil diperbarui.')));
                      },
                      child: Text(existing == null ? 'Simpan' : 'Perbarui'),
                    ),
                  ]),
                ]),
              ),
            ),
          ),
        ),
      );
    }));
  }

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon),
    filled: true,
    fillColor: const Color(0xFFF7F9F8),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
  );

  Widget _field(TextEditingController c, String label, IconData icon, {bool number = false, int maxLines = 1}) {
    return TextFormField(
      controller: c,
      maxLines: maxLines,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      decoration: _dec(label, icon),
      validator: (v) {
        if (label.contains('URL Gambar')) return null;
        if (v == null || v.trim().isEmpty) return 'Wajib diisi';
        if (number && int.tryParse(v.trim()) == null) return 'Harus angka';
        return null;
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF1F2D2A))),
            Text(label, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
          ]),
        ],
      ),
    );
  }
}
