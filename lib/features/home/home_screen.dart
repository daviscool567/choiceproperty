import 'dart:async';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:choiceproperty/Themes/app_color.dart';
import 'package:choiceproperty/features/home/property/property.dart';
import 'package:choiceproperty/features/home/property/property_details_screen.dart';
import 'package:choiceproperty/features/home/provider/property_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../Auth/service/auth_service.dart';
import '../Favorite/provider/favorte_prover.dart';
import 'models/property_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  int _currentSliderIndex = 0;
  late AnimationController _controller;
  late Animation<double> _animation;
  final CarouselSliderController _carouselController =
      CarouselSliderController();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;
  bool _isSearching = false;

  String _selectedCategory = 'All';
  String? _selectedPriceRange;
  String? _selectedLocation;

  final List<String> heroImages = [
    "assets/images/background image.jpg",
    "assets/images/background2.jpg",
    "assets/images/background3.jpg",
  ];

  final List<String> priceRanges = [
    'Under ₦500K',
    '₦500K - ₦1M',
    '₦1M - ₦5M',
    'Above ₦5M',
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final propertyProvider = Provider.of<PropertyProvider>(
        context,
        listen: false,
      );
      print('🚀 Initializing property data...');
      propertyProvider.fetchProperties();
      propertyProvider.fetchCategories(); // Fetch categories on init
    });

    _searchController.addListener(_onSearchChanged);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    _searchFocusNode.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    _debounceTimer?.cancel();

    if (query.isEmpty) {
      setState(() => _isSearching = false);
      final propertyProvider = Provider.of<PropertyProvider>(
        context,
        listen: false,
      );
      propertyProvider.clearSearch();
      return;
    }

    setState(() => _isSearching = true);
    final delay = query.length == 1 ? 100 : 300;

    _debounceTimer = Timer(Duration(milliseconds: delay), () {
      if (mounted && _searchController.text.trim() == query) {
        final propertyProvider = Provider.of<PropertyProvider>(
          context,
          listen: false,
        );
        propertyProvider.searchProperties(query);
        setState(() => _isSearching = false);
      }
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final propertyProvider = Provider.of<PropertyProvider>(
        context,
        listen: false,
      );
      if (propertyProvider.hasMoreData && !propertyProvider.isLoadingMore) {
        propertyProvider.loadMoreProperties();
      }
    }
  }

  void _navigateToPropertyDetail(PropertyModel propertyModel) {
    final property = Property.fromPropertyModel(propertyModel);
    HapticFeedback.mediumImpact();
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            AnimatedPropertyDetailScreen(
              property: property,
              propertyModel: propertyModel,
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position:
                Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeInOutCubic,
                  ),
                ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _toggleFavorite(PropertyModel property, BuildContext context) {
    final favoritesProvider = Provider.of<FavoritesProvider>(
      context,
      listen: false,
    );
    final propertyForFav = Property.fromPropertyModel(property);

    if (favoritesProvider.isFavorite(propertyForFav)) {
      favoritesProvider.removeFavorite(propertyForFav);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Removed from favorites'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } else {
      favoritesProvider.addFavorite(propertyForFav);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Added to favorites'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  void _handleBookNow(PropertyModel property) async {
    final canProceed = await SessionManager.requireAuthentication(
      context,
      message: 'Login to book this property and get in touch with the owner!',
    );
    if (canProceed) {
      _navigateToPropertyDetail(property);
    }
  }

  void _applyFilters() {
    final propertyProvider = Provider.of<PropertyProvider>(
      context,
      listen: false,
    );
    propertyProvider.applyFilters(
      category: _selectedCategory,
      priceRange: _selectedPriceRange,
      location: _selectedLocation,
    );
    Navigator.pop(context);
    setState(() {});
  }

  void _clearFilters() {
    setState(() {
      _selectedCategory = 'All';
      _selectedPriceRange = null;
      _selectedLocation = null;
    });
    final propertyProvider = Provider.of<PropertyProvider>(
      context,
      listen: false,
    );
    propertyProvider.clearFilters();
    Navigator.pop(context);
  }

  // Get dynamic categories list
  List<String> _getCategories(PropertyProvider propertyProvider) {
    final categories = ['All']; // Always include 'All'
    // Add categories from API
    for (var category in propertyProvider.categories) {
      categories.add(category.name);
    }
    return categories;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    "assets/images/Logo 2.png",
                    height: 60,
                  ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.3),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                  ).animate().fadeIn(duration: 600.ms).slideX(begin: 0.3),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  final propertyProvider = Provider.of<PropertyProvider>(
                    context,
                    listen: false,
                  );
                  await propertyProvider.refreshData();
                },
                child: ListView(
                  controller: _scrollController,
                  padding: EdgeInsets.zero,
                  children: [
                    _buildHeroSection(),
                    Consumer<PropertyProvider>(
                      builder: (context, propertyProvider, child) {
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                        _getHeaderTitle(propertyProvider),
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      )
                                      .animate()
                                      .fadeIn(duration: 600.ms)
                                      .slideX(begin: -0.3),
                                  if (_searchController.text.isEmpty)
                                    TextButton(
                                          onPressed: () {},
                                          child: Text(
                                            "View All",
                                            style: TextStyle(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        )
                                        .animate()
                                        .fadeIn(duration: 600.ms)
                                        .slideX(begin: 0.3),
                                ],
                              ),
                              const SizedBox(height: 16),
                              _buildContent(propertyProvider),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return SizedBox(
      height: 200,
      child: Stack(
        children: [
          CarouselSlider(
            carouselController: _carouselController,
            options: CarouselOptions(
              height: 200,
              autoPlay: true,
              autoPlayInterval: const Duration(seconds: 4),
              autoPlayAnimationDuration: const Duration(milliseconds: 800),
              autoPlayCurve: Curves.fastOutSlowIn,
              viewportFraction: 1.0,
              enlargeCenterPage: false,
              enableInfiniteScroll: true,
              scrollDirection: Axis.horizontal,
              onPageChanged: (index, reason) {
                setState(() => _currentSliderIndex = index);
              },
            ),
            items: heroImages.map((imagePath) {
              return Container(
                width: double.infinity,
                child: Image.asset(
                  imagePath,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                ),
              );
            }).toList(),
          ),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.black.withOpacity(0.6),
                ],
              ),
            ),
          ),
          Column(
            children: [
              const SizedBox(height: 30),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Discover Your Dream Home",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            offset: const Offset(0, 2),
                            blurRadius: 4,
                            color: Colors.black.withOpacity(0.5),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 800.ms).slideY(begin: -0.3),
                    const SizedBox(height: 8),
                    Text(
                          "Browse freely, login when ready to book!",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                offset: const Offset(0, 1),
                                blurRadius: 3,
                                color: Colors.black.withOpacity(0.5),
                              ),
                            ],
                          ),
                        )
                        .animate(delay: 200.ms)
                        .fadeIn(duration: 800.ms)
                        .slideY(begin: 0.3),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 80,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: heroImages.asMap().entries.map((entry) {
                return GestureDetector(
                  onTap: () => _carouselController.animateToPage(entry.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: _currentSliderIndex == entry.key ? 24 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: _currentSliderIndex == entry.key
                          ? Colors.white
                          : Colors.white.withOpacity(0.4),
                    ),
                  ),
                );
              }).toList(),
            ).animate().fadeIn(duration: 1000.ms, delay: 400.ms),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child:
                Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search,
                            color: _isSearching
                                ? AppColors.primary
                                : Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              focusNode: _searchFocusNode,
                              decoration: InputDecoration(
                                hintText: _isSearching
                                    ? "Searching..."
                                    : "Search properties, locations...",
                                border: InputBorder.none,
                                hintStyle: TextStyle(
                                  fontSize: 14,
                                  color: _isSearching
                                      ? AppColors.primary
                                      : Colors.grey[600],
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {});
                              },
                            ),
                          ),
                          if (_isSearching)
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.primary,
                                ),
                              ),
                            )
                          else if (_searchController.text.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                                _searchFocusNode.unfocus();
                              },
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _showFilterDialog,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Icons.tune,
                                color: AppColors.primary,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                    .animate(delay: 600.ms)
                    .fadeIn(duration: 800.ms)
                    .slideY(begin: 0.5),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Consumer<PropertyProvider>(
        builder: (context, propertyProvider, child) {
          final categories = _getCategories(propertyProvider);

          return StatefulBuilder(
            builder: (context, setModalState) => Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filter Properties',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: _clearFilters,
                        child: const Text('Clear All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Property Type',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  propertyProvider.isLoadingCategories
                      ? const Center(child: CircularProgressIndicator())
                      : Wrap(
                          spacing: 8,
                          children: categories.map((category) {
                            final isSelected = _selectedCategory == category;
                            return ChoiceChip(
                              label: Text(category),
                              selected: isSelected,
                              onSelected: (selected) {
                                setModalState(() {
                                  _selectedCategory = category;
                                });
                              },
                              selectedColor: AppColors.primary,
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.black87,
                                fontWeight: FontWeight.w600,
                              ),
                            );
                          }).toList(),
                        ),
                  const SizedBox(height: 20),
                  const Text(
                    'Price Range',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: priceRanges.map((range) {
                      final isSelected = _selectedPriceRange == range;
                      return ChoiceChip(
                        label: Text(range),
                        selected: isSelected,
                        onSelected: (selected) {
                          setModalState(() {
                            _selectedPriceRange = selected ? range : null;
                          });
                        },
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: AppColors.primary),
                          ),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _applyFilters,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('Apply Filters'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _getHeaderTitle(PropertyProvider propertyProvider) {
    if (_searchController.text.isNotEmpty) {
      if (_isSearching || propertyProvider.isSearchLoading) {
        return "Searching for '${_searchController.text}'...";
      }
      return "Results for '${_searchController.text}' (${propertyProvider.searchResults.length})";
    }

    if (_selectedCategory != 'All') {
      final count = propertyProvider.filteredProperties.length;
      return "$_selectedCategory ($count)";
    }

    return "All Properties (${propertyProvider.properties.length})";
  }

  Widget _buildContent(PropertyProvider propertyProvider) {
    if (_searchController.text.isNotEmpty) {
      return _buildSearchContent(propertyProvider);
    }

    if (_selectedCategory != 'All' || _selectedPriceRange != null) {
      return _buildFilteredProperties(propertyProvider);
    }

    return _buildAllProperties(propertyProvider);
  }

  Widget _buildSearchContent(PropertyProvider propertyProvider) {
    if (_isSearching || propertyProvider.isSearchLoading) {
      return _buildLoadingGrid();
    }

    if (propertyProvider.searchResults.isEmpty) {
      return _buildEmptyState(
        "No properties found for '${_searchController.text}'",
        "Try different keywords or clear the search",
      );
    }

    return Column(
      children: propertyProvider.searchResults.asMap().entries.map((entry) {
        return _buildPropertyCard(entry.value, context, entry.key);
      }).toList(),
    );
  }

  Widget _buildFilteredProperties(PropertyProvider propertyProvider) {
    if (propertyProvider.filteredProperties.isEmpty) {
      return _buildEmptyState(
        "No properties found",
        "Try adjusting your filters",
      );
    }

    return Column(
      children: propertyProvider.filteredProperties.asMap().entries.map((
        entry,
      ) {
        return _buildPropertyCard(entry.value, context, entry.key);
      }).toList(),
    );
  }

  Widget _buildAllProperties(PropertyProvider propertyProvider) {
    if (propertyProvider.isLoading && propertyProvider.properties.isEmpty) {
      return _buildLoadingGrid();
    }

    if (propertyProvider.hasError) {
      return _buildErrorState(
        propertyProvider.errorMessage ?? 'An error occurred',
      );
    }

    if (propertyProvider.properties.isEmpty) {
      return _buildEmptyState(
        "No properties available",
        "Check back later for new listings",
      );
    }

    return Column(
      children: [
        ...propertyProvider.properties.asMap().entries.map((entry) {
          return _buildPropertyCard(entry.value, context, entry.key);
        }).toList(),
        if (propertyProvider.isLoadingMore)
          const Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(),
          ),
      ],
    );
  }

  Widget _buildLoadingGrid() {
    return Column(
      children: List.generate(
        3,
        (index) => Container(
          margin: const EdgeInsets.only(bottom: 20),
          height: 300,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => _searchController.clear(),
            child: const Text('Clear Search'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red.shade400),
          const SizedBox(height: 16),
          Text(
            'Something went wrong',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              final propertyProvider = Provider.of<PropertyProvider>(
                context,
                listen: false,
              );
              propertyProvider.refreshData();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyCard(
    PropertyModel property,
    BuildContext context,
    int index,
  ) {
    String formattedPrice = '₦${property.price.toStringAsFixed(0)}';
    if (property.priceType.isNotEmpty) {
      formattedPrice += ' / ${property.priceType}';
    }

    String imageUrl = property.images.isNotEmpty ? property.images.first : '';

    // Use the type field which contains the category name from API
    String categoryDisplay = property.type;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: GestureDetector(
        onTap: () => _navigateToPropertyDetail(property),
        child:
            Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                            child: imageUrl.isNotEmpty
                                ? Image.network(
                                    imageUrl,
                                    height: 200,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        height: 200,
                                        color: Colors.grey.shade200,
                                        child: const Center(
                                          child: Icon(
                                            Icons.image_not_supported,
                                            size: 50,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      );
                                    },
                                    loadingBuilder:
                                        (context, child, loadingProgress) {
                                          if (loadingProgress == null)
                                            return child;
                                          return Container(
                                            height: 200,
                                            color: Colors.grey.shade200,
                                            child: const Center(
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                          );
                                        },
                                  )
                                : Container(
                                    height: 200,
                                    color: Colors.grey.shade200,
                                    child: const Center(
                                      child: Icon(
                                        Icons.apartment,
                                        size: 50,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                          ),
                          Container(
                            height: 200,
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(16),
                              ),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withOpacity(0.1),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            top: 12,
                            left: 12,
                            child:
                                Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        categoryDisplay,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    )
                                    .animate(
                                      delay: Duration(
                                        milliseconds: 200 + (index * 100),
                                      ),
                                    )
                                    .fadeIn(duration: 600.ms)
                                    .slideX(begin: -0.3),
                          ),
                          Positioned(
                            top: 12,
                            right: 12,
                            child:
                                Consumer<FavoritesProvider>(
                                      builder:
                                          (context, favoritesProvider, child) {
                                            final propertyForFav =
                                                Property.fromPropertyModel(
                                                  property,
                                                );
                                            final isFavorite = favoritesProvider
                                                .isFavorite(propertyForFav);
                                            return GestureDetector(
                                              onTap: () => _toggleFavorite(
                                                property,
                                                context,
                                              ),
                                              child: Container(
                                                padding: const EdgeInsets.all(
                                                  10,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  shape: BoxShape.circle,
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black
                                                          .withOpacity(0.15),
                                                      blurRadius: 8,
                                                      offset: const Offset(
                                                        0,
                                                        2,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                child: Icon(
                                                  isFavorite
                                                      ? Icons.favorite
                                                      : Icons.favorite_border,
                                                  color: isFavorite
                                                      ? Colors.red
                                                      : Colors.grey[600],
                                                  size: 22,
                                                ),
                                              ),
                                            );
                                          },
                                    )
                                    .animate(
                                      delay: Duration(
                                        milliseconds: 300 + (index * 100),
                                      ),
                                    )
                                    .fadeIn(duration: 600.ms),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                  property.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                    color: Colors.black87,
                                    height: 1.3,
                                  ),
                                )
                                .animate(
                                  delay: Duration(
                                    milliseconds: 100 + (index * 100),
                                  ),
                                )
                                .fadeIn(duration: 600.ms)
                                .slideY(begin: 0.3),
                            const SizedBox(height: 8),
                            Text(
                                  formattedPrice,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: AppColors.primary,
                                  ),
                                )
                                .animate(
                                  delay: Duration(
                                    milliseconds: 200 + (index * 100),
                                  ),
                                )
                                .fadeIn(duration: 600.ms)
                                .slideY(begin: 0.3),
                            const SizedBox(height: 12),
                            Row(
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      size: 16,
                                      color: Colors.grey[600],
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        property.location,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                          fontWeight: FontWeight.w500,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                )
                                .animate(
                                  delay: Duration(
                                    milliseconds: 300 + (index * 100),
                                  ),
                                )
                                .fadeIn(duration: 600.ms)
                                .slideX(begin: -0.3),
                            if (property.amenities.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: property.amenities.take(3).map((
                                  amenity,
                                ) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      amenity,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                            const SizedBox(height: 16),
                            SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 2,
                                      shadowColor: AppColors.primary
                                          .withOpacity(0.3),
                                    ),
                                    onPressed: () => _handleBookNow(property),
                                    child: const Text(
                                      "Book Now",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                )
                                .animate(
                                  delay: Duration(
                                    milliseconds: 400 + (index * 100),
                                  ),
                                )
                                .fadeIn(duration: 600.ms)
                                .slideY(begin: 0.5),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
                .animate(delay: Duration(milliseconds: index * 150))
                .fadeIn(duration: 800.ms)
                .slideY(begin: 0.3),
      ),
    );
  }
}
