import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/api_service.dart';

/// Provider untuk mengelola state user.
///
/// Latihan 2: pencarian (nama / email).
/// Latihan 5: caching sederhana dengan flag [_isDataLoaded].
class UserProvider extends ChangeNotifier {
  final ApiService _apiService;
  final bool _ownsApiService;

  /// Jika [apiService] diberikan (dibagikan lewat Provider), service
  /// tidak ditutup oleh provider ini.
  UserProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService(),
        _ownsApiService = apiService == null;

  // State
  List<User> _users = [];
  List<User> _filteredUsers = [];
  bool _isLoading = false;
  bool _isDataLoaded = false; // Latihan 5: penanda cache
  String? _errorMessage;
  String _searchQuery = '';

  // Getter
  List<User> get users => _users;

  /// Daftar user setelah difilter pencarian (identitas list stabil
  /// selama data/query tidak berubah, sehingga cocok untuk context.select).
  List<User> get filteredUsers => _filteredUsers;
  bool get isLoading => _isLoading;
  bool get isDataLoaded => _isDataLoaded;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => _users.isEmpty && !_isLoading && !hasError;

  /// Memuat daftar user dari API.
  ///
  /// Latihan 5: jika data sudah ada dan [forceRefresh] false,
  /// tidak melakukan request ulang.
  Future<void> fetchUsers({bool forceRefresh = false}) async {
    if (_isDataLoaded && !forceRefresh) {
      debugPrint('[Cache] Data user sudah ada, fetch dilewati.');
      return;
    }
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _users = await _apiService.getUsers();
      _isDataLoaded = true;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      _users = [];
      _isDataLoaded = false; // gagal => jangan di-cache
    } finally {
      _applyFilter();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Force refresh: abaikan cache dan ambil ulang dari API.
  Future<void> refresh() async {
    await fetchUsers(forceRefresh: true);
  }

  /// Latihan 2: mengubah kata kunci pencarian.
  void setSearchQuery(String query) {
    final normalized = query.trim();
    if (normalized == _searchQuery) return;
    _searchQuery = normalized;
    _applyFilter();
    notifyListeners();
  }

  void _applyFilter() {
    if (_searchQuery.isEmpty) {
      _filteredUsers = _users;
      return;
    }
    final q = _searchQuery.toLowerCase();
    _filteredUsers = _users
        .where((u) =>
            u.name.toLowerCase().contains(q) ||
            u.email.toLowerCase().contains(q))
        .toList();
  }

  /// Menutup resource.
  @override
  void dispose() {
    if (_ownsApiService) _apiService.dispose();
    super.dispose();
  }
}
