import 'package:flutter/material.dart';
import 'models/models.dart';
import 'screens/dashboard_page.dart';
import 'screens/home_page.dart';
import 'screens/login_page.dart';
import 'screens/search_page.dart';
import 'services/auth_service.dart';
import 'widgets/kost_detail_dialog.dart';
import 'widgets/nav_bar.dart';

void main() {
  runApp(const PencarianKostApp());
}

class AppScope extends InheritedNotifier<AuthService> {
  const AppScope({super.key, required AuthService auth, required super.child})
      : super(notifier: auth);
  static AuthService of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

class PencarianKostApp extends StatefulWidget {
  const PencarianKostApp({super.key});
  @override
  State<PencarianKostApp> createState() => _PencarianKostAppState();
}

class _PencarianKostAppState extends State<PencarianKostApp> {
  final AuthService _auth = AuthService();
  @override
  void dispose() {
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      auth: _auth,
      child: MaterialApp(
        title: 'Pencarian Kost',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2E7D6B),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          fontFamily: 'Segoe UI',
          scaffoldBackgroundColor: const Color(0xFFF6F8F7),
        ),
        home: const MainShell(),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  String _searchQuery = '';
  String _cityFilter = 'Semua Kota';
  String _typeFilter = 'Semua Tipe';

  void _goTo(int i) => setState(() => _index = i);

  void _applySearch(String q, String city, String type) {
    setState(() {
      _searchQuery = q;
      _cityFilter = city;
      _typeFilter = type;
      _index = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context);
    final isLoggedIn = auth.isLoggedIn;

    Widget page;
    switch (_index) {
      case 0:
        page = HomePage(
          onSearch: _applySearch,
          onSeeAll: () => _goTo(1),
          onOpenDetail: (k) => _openDetail(context, k),
        );
        break;
      case 1:
        page = SearchPage(
          initialQuery: _searchQuery,
          initialCity: _cityFilter,
          initialType: _typeFilter,
          onOpenDetail: (k) => _openDetail(context, k),
        );
        break;
      case 2:
        page = isLoggedIn
            ? DashboardPage(onOpenDetail: (k) => _openDetail(context, k))
            : LoginPage(onLoggedIn: () => setState(() => _index = 2));
        break;
      default:
        page = HomePage(
          onSearch: _applySearch,
          onSeeAll: () => _goTo(1),
          onOpenDetail: (k) => _openDetail(context, k),
        );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            NavBar(
              currentIndex: _index,
              isLoggedIn: isLoggedIn,
              displayName: auth.currentUser?.displayName,
              role: auth.currentUser?.role,
              onNav: (i) {
                if (i == 3) {
                  auth.logout();
                  _goTo(0);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Berhasil logout.')),
                  );
                  return;
                }
                _goTo(i);
              },
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: KeyedSubtree(
                  key: ValueKey('$_index-${isLoggedIn ? auth.currentUser!.username : 'guest'}-$_searchQuery-$_cityFilter-$_typeFilter'),
                  child: page,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, Kost kost) {
    showDialog(
      context: context,
      builder: (_) => KostDetailDialog(kost: kost),
    );
  }
}
