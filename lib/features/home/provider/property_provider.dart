import 'package:flutter/foundation.dart';

import '../models/category_model.dart';
import '../models/property_model.dart';
import '../service/property_service.dart';

class PropertyProvider extends ChangeNotifier {
  final PropertyService _propertyService = PropertyService();

  List<PropertyModel> _properties = [];
  List<PropertyModel> _searchResults = [];
  List<PropertyModel> _filteredProperties = [];
  List<CategoryModel> _categories = [];

  bool _isLoading = false;
  bool _isSearchLoading = false;
  bool _isLoadingMore = false;
  bool _isLoadingCategories = false;
  bool _hasError = false;
  String _errorMessage = '';
  String _currentSearchQuery = '';

  int _currentPage = 1;
  bool _hasMoreData = true;

  String? _activeCategory;
  String? _activePriceRange;
  String? _activeLocation;

  List<PropertyModel> get properties => _properties;
  List<PropertyModel> get searchResults => _searchResults;
  List<PropertyModel> get filteredProperties => _filteredProperties;
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  bool get isSearchLoading => _isSearchLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isLoadingCategories => _isLoadingCategories;
  bool get hasError => _hasError;
  String get errorMessage => _errorMessage;
  bool get hasMoreData => _hasMoreData;
  String get currentSearchQuery => _currentSearchQuery;

  // Fetch categories from API
  Future<void> fetchCategories() async {
    _isLoadingCategories = true;
    _hasError = false;
    notifyListeners();

    try {
      _categories = await _propertyService.fetchCategories();
      _hasError = false;
      _errorMessage = '';
      print('✅ Loaded ${_categories.length} categories from API');
    } catch (e) {
      _hasError = true;
      _errorMessage = e.toString();
      print('❌ Error loading categories: $e');
    } finally {
      _isLoadingCategories = false;
      notifyListeners();
    }
  }

