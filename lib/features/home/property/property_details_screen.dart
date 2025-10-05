import 'package:choiceproperty/Themes/app_color.dart';
import 'package:choiceproperty/features/home/models/property_model.dart';
import 'package:choiceproperty/features/home/property/property.dart';
import 'package:choiceproperty/features/home/property/widgets/contact_from_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../Favorite/provider/favorte_prover.dart';

class AnimatedPropertyDetailScreen extends StatefulWidget {
  final Property property;
  final PropertyModel? propertyModel;

  const AnimatedPropertyDetailScreen({
    super.key,
    required this.property,
    this.propertyModel,
  });

  @override
  State<AnimatedPropertyDetailScreen> createState() =>
      _AnimatedPropertyDetailScreenState();
}

class _AnimatedPropertyDetailScreenState
    extends State<AnimatedPropertyDetailScreen>
    with TickerProviderStateMixin {
  late AnimationController _headerController;
  late AnimationController _contentController;
  late AnimationController _fabController;
  late ScrollController _scrollController;
  late PageController _imagePageController;

  bool _isScrolled = false;
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();

    // Debug: Print property information
    print('🏠 Property Detail Screen Initialized');
    if (widget.propertyModel != null) {
      print('📊 Property Type: ${widget.propertyModel!.type}');
      print('📊 Price: ${widget.propertyModel!.price}');
      print('📊 Category ID: ${widget.propertyModel!.apartmentCategoryId}');
      print('📊 Images: ${widget.propertyModel!.images.length}');
      print('📊 Amenities: ${widget.propertyModel!.amenities.length}');
    }

    _headerController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _contentController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scrollController = ScrollController();
    _imagePageController = PageController();

    _scrollController.addListener(() {
      if (_scrollController.offset > 100 && !_isScrolled) {
        setState(() => _isScrolled = true);
      } else if (_scrollController.offset <= 100 && _isScrolled) {
        setState(() => _isScrolled = false);
      }
    });

    // Start animations
    _headerController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _contentController.forward();
    });
    Future.delayed(const Duration(milliseconds: 800), () {
      _fabController.forward();
    });
  }

  @override
  void dispose() {
    _headerController.dispose();
    _contentController.dispose();
    _fabController.dispose();
    _scrollController.dispose();
    _imagePageController.dispose();
    super.dispose();
  }

  // Get images from PropertyModel or fallback to Property
  List<String> get propertyImages {
    if (widget.propertyModel != null &&
        widget.propertyModel!.images.isNotEmpty) {
      return widget.propertyModel!.images;
    }
    if (widget.property.image.isNotEmpty) {
      return [widget.property.image];
    }
    return [];
  }

  // Get formatted price - EXACT same logic as home screen
  String get formattedPrice {
    if (widget.propertyModel != null) {
      String price = '₦${widget.propertyModel!.price.toStringAsFixed(0)}';
      if (widget.propertyModel!.priceType.isNotEmpty) {
        price += ' / ${widget.propertyModel!.priceType}';
      }
      return price;
    }
    return widget.property.price;
  }

  // FIXED: Use the EXACT same logic as home screen for category detection
  bool get isForSale {
    if (widget.propertyModel != null) {
      // Use the 'type' field which contains the category name from API
      // This matches exactly what's used in home screen
      return widget.propertyModel!.type.toLowerCase().contains('sale');
    }
    // Fallback to price type check if type is not available
    final priceType = widget.property.price.toLowerCase();
    return priceType.contains('annual') ||
        priceType.contains('sale') ||
        priceType.contains('yearly');
  }

  // Get property type label - EXACT same as home screen
  String get propertyTypeLabel {
    if (widget.propertyModel != null) {
      // Use the actual type from PropertyModel (comes from apartmentCategory.name)
      return widget.propertyModel!.type;
    }
    return isForSale ? 'For Sale' : 'For Rent';
  }

  // Get title from PropertyModel
  String get propertyTitle {
    if (widget.propertyModel != null) {
      return widget.propertyModel!.title;
    }
    return widget.property.title;
  }

  // Get location from PropertyModel
  String get propertyLocation {
    if (widget.propertyModel != null) {
      return widget.propertyModel!.location;
    }
    return widget.property.location;
  }

  // Get description from PropertyModel or use default
  String get propertyDescription {
    if (widget.propertyModel != null &&
        widget.propertyModel!.description.isNotEmpty) {
      return widget.propertyModel!.description;
    }
    return 'Beautiful property with premium finishes. This home features modern amenities and is located in a prime area. Perfect for families looking for comfort and style.';
  }

  // Get amenities from PropertyModel or Property
  List<Object> get propertyAmenities {
    if (widget.propertyModel != null &&
        widget.propertyModel!.amenities.isNotEmpty) {
      return widget.propertyModel!.amenities;
    }
    // Fallback to features from the Property object if available
    if (widget.property.features.isNotEmpty) {
      return widget.property.features;
    }
    // Default amenities
    return [
      'Air Conditioning',
      'Heating',
      'Security',
      'Parking',
      'Garden',
      'Balcony',
    ];
  }

  // Get stats from PropertyModel - using actual data
  Map<String, String> get propertyStats {
    if (widget.propertyModel != null) {
      return {
        'Bedrooms': widget.propertyModel!.bedrooms.toString(),
        'Bathrooms': widget.propertyModel!.bathrooms.toString(),
        'Sq Ft': widget.propertyModel!.area?.toStringAsFixed(0) ?? 'N/A',
        'Parking': widget.propertyModel!.parkingSpaces?.toString() ?? 'N/A',
      };
    }
    // Fallback to default values
    return {
      'Bedrooms': '3',
      'Bathrooms': '2',
      'Sq Ft': '1,200',
      'Parking': '2',
    };
  }

  // Get property type for the badge
  String get propertyTypeForBadge {
    if (widget.propertyModel != null) {
      return widget.propertyModel!.type;
    }
    return widget.property.type;
  }

  @override
  Widget build(BuildContext context) {
    final images = propertyImages;
    final hasImages = images.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Animated App Bar with Image Gallery
          SliverAppBar(
            expandedHeight: 300,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: _isScrolled
                ? AppColors.primary
                : Colors.transparent,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ).animate().fadeIn(duration: 600.ms).scale(delay: 200.ms),
            actions: [
              Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Consumer<FavoritesProvider>(
                      builder: (context, favProvider, _) {
                        final isFavorite = favProvider.isFavorite(
                          widget.property,
                        );
                        return IconButton(
                          icon: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? Colors.red : Colors.white,
                          ),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            favProvider.toggleFavorite(widget.property);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isFavorite
                                      ? 'Removed from favorites'
                                      : 'Added to favorites',
                                ),
                                backgroundColor: AppColors.primary,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  )
                  .animate()
                  .fadeIn(duration: 600.ms, delay: 100.ms)
                  .scale(delay: 300.ms),
              Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.share, color: Colors.white),
                      onPressed: () {
                        _shareProperty();
                      },
                    ),
                  )
                  .animate()
                  .fadeIn(duration: 600.ms, delay: 200.ms)
                  .scale(delay: 400.ms),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Image Gallery
                  if (hasImages)
                    PageView.builder(
                      controller: _imagePageController,
                      onPageChanged: (index) {
                        setState(() => _currentImageIndex = index);
                      },
                      itemCount: images.length,
                      itemBuilder: (context, index) {
                        final imageUrl = images[index];
                        return Hero(
                          tag:
                              'property_${widget.propertyModel?.id ?? widget.property.id}_$imageUrl',
                          child: Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey.shade300,
                                child: const Center(
                                  child: Icon(
                                    Icons.image_not_supported,
                                    size: 50,
                                    color: Colors.grey,
                                  ),
                                ),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                color: Colors.grey.shade200,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    value:
                                        loadingProgress.expectedTotalBytes !=
                                            null
                                        ? loadingProgress
                                                  .cumulativeBytesLoaded /
                                              loadingProgress
                                                  .expectedTotalBytes!
                                        : null,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    )
                  else
                    Container(
                      color: Colors.grey.shade300,
                      child: const Center(
                        child: Icon(
                          Icons.apartment,
                          size: 80,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.3),
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                  // Image indicators
                  if (images.length > 1)
                    Positioned(
                      bottom: 100,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: images.asMap().entries.map((entry) {
                          return Container(
                            width: _currentImageIndex == entry.key ? 24 : 8,
                            height: 8,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              color: _currentImageIndex == entry.key
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.4),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  // Image counter
                  if (images.length > 1)
                    Positioned(
                      top: 60,
                      right: 20,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_currentImageIndex + 1}/${images.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  // For Rent / For Sale Badge - EXACT same logic as home screen
                  Positioned(
                    top: 60,
                    left: 20,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        propertyTypeLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.3),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                              formattedPrice,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                            .animate(controller: _headerController)
                            .fadeIn(duration: 800.ms, delay: 400.ms)
                            .slideY(begin: 0.3),
                        const SizedBox(height: 8),
                        Row(
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  color: Colors.white70,
                                  size: 18,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    propertyLocation,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ],
                            )
                            .animate(controller: _headerController)
                            .fadeIn(duration: 800.ms, delay: 600.ms)
                            .slideY(begin: 0.3),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content Section
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPropertyTitleSection(),
                    const SizedBox(height: 24),
                    _buildQuickStats(),
                    const SizedBox(height: 32),
                    _buildDescriptionSection(),
                    const SizedBox(height: 32),
                    _buildAmenitiesSection(),
                    const SizedBox(height: 32),
                    if (widget.propertyModel?.owner != null)
                      _buildOwnerSection(),
                    const SizedBox(height: 32),
                    ContactFormWidget(
                      controller: _contentController,
                      propertyId:
                          widget.propertyModel?.id ?? widget.property.id,
                      propertyTitle: propertyTitle,
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  void _shareProperty() {
    // Simple share functionality
    final shareText =
        'Check out this property: $propertyTitle - $formattedPrice at $propertyLocation';
    // You can integrate with share_plus package for actual sharing
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Share: $shareText'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildPropertyTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
              propertyTitle,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            )
            .animate(controller: _contentController)
            .fadeIn(duration: 600.ms)
            .slideY(begin: 0.3),
        const SizedBox(height: 12),
        Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    propertyTypeForBadge,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (widget.propertyModel?.isFeatured ?? false)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.star, size: 14, color: Colors.amber),
                        SizedBox(width: 4),
                        Text(
                          'Featured',
                          style: TextStyle(
                            color: Colors.amber,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            )
            .animate(controller: _contentController)
            .fadeIn(duration: 600.ms, delay: 200.ms)
            .scale(delay: 200.ms),
      ],
    );
  }

  Widget _buildQuickStats() {
    final stats = propertyStats;
    final statsList = [
      {'icon': Icons.bed, 'label': 'Bedrooms', 'value': stats['Bedrooms']!},
      {
        'icon': Icons.bathtub,
        'label': 'Bathrooms',
        'value': stats['Bathrooms']!,
      },
      {'icon': Icons.square_foot, 'label': 'Sq Ft', 'value': stats['Sq Ft']!},
      {
        'icon': Icons.local_parking,
        'label': 'Parking',
        'value': stats['Parking']!,
      },
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.05),
            AppColors.primary.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: statsList.asMap().entries.map((entry) {
          final index = entry.key;
          final stat = entry.value;
          return Expanded(
            child:
                Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            stat['icon'] as IconData,
                            color: AppColors.primary,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          stat['value'] as String,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          stat['label'] as String,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    )
                    .animate(controller: _contentController)
                    .fadeIn(
                      duration: 600.ms,
                      delay: Duration(milliseconds: 300 + (index * 100)),
                    )
                    .slideY(begin: 0.3),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDescriptionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
              'Description',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            )
            .animate(controller: _contentController)
            .fadeIn(duration: 600.ms, delay: 400.ms)
            .slideX(begin: -0.3),
        const SizedBox(height: 12),
        Text(
              propertyDescription,
              style: const TextStyle(
                color: Colors.grey,
                height: 1.6,
                fontSize: 16,
              ),
            )
            .animate(controller: _contentController)
            .fadeIn(duration: 800.ms, delay: 600.ms)
            .slideY(begin: 0.2),
      ],
    );
  }

  Widget _buildAmenitiesSection() {
    final amenities = propertyAmenities;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
              'Amenities & Features',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            )
            .animate(controller: _contentController)
            .fadeIn(duration: 600.ms, delay: 600.ms)
            .slideX(begin: -0.3),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: amenities.asMap().entries.map((entry) {
            final index = entry.key;
            final amenity = entry.value;
            return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: AppColors.primary,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      // Text(
                      //   amenity,
                      //   style: TextStyle(
                      //     color: AppColors.primary,
                      //     fontWeight: FontWeight.w500,
                      //   ),
                      // ),
                    ],
                  ),
                )
                .animate(controller: _contentController)
                .fadeIn(
                  duration: 400.ms,
                  delay: Duration(milliseconds: 800 + (index * 50)),
                )
                .scale(delay: Duration(milliseconds: 800 + (index * 50)));
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildOwnerSection() {
    final owner = widget.propertyModel!.owner!;

    return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Property Owner',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.primary,
                    child: owner.avatar != null
                        ? ClipOval(
                            child: Image.network(
                              owner.avatar!,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.person,
                                  size: 30,
                                  color: Colors.white,
                                );
                              },
                            ),
                          )
                        : const Icon(
                            Icons.person,
                            size: 30,
                            color: Colors.white,
                          ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              owner.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (owner.isVerified) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.verified,
                                size: 16,
                                color: Colors.blue.shade600,
                              ),
                            ],
                          ],
                        ),
                        if (owner.company != null)
                          Text(
                            owner.company!,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        if (owner.rating != null)
                          Row(
                            children: [
                              Icon(Icons.star, size: 16, color: Colors.amber),
                              const SizedBox(width: 4),
                              Text(
                                '${owner.rating!.toStringAsFixed(1)} (${owner.reviewCount ?? 0} reviews)',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        )
        .animate(controller: _contentController)
        .fadeIn(duration: 600.ms, delay: 700.ms)
        .slideY(begin: 0.3);
  }

  Widget _buildFloatingActionButton() {
    return Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 20),
          child: ElevatedButton.icon(
            onPressed: () {
              _scrollController.animateTo(
                _scrollController.position.maxScrollExtent,
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 8,
            ),
            icon: const Icon(Icons.calendar_today),
            label: const Text(
              'Schedule Viewing',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        )
        .animate(controller: _fabController)
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.5);
  }
}
