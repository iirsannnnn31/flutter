import 'package:flutter/material.dart';

class NavBar extends StatelessWidget {
  final int currentIndex;
  final bool isLoggedIn;
  final String? displayName;
  final String? role;
  final ValueChanged<int> onNav;

  const NavBar({
    super.key,
    required this.currentIndex,
    required this.isLoggedIn,
    this.displayName,
    this.role,
    required this.onNav,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      elevation: 2,
      color: Colors.white,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 760;
          return Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 14 : 28,
              vertical: compact ? 10 : 14,
            ),
            child: compact ? _buildCompact(cs) : _buildWide(cs),
          );
        },
      ),
    );
  }

  Widget _buildWide(ColorScheme cs) {
    return Row(
      children: [
        _Logo(cs: cs, size: 38, fontSize: 22),
        const SizedBox(width: 36),
        _NavItem(label: 'Beranda', icon: Icons.home_outlined, active: currentIndex == 0, onTap: () => onNav(0)),
        const SizedBox(width: 6),
        _NavItem(label: 'Cari Kost', icon: Icons.search, active: currentIndex == 1, onTap: () => onNav(1)),
        const SizedBox(width: 6),
        _NavItem(
          label: isLoggedIn ? 'Dashboard' : 'Login',
          icon: isLoggedIn ? Icons.dashboard_outlined : Icons.login,
          active: currentIndex == 2,
          onTap: () => onNav(2),
        ),
        const Spacer(),
        if (isLoggedIn) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                Icon(Icons.person, size: 18, color: cs.primary),
                const SizedBox(width: 6),
                Text(
                  '${displayName ?? ''} (${role == 'admin' ? 'Admin' : 'Pemilik'})',
                  style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          OutlinedButton.icon(
            onPressed: () => onNav(3),
            icon: const Icon(Icons.logout, size: 18),
            label: const Text('Logout'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red.shade700,
              side: BorderSide(color: Colors.red.shade200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
        ] else ...[
          FilledButton.icon(
            onPressed: () => onNav(2),
            icon: const Icon(Icons.login, size: 18),
            label: const Text('Masuk'),
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12)),
          ),
        ],
      ],
    );
  }

  Widget _buildCompact(ColorScheme cs) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            _Logo(cs: cs, size: 34, fontSize: 18),
            const Spacer(),
            if (isLoggedIn)
              IconButton(
                tooltip: 'Logout',
                onPressed: () => onNav(3),
                icon: Icon(Icons.logout, color: Colors.red.shade700),
              )
            else
              FilledButton.icon(
                onPressed: () => onNav(2),
                icon: const Icon(Icons.login, size: 16),
                label: const Text('Masuk'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _NavItem(
                label: 'Beranda',
                icon: Icons.home_outlined,
                active: currentIndex == 0,
                onTap: () => onNav(0),
                compact: true,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _NavItem(
                label: 'Cari Kost',
                icon: Icons.search,
                active: currentIndex == 1,
                onTap: () => onNav(1),
                compact: true,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _NavItem(
                label: isLoggedIn ? 'Dashboard' : 'Login',
                icon: isLoggedIn ? Icons.dashboard_outlined : Icons.login,
                active: currentIndex == 2,
                onTap: () => onNav(2),
                compact: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Logo extends StatelessWidget {
  final ColorScheme cs;
  final double size;
  final double fontSize;
  const _Logo({required this.cs, required this.size, required this.fontSize});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: cs.primary,
            borderRadius: BorderRadius.circular(size * 0.26),
          ),
          child: Icon(Icons.home_work_rounded, color: Colors.white, size: size * 0.58),
        ),
        const SizedBox(width: 10),
        Text(
          'Pencarian Kost',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            color: cs.primary,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final bool compact;
  const _NavItem({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (compact) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          decoration: BoxDecoration(
            color: active ? cs.primary.withValues(alpha: 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: active ? cs.primary : Colors.grey.shade700),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: active ? cs.primary : Colors.grey.shade800,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active ? cs.primary.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: active ? cs.primary : Colors.grey.shade700),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: active ? cs.primary : Colors.grey.shade800,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
