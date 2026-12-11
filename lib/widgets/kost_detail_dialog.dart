import 'package:flutter/material.dart';
import '../models/models.dart';

class KostDetailDialog extends StatelessWidget {
  final Kost kost;
  const KostDetailDialog({super.key, required this.kost});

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
    final cs = Theme.of(context).colorScheme;
    final compact = MediaQuery.sizeOf(context).width < 560;
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: EdgeInsets.all(compact ? 12 : 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860, maxHeight: 680),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                          child: AspectRatio(
                            aspectRatio: 16 / 7,
                            child: Image.network(
                              kost.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: Colors.grey.shade200,
                                child: const Icon(Icons.home_work, size: 80, color: Colors.grey),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 14,
                          right: 14,
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            child: IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 16,
                          left: 20,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: kost.isAvailable ? Colors.green.shade700 : Colors.red.shade700,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              kost.isAvailable ? 'Tersedia' : 'Penuh',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.all(compact ? 18 : 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (compact)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildTitle(cs, compact),
                                const SizedBox(height: 12),
                                _buildPrice(cs, compact, CrossAxisAlignment.start),
                              ],
                            )
                          else
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: _buildTitle(cs, compact)),
                                _buildPrice(cs, compact, CrossAxisAlignment.end),
                              ],
                            ),
                          const SizedBox(height: 20),
                          const Divider(),
                          const SizedBox(height: 16),
                          const Text('Deskripsi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          Text(kost.description, style: TextStyle(fontSize: 14, color: Colors.grey.shade800, height: 1.7)),
                          const SizedBox(height: 20),
                          const Text('Fasilitas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: kost.facilities.map((f) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF2F7F5),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFD7E8E2)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.check_circle, size: 16, color: cs.primary),
                                  const SizedBox(width: 8),
                                  Text(f, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                ],
                              ),
                            )).toList(),
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF8E6),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFF2DEA2)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.info_outline, color: Color(0xFFB07D00)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Tertarik dengan kost ini? Hubungi pemilik melalui platform untuk informasi lebih lanjut dan jadwal survei.',
                                    style: TextStyle(color: Colors.brown.shade800, fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle(ColorScheme cs, bool compact) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          kost.name,
          style: TextStyle(fontSize: compact ? 22 : 28, fontWeight: FontWeight.w800, color: const Color(0xFF1F2D2A)),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.location_on, size: 18, color: cs.primary),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                '${kost.area}, ${kost.city}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: compact ? 13 : 15, color: Colors.grey.shade700),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('Kost ${kost.type}', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700, fontSize: 12)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPrice(ColorScheme cs, bool compact, CrossAxisAlignment align) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(_formatPrice(kost.price), style: TextStyle(fontSize: compact ? 22 : 28, fontWeight: FontWeight.w800, color: cs.primary)),
        Text('per bulan', style: TextStyle(color: Colors.grey.shade600)),
      ],
    );
  }
}
