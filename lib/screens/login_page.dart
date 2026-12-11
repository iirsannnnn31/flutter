import 'package:flutter/material.dart';
import '../main.dart' show AppScope;

class LoginPage extends StatefulWidget {
  final VoidCallback onLoggedIn;
  const LoginPage({super.key, required this.onLoggedIn});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String _role = 'owner';
  bool _obscure = true;
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() async {
    setState(() { _error = null; _loading = true; });
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    final err = AppScope.of(context).login(_userCtrl.text, _passCtrl.text, _role);
    setState(() { _loading = false; _error = err; });
    if (err == null) {
      widget.onLoggedIn();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Login berhasil!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final compact = MediaQuery.sizeOf(context).width < 500;
    return Container(
      color: const Color(0xFFF6F8F7),
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(compact ? 16 : 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: LayoutBuilder(builder: (context, c) {
              final wide = c.maxWidth > 760;
              final form = _buildForm(cs);
              final info = _buildInfo(cs);
              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: info),
                    const SizedBox(width: 24),
                    Expanded(child: form),
                  ],
                );
              }
              return Column(children: [info, const SizedBox(height: 20), form]);
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildInfo(ColorScheme cs) {
    final compact = MediaQuery.sizeOf(context).width < 500;
    return Container(
      padding: EdgeInsets.all(compact ? 24 : 36),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1F6A5A), Color(0xFF3FAE93)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.home_work_rounded, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 24),
          const Text('Pencarian Kost', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Text(
            'Masuk untuk mengelola data kost Anda. Platform ini mendukung dua peran: Admin dan Pemilik Kost.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.92), fontSize: 15, height: 1.7),
          ),
          const SizedBox(height: 28),
          _infoRow(Icons.admin_panel_settings, 'Admin', 'Kelola seluruh data kost dan pantau listing.'),
          const SizedBox(height: 14),
          _infoRow(Icons.storefront, 'Pemilik Kost', 'Tambah dan kelola kost milik Anda sendiri.'),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Akun demo:', style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              _demo('Admin', 'admin / admin123'),
              _demo('Pemilik', 'owner1 / owner123'),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String title, String desc) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: Colors.white, size: 22),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(desc, style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13)),
      ])),
    ]);
  }

  Widget _demo(String role, String cred) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text('$role: $cred', style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13, fontFamily: 'monospace')),
    );
  }

  Widget _buildForm(ColorScheme cs) {
    final compact = MediaQuery.sizeOf(context).width < 500;
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: EdgeInsets.all(compact ? 22 : 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Masuk ke Akun', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Color(0xFF1F2D2A))),
            const SizedBox(height: 6),
            Text('Silakan pilih role dan masukkan kredensial Anda.', style: TextStyle(color: Colors.grey.shade700)),
            const SizedBox(height: 28),
            const Text('Masuk sebagai', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _roleCard('owner', 'Pemilik Kost', Icons.storefront)),
                const SizedBox(width: 12),
                Expanded(child: _roleCard('admin', 'Admin', Icons.admin_panel_settings)),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Username', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            TextField(
              controller: _userCtrl,
              decoration: InputDecoration(
                hintText: 'Masukkan username',
                prefixIcon: const Icon(Icons.person_outline),
                filled: true,
                fillColor: const Color(0xFFF7F9F8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
              ),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 16),
            const Text('Password', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            TextField(
              controller: _passCtrl,
              obscureText: _obscure,
              decoration: InputDecoration(
                hintText: 'Masukkan password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
                filled: true,
                fillColor: const Color(0xFFF7F9F8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
              ),
              onSubmitted: (_) => _submit(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.red.shade200)),
                child: Row(children: [
                  Icon(Icons.error_outline, color: Colors.red.shade700, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_error!, style: TextStyle(color: Colors.red.shade700, fontSize: 13))),
                ]),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _loading ? null : _submit,
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: _loading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Masuk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roleCard(String value, String label, IconData icon) {
    final selected = _role == value;
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () => setState(() => _role = value),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? cs.primaryContainer.withValues(alpha: 0.5) : const Color(0xFFF7F9F8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? cs.primary : Colors.grey.shade300, width: selected ? 2 : 1),
        ),
        child: Column(children: [
          Icon(icon, color: selected ? cs.primary : Colors.grey.shade600),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: selected ? cs.primary : Colors.grey.shade800)),
        ]),
      ),
    );
  }
}
