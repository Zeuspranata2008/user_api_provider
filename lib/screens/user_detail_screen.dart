import 'package:material_ui/material_ui.dart';

import '../models/user.dart';

class UserDetailScreen extends StatelessWidget {
  final User user;

  const UserDetailScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(user.name),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.deepPurple,
              child: Text(
                user.initial,
                style: const TextStyle(
                  fontSize: 32,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              user.name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(
              '@${user.username}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            _Section(
              title: 'Kontak',
              children: [
                _InfoRow(Icons.email_outlined, 'Email', user.email),
                _InfoRow(Icons.phone_outlined, 'Telepon', user.phone),
                _InfoRow(Icons.language, 'Website', user.website),
              ],
            ),
            _Section(
              title: 'Alamat',
              children: [
                _InfoRow(Icons.home_outlined, 'Jalan', user.address.street),
                _InfoRow(Icons.apartment, 'Suite', user.address.suite),
                _InfoRow(Icons.location_city, 'Kota', user.address.city),
                _InfoRow(
                  Icons.markunread_mailbox_outlined,
                  'Kode Pos',
                  user.address.zipcode,
                ),
              ],
            ),
            _Section(
              title: 'Koordinat (Geo)',
              children: [
                _InfoRow(Icons.my_location, 'Latitude', user.address.geo.lat),
                _InfoRow(
                  Icons.explore_outlined,
                  'Longitude',
                  user.address.geo.lng,
                ),
              ],
            ),
            _Section(
              title: 'Perusahaan',
              children: [
                _InfoRow(Icons.business, 'Nama', user.company.name),
                _InfoRow(
                  Icons.format_quote,
                  'Catch Phrase',
                  user.company.catchPhrase,
                ),
                _InfoRow(Icons.work_outline, 'BS', user.company.bs),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          SizedBox(
            width: 90,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