  // Fetch all properties with category support
  Future<void> fetchProperties({int page = 1, String? categoryId}) async {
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
      final newProperties = await _propertyService.fetchProperties(
        page: page,
        categoryId: categoryId,
      );

      if (page == 1) {
        _properties = newProperties;
      } else {
        _properties.addAll(newProperties);
      }

      // Apply any active filters to the new data
      if (_activeCategory != null ||
          _activePriceRange != null ||
          _activeLocation != null) {
        _applyFilters();
      } else {
        _filteredProperties = List.from(_properties);
      }

      _hasMoreData = newProperties.isNotEmpty && newProperties.length >= 10;
      _hasError = false;
      _errorMessage = '';

      print('✅ Loaded ${newProperties.length} properties (page $page)');
    } catch (e) {
      _hasError = true;
      _errorMessage = e.toString();
      print('❌ Error loading properties: $e');
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Search properties with instant results
  Future<void> searchProperties(String query) async {
    if (query.trim().isEmpty) {
      clearSearch();
      return;
    }

    _isSearchLoading = true;
    _currentSearchQuery = query;
    notifyListeners();

    try {
      // Search locally first for instant results
      final localResults = _searchLocally(query);

      if (localResults.isNotEmpty) {
        _searchResults = localResults;
        _isSearchLoading = false;
        notifyListeners();
      }

      // Then fetch from API for complete results
      final apiResults = await _propertyService.searchProperties(query);
      _searchResults = apiResults;
      _hasError = false;
      _errorMessage = '';

      print('🔍 Found ${_searchResults.length} results for "$query"');
    } catch (e) {
      // If API fails, keep local results if any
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

  // Local search for instant results
  List<PropertyModel> _searchLocally(String query) {
    final lowerQuery = query.toLowerCase();
    return _properties.where((property) {
      return property.title.toLowerCase().contains(lowerQuery) ||
          property.location.toLowerCase().contains(lowerQuery) ||
          property.type.toLowerCase().contains(lowerQuery) ||
          property.description.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  // Clear search
  void clearSearch() {
    _searchResults.clear();
    _currentSearchQuery = '';
    _isSearchLoading = false;
    notifyListeners();
  }

  // Apply filters with enhanced category support
  void applyFilters({String? category, String? priceRange, String? location}) {
    _activeCategory = category;
    _activePriceRange = priceRange;
    _activeLocation = location;

    _applyFilters();
  }

  // Internal filter application logic
  void _applyFilters() {
    var filtered = List<PropertyModel>.from(_properties);

    // Filter by category (using both category name and apartmentCategoryId)
    if (_activeCategory != null && _activeCategory != 'All') {
      filtered = filtered.where((property) {
        // Check if property type matches the selected category
        final typeMatch = property.type.toLowerCase().contains(
          _activeCategory!.toLowerCase(),
        );

        // Check if apartmentCategoryId matches any category ID
        final categoryIdMatch = _categories.any(
          (cat) =>
              cat.id == property.apartmentCategoryId &&
              cat.name.toLowerCase().contains(_activeCategory!.toLowerCase()),
        );

        // For specific category names, use more precise matching
        if (_activeCategory == 'For Rent') {
          return property.type.toLowerCase().contains('rent') ||
              property.priceType.toLowerCase().contains('month') ||
              property.priceType.toLowerCase().contains('rent') ||
              property.priceType.toLowerCase().contains('weekly') ||
              property.priceType.toLowerCase().contains('daily') ||
              typeMatch ||
              categoryIdMatch;
        } else if (_activeCategory == 'For Sale') {
          return property.type.toLowerCase().contains('sale') ||
              property.priceType.toLowerCase().contains('annual') ||
              property.priceType.toLowerCase().contains('sale') ||
              property.priceType.toLowerCase().contains('year') ||
              typeMatch ||
              categoryIdMatch;
        } else {
          // For other categories, use type matching
          return typeMatch || categoryIdMatch;
        }
      }).toList();
    }

    // Filter by price range
    if (_activePriceRange != null) {
      switch (_activePriceRange) {
        case 'Under ₦500K':
          filtered = filtered.where((p) => p.price < 500000).toList();
          break;
        case '₦500K - ₦1M':
          filtered = filtered
              .where((p) => p.price >= 500000 && p.price <= 1000000)
              .toList();
          break;
        case '₦1M - ₦5M':
          filtered = filtered
              .where((p) => p.price > 1000000 && p.price <= 5000000)
              .toList();
          break;
        case 'Above ₦5M':
          filtered = filtered.where((p) => p.price > 5000000).toList();
          break;
      }
    }

    // Filter by location
    if (_activeLocation != null && _activeLocation!.isNotEmpty) {
      filtered = filtered.where((p) {
        return p.location.toLowerCase().contains(
          _activeLocation!.toLowerCase(),
        );
      }).toList();
    }

    _filteredProperties = filtered;
    print(
      '🔍 Applied filters: Category=$_activeCategory, Price=$_activePriceRange, Location=$_activeLocation',
    );
    print('✅ Filtered properties: ${_filteredProperties.length}');
    notifyListeners();
  }

  // Set category and fetch properties by category ID
  void setCategory(String categoryName) {
    if (categoryName == 'All') {
      _activeCategory = null;
      fetchProperties(page: 1);
      return;
    }

    // Find category ID from loaded categories
    final category = _categories.firstWhere(
      (cat) => cat.name == categoryName,
      orElse: () => CategoryModel(id: '', name: categoryName),
    );

    _activeCategory = categoryName;

    // Fetch properties with category ID filter
    if (category.id.isNotEmpty) {
      fetchProperties(page: 1, categoryId: category.id);
    } else {
      // If category ID not found, use client-side filtering
      fetchProperties(page: 1);
    }
  }

  // Clear all filters
  void clearFilters() {
    _activeCategory = null;
    _activePriceRange = null;
    _activeLocation = null;
    _filteredProperties = List.from(_properties);
    print('🧹 Cleared all filters');
    notifyListeners();
  }

  // Load more properties (pagination)
  Future<void> loadMoreProperties() async {
    if (!_hasMoreData || _isLoadingMore) return;

    try {
      final nextPage = _currentPage + 1;
      final newProperties = await _propertyService.fetchProperties(
        page: nextPage,
        categoryId: _activeCategory != null && _activeCategory != 'All'
            ? _categories
                  .firstWhere(
                    (cat) => cat.name == _activeCategory,
                    orElse: () => CategoryModel(id: '', name: ''),
                  )
                  .id
            : null,
      );

      if (newProperties.isNotEmpty) {
        _properties.addAll(newProperties);

        // Re-apply filters to the updated list
        if (_activeCategory != null ||
            _activePriceRange != null ||
            _activeLocation != null) {
          _applyFilters();
        } else {
          _filteredProperties.addAll(newProperties);
        }

        _currentPage = nextPage;
      } else {
        _hasMoreData = false;
      }
    } catch (e) {
      _hasError = true;
      _errorMessage = e.toString();
      print('❌ Error loading more properties: $e');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Refresh all data including categories
  Future<void> refreshData() async {
    _currentPage = 1;
    _hasMoreData = true;
    clearFilters();
    await Future.wait([fetchProperties(page: 1), fetchCategories()]);
  }

  // Filter by type (alternative method)
  void filterByType(String type) {
    if (type.toLowerCase() == 'all') {
      _filteredProperties = List.from(_properties);
    } else {
      _filteredProperties = _properties
          .where((p) => p.type.toLowerCase() == type.toLowerCase())
          .toList();
    }
    notifyListeners();
  }

  // Filter by price range (alternative method)
  void filterByPriceRange(double minPrice, double maxPrice) {
    _filteredProperties = _properties
        .where((p) => p.price >= minPrice && p.price <= maxPrice)
        .toList();
    notifyListeners();
  }

  // Get category by ID
  CategoryModel? getCategoryById(String id) {
    try {
      return _categories.firstWhere((cat) => cat.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get category by name
  CategoryModel? getCategoryByName(String name) {
    try {
      return _categories.firstWhere((cat) => cat.name == name);
    } catch (e) {
      return null;
    }
  }
}
