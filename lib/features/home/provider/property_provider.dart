import 'package:flutter/foundation.dart';

import '../models/category_model.dart';
import '../models/property_model.dart';
import '../service/property_service.dart';

class PropertyProvider extends ChangeNotifier {
  final PropertyService _propertyService = PropertyService();

  List<PropertyModel> _properties = [];
  List<PropertyModel> _searchResults = [];
  List<CategoryModel> _categories = [];

  bool _isLoading = false;
  bool _isSearchLoading = false;
  bool _isLoadingMore = false;
  bool _isLoadingCategories = false;
  bool _hasError = false;
  String? _errorMessage;

  int _currentPage = 1;
  bool _hasMoreData = true;

  String _selectedTab = 'All';
  String? _activePriceRange;
  String? _activeLocation;

  // Getters
  List<PropertyModel> get properties => _properties;
  List<PropertyModel> get searchResults => _searchResults;
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  bool get isSearchLoading => _isSearchLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isLoadingCategories => _isLoadingCategories;
  bool get hasError => _hasError;
  String? get errorMessage => _errorMessage;
  bool get hasMoreData => _hasMoreData;
  String get selectedTab => _selectedTab;

  // Get filtered properties based on selected tab and filters
  List<PropertyModel> get filteredProperties {
    List<PropertyModel> filtered = _properties;

    // Filter by tab using backend category name
    if (_selectedTab != 'All') {
      filtered = filtered.where((property) {
        // Match the backend category name with the selected tab
        return property.categoryName == _selectedTab;
      }).toList();
      print('🔍 Filtered by "$_selectedTab": ${filtered.length} properties');
    }

    // Apply price range filter
    if (_activePriceRange != null) {
      filtered = filtered.where((property) {
        return _matchesPriceRange(property.price, _activePriceRange!);
      }).toList();
    }

    // Apply location filter
    if (_activeLocation != null && _activeLocation!.isNotEmpty) {
      filtered = filtered.where((property) {
        return property.location.toLowerCase().contains(
          _activeLocation!.toLowerCase(),
        );
      }).toList();
    }

    return filtered;
  }

  bool _matchesPriceRange(double price, String range) {
    switch (range) {
      case 'Under ₦500K':
        return price < 500000;
      case '₦500K - ₦1M':
        return price >= 500000 && price <= 1000000;
      case '₦1M - ₦5M':
        return price > 1000000 && price <= 5000000;
      case 'Above ₦5M':
        return price > 5000000;
      default:
        return true;
    }
  }

  // Set selected tab
  void setSelectedTab(String tab) {
    _selectedTab = tab;
    print('📑 Selected tab: $tab');
    notifyListeners();
  }

  // Fetch categories from API
  Future<void> fetchCategories() async {
    _isLoadingCategories = true;
    _hasError = false;
    notifyListeners();

    try {
      print('📡 Fetching categories from API...');
      final response = await _propertyService.getCategories();

      if (response['success'] == true) {
        final List<dynamic> categoryList = response['data'] ?? [];
        _categories = categoryList
            .map((json) => CategoryModel.fromJson(json))
            .toList();

        print('✅ Loaded ${_categories.length} categories');
        _hasError = false;
        _errorMessage = null;
      } else {
        _hasError = true;
        _errorMessage = 'Failed to load categories';
      }
    } catch (e) {
      _hasError = true;
      _errorMessage = e.toString();
      print('❌ Error loading categories: $e');
    } finally {
      _isLoadingCategories = false;
      notifyListeners();
    }
  }

  // Fetch all properties
  Future<void> fetchProperties({int page = 1}) async {
    if (page == 1) {
      _isLoading = true;
      _hasError = false;
      _properties.clear();
    } else {
      _isLoadingMore = true;
    }

    _currentPage = page;
    notifyListeners();

    try {
      print('📡 Fetching properties (page $page)...');
      final response = await _propertyService.getProperties(page: page);

      if (response['success'] == true) {
        final data = response['data'];
        final List<dynamic> propertyList = data['data'] ?? [];

        final newProperties = propertyList
            .map((json) => PropertyModel.fromJson(json))
            .toList();

        if (page == 1) {
          _properties = newProperties;
        } else {
          _properties.addAll(newProperties);
        }

        final pagination = data['pagination'];
        _hasMoreData =
            pagination != null && pagination['page'] < pagination['pages'];

        _hasError = false;
        _errorMessage = null;

        print('✅ Loaded ${newProperties.length} properties (page $page)');
        print('📊 Total properties: ${_properties.length}');

        // Log category distribution
        final categoryCount = <String, int>{};
        for (var prop in _properties) {
          categoryCount[prop.categoryName] =
              (categoryCount[prop.categoryName] ?? 0) + 1;
        }
        print('📂 Categories: $categoryCount');
      } else {
        _hasError = true;
        _errorMessage = response['message'] ?? 'Failed to load properties';
        print('❌ Error: $_errorMessage');
      }
    } catch (e) {
      _hasError = true;
      _errorMessage = 'Network error: ${e.toString()}';
      print('❌ Exception: $_errorMessage');
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Search properties
  Future<void> searchProperties(String query) async {
    if (query.trim().isEmpty) {
      clearSearch();
      return;
    }

    _isSearchLoading = true;
    notifyListeners();

    try {
      // Search locally first for instant results
      final localResults = _searchLocally(query);

      if (localResults.isNotEmpty) {
        _searchResults = localResults;
        _isSearchLoading = false;
        notifyListeners();
      }

      // Then fetch from API if available
      try {
        final apiResults = await _propertyService.searchProperties(query);
        _searchResults = apiResults;
        _hasError = false;
        _errorMessage = null;
        print('🔍 Found ${_searchResults.length} results for "$query"');
      } catch (e) {
        // Keep local results if API fails
        print('⚠️ API search failed, using local results: $e');
      }
    } catch (e) {
      if (_searchResults.isEmpty) {
        _hasError = true;
        _errorMessage = e.toString();
      }
      print('❌ Search error: $e');
    } finally {
      _isSearchLoading = false;
      notifyListeners();
    }
  }

  List<PropertyModel> _searchLocally(String query) {
    final lowerQuery = query.toLowerCase();
    return _properties.where((property) {
      return property.title.toLowerCase().contains(lowerQuery) ||
          property.location.toLowerCase().contains(lowerQuery) ||
          property.type.toLowerCase().contains(lowerQuery) ||
          property.description.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  void clearSearch() {
    _searchResults.clear();
    _isSearchLoading = false;
    notifyListeners();
  }

  // Apply filters (from filter dialog)
  void applyFilters({String? priceRange, String? location}) {
    _activePriceRange = priceRange;
    _activeLocation = location;
    print('🔧 Applied filters: Price=$priceRange, Location=$location');
    notifyListeners();
  }

  // Clear filters
  void clearFilters() {
    _activePriceRange = null;
    _activeLocation = null;
    print('🧹 Cleared additional filters');
    notifyListeners();
  }

  Future<void> loadMoreProperties() async {
    if (!_hasMoreData || _isLoadingMore) return;
    await fetchProperties(page: _currentPage + 1);
  }

  Future<void> refreshData() async {
    _currentPage = 1;
    _hasMoreData = true;
    _selectedTab = 'All';
    clearFilters();
    await Future.wait([fetchProperties(page: 1), fetchCategories()]);
  }
}
