import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/user.dart';
import '../providers/user_provider.dart';
import '../widgets/user_card.dart';
import 'user_detail_screen.dart';

/// Halaman daftar user dari API.
///
/// Latihan 2: kolom pencarian (nama / email) real-time.
/// Latihan 3: memakai context.select agar rebuild hanya pada bagian
///            yang berubah.
/// Latihan 4: navigasi ke [UserDetailScreen].
/// Latihan 5: tombol "Force Refresh" (abaikan cache).
class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Muat data setelah frame pertama (dilewati jika sudah ada di cache)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().fetchUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Pengguna'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          // Latihan 5: Force Refresh
          TextButton.icon(
            onPressed: () => context.read<UserProvider>().refresh(),
            icon: const Icon(Icons.sync, color: Colors.white),
            label: const Text(
              'Force Refresh',
              style: TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _SearchField(controller: _searchController),
          const Expanded(child: _UserListBody()),
        ],
      ),
    );
  }
}

/// Latihan 2: TextField pencarian.
class _SearchField extends StatelessWidget {
  final TextEditingController controller;

  const _SearchField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        controller: controller,
        onChanged: (value) =>
            context.read<UserProvider>().setSearchQuery(value),
        decoration: InputDecoration(
          hintText: 'Cari nama atau email...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(Icons.clear),
                tooltip: 'Hapus pencarian',
                onPressed: () {
                  controller.clear();
                  context.read<UserProvider>().setSearchQuery('');
                },
              );
            },
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

class _UserListBody extends StatelessWidget {
  const _UserListBody();

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select((UserProvider p) => p.isLoading);
    final errorMessage = context.select((UserProvider p) => p.errorMessage);
    final users = context.select((UserProvider p) => p.filteredUsers);
    final hasNoData = context.select((UserProvider p) => p.users.isEmpty);
    final query = context.select((UserProvider p) => p.searchQuery);

    // Loading state
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Memuat data...'),
          ],
        ),
      );
    }

    // Error state
    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'Terjadi Kesalahan',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => context.read<UserProvider>().fetchUsers(),
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    // Empty state (belum ada data sama sekali)
    if (hasNoData) {
      return const Center(child: Text('Tidak ada data pengguna'));
    }

    // Empty state (pencarian tidak menemukan hasil)
    if (users.isEmpty) {
      return Center(child: Text('Tidak ada hasil untuk "$query"'));
    }

    // Success state
    return RefreshIndicator(
      onRefresh: () => context.read<UserProvider>().refresh(),
      child: ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {
          final User user = users[index];
          return UserCard(
            user: user,
            // Latihan 4: navigasi ke halaman detail
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => UserDetailScreen(user: user)),
            ),
          );
        },
      ),
    );
  }
}
