import 'package:material_ui/material_ui.dart';

import 'post_list_screen.dart';
import 'user_list_screen.dart';

/// Kerangka navigasi bawah untuk berpindah antara daftar
/// Pengguna (/users) dan Posts (/posts).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack menjaga state tiap tab (termasuk teks pencarian & cache)
      body: IndexedStack(
        index: _index,
        children: const [
          UserListScreen(),
          PostListScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Pengguna',
          ),
          NavigationDestination(
            icon: Icon(Icons.article_outlined),
            selectedIcon: Icon(Icons.article),
            label: 'Posts',
          ),
        ],
      ),
    );
  }
}
