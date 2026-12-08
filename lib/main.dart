import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/post_provider.dart';
import 'providers/user_provider.dart';
import 'screens/home_shell.dart';
import 'services/api_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Satu ApiService dibagikan ke semua provider
        Provider<ApiService>(
          create: (_) => ApiService(),
          dispose: (_, service) => service.dispose(),
        ),
        ChangeNotifierProvider<UserProvider>(
          create: (context) =>
              UserProvider(apiService: context.read<ApiService>()),
        ),
        // Latihan 1
        ChangeNotifierProvider<PostProvider>(
          create: (context) =>
              PostProvider(apiService: context.read<ApiService>()),
        ),
      ],
      child: MaterialApp(
        title: 'REST API & Provider',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: const HomeShell(),
      ),
    );
  }
}
