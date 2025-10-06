class PropertyModel {
  final String id;
  final String title;
  final String description;
  final double price;
  final String location;
  final String? address;
  final int bedrooms;
  final int bathrooms;
  final double? area;
  final String type;
  final String status;
  final bool isFeatured;
  final bool isAvailable;
  final List<String> images;
  final List<String> amenities;
  final PropertyOwner? owner;
  final DateTime createdAt;
  final DateTime updatedAt;
  final double? latitude;
  final double? longitude;
  final String currency;
  final String priceType;
  final int? floors;
  final int? parkingSpaces;
  final bool? furnished;
  final String? propertyCondition;
  final double? rating;
  final int? reviewCount;
  final String? apartmentCategoryId;
  final String? publicIds;
  final String categoryName; // NEW: Backend category name

  PropertyModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.location,
    this.address,
    required this.bedrooms,
    required this.bathrooms,
    this.area,
    required this.type,
    required this.status,
    this.isFeatured = false,
    this.isAvailable = true,
    this.images = const [],
    this.amenities = const [],
    this.owner,
    required this.createdAt,
    required this.updatedAt,
    this.latitude,
    this.longitude,
    this.currency = 'NGN',
    this.priceType = 'ANNUAL',
    this.floors,
    this.parkingSpaces,
    this.furnished,
    this.propertyCondition,
    this.rating,
    this.reviewCount,
    this.apartmentCategoryId,
    this.publicIds,
    required this.categoryName, // NEW: Required field
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    print('🔍 Parsing property: ${json['title']}');

    // Parse bedrooms from features array
    int bedroomCount = 0;
    int bathroomCount = 0;
    List<String> amenitiesList = [];

    if (json['features'] != null && json['features'] is List) {
      for (var feature in json['features']) {
        String featureName = feature['featureName'] ?? '';
        amenitiesList.add(featureName);

        // Extract bedroom count
        if (featureName.toLowerCase().contains('bedroom')) {
          RegExp regex = RegExp(r'(\d+)');
          var match = regex.firstMatch(featureName);
          if (match != null) {
            bedroomCount = int.tryParse(match.group(1) ?? '0') ?? 0;
          }
        }

        // Extract bathroom count
        if (featureName.toLowerCase().contains('bathroom')) {
          RegExp regex = RegExp(r'(\d+)');
          var match = regex.firstMatch(featureName);
          if (match != null) {
            bathroomCount = int.tryParse(match.group(1) ?? '0') ?? 0;
          }
        }
      }
    }

    // Parse images from gallery array
    List<String> imageList = [];
    if (json['gallery'] != null && json['gallery'] is List) {
      for (var gallery in json['gallery']) {
        if (gallery['imageUrl'] != null) {
          imageList.add(gallery['imageUrl']);
        }
      }
    }

    // Get category name from apartmentCategory - THIS IS THE KEY PART
    String categoryName = 'All';
    String propertyType = 'Apartment';
    if (json['apartmentCategory'] != null &&
        json['apartmentCategory']['name'] != null) {
      categoryName = json['apartmentCategory']['name'];
      propertyType = categoryName;
    }

    print('📂 Category: $categoryName');

    // Parse price
    double propertyPrice = 0.0;
    if (json['price'] != null) {
      if (json['price'] is String) {
        propertyPrice = double.tryParse(json['price']) ?? 0.0;
      } else if (json['price'] is num) {
        propertyPrice = json['price'].toDouble();
      }
    }

    // Parse dates
    DateTime createdDate = DateTime.now();
    DateTime updatedDate = DateTime.now();

    if (json['createdAt'] != null) {
      createdDate = DateTime.tryParse(json['createdAt']) ?? DateTime.now();
    }
    if (json['updatedAt'] != null) {
      updatedDate = DateTime.tryParse(json['updatedAt']) ?? DateTime.now();
    }

    return PropertyModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? 'Untitled Property',
      description: json['description'] ?? '',
      price: propertyPrice,
      location: json['location'] ?? '',
      address: json['address'],
      bedrooms: bedroomCount,
      bathrooms: bathroomCount,
      area: json['area'] != null
          ? double.tryParse(json['area'].toString())
          : null,
      type: propertyType,
      status: json['status'] ?? 'available',
      isFeatured: json['isFeatured'] ?? json['is_featured'] ?? false,
      isAvailable: json['isAvailable'] ?? json['is_available'] ?? true,
      images: imageList,
      amenities: amenitiesList,
      owner: json['owner'] != null
          ? PropertyOwner.fromJson(json['owner'])
          : null,
      createdAt: createdDate,
      updatedAt: updatedDate,
      latitude: json['latitude'] != null
          ? double.tryParse(json['latitude'].toString())
          : null,
      longitude: json['longitude'] != null
          ? double.tryParse(json['longitude'].toString())
          : null,
      currency: json['currency'] ?? 'NGN',
      priceType: json['paymentPlan'] ?? json['priceType'] ?? 'ANNUAL',
      floors: json['floors'],
      parkingSpaces: json['parkingSpaces'],
      furnished: json['furnished'],
      propertyCondition: json['condition'],
      rating: json['rating'] != null
          ? double.tryParse(json['rating'].toString())
          : null,
      reviewCount: json['reviewCount'] ?? json['_count']?['favoriteUsers'],
      apartmentCategoryId: json['apartmentCategoryId'],
      publicIds: json['publicIds'],
      categoryName: categoryName, // NEW: Store backend category name
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'location': location,
      'address': address,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'area': area,
      'type': type,
      'status': status,
      'is_featured': isFeatured,
      'is_available': isAvailable,
      'images': images,
      'amenities': amenities,
      'owner': owner?.toJson(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'currency': currency,
      'price_type': priceType,
      'floors': floors,
      'parking_spaces': parkingSpaces,
      'furnished': furnished,
      'condition': propertyCondition,
      'rating': rating,
      'review_count': reviewCount,
      'categoryName': categoryName,
    };
  }

  // Convert PropertyModel to Property (for backward compatibility with detail screen)
  Map<String, dynamic> toProperty() {
    return {
      'id': id,
      'title': title,
      'location': location,
      'type': type,
      'image': images.isNotEmpty ? images.first : '',
      'price': '₦${price.toStringAsFixed(0)} / $priceType',
      'features': amenities.map((amenity) => amenity).toList(),
    };
  }
}

class PropertyOwner {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? avatar;
  final String? company;
  final double? rating;
  final int? reviewCount;
  final bool isVerified;

  PropertyOwner({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatar,
    this.company,
    this.rating,
    this.reviewCount,
    this.isVerified = false,
  });

  factory PropertyOwner.fromJson(Map<String, dynamic> json) {
    return PropertyOwner(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? json['full_name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? json['phone_number'],
      avatar: json['avatar'] ?? json['profile_image'],
      company: json['company'] ?? json['company_name'],
      rating: json['rating'] != null
          ? double.tryParse(json['rating'].toString())
          : null,
      reviewCount: json['review_count'] ?? json['reviews_count'],
      isVerified: json['is_verified'] ?? json['verified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'company': company,
      'rating': rating,
      'review_count': reviewCount,
      'is_verified': isVerified,
    };
  }
}
