// Legacy Property class for backward compatibility
class Property {
  final String id; // Add this field
  final String title;
  final String location;
  final String type;
  final String image;
  final String price;
  final List<PropertyFeature> features;

  Property({
    required this.id, // Add this
    required this.title,
    required this.location,
    required this.type,
    required this.image,
    required this.price,
    required this.features,
  });

  // Create Property from PropertyModel
  factory Property.fromPropertyModel(dynamic propertyModel) {
    // Handle both PropertyModel and Map
    Map<String, dynamic> data;

    if (propertyModel is Map<String, dynamic>) {
      data = propertyModel;
    } else {
      // Convert PropertyModel to Map using toProperty method
      data = propertyModel.toProperty() as Map<String, dynamic>;
    }

    // Parse features
    List<PropertyFeature> featuresList = [];
    if (data['features'] is List) {
      for (var feature in data['features']) {
        if (feature is String) {
          // Simple string feature - create a basic PropertyFeature
          featuresList.add(
            PropertyFeature(image: data['image'] ?? '', label: feature),
          );
        } else if (feature is PropertyFeature) {
          featuresList.add(feature);
        }
      }
    }

    // If no features, create some default ones based on the property data
    if (featuresList.isEmpty && data['image'] != null) {
      featuresList = [
        PropertyFeature(image: data['image'], label: 'Main View'),
      ];
    }

    return Property(
      id: data['id'] ?? '', // Add this - get ID from data
      title: data['title'] ?? 'Property',
      location: data['location'] ?? '',
      type: data['type'] ?? 'Apartment',
      image: data['image'] ?? '',
      price: data['price']?.toString() ?? '',
      features: featuresList,
    );
  }
}

class PropertyFeature {
  final String image;
  final String label;

  PropertyFeature({required this.image, required this.label});
}
