import 'package:choiceproperty/features/home/property/property.dart';
import 'package:flutter/foundation.dart';

class FavoritesProvider extends ChangeNotifier {
  final List<Property> _favorites = [];

  List<Property> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(Property property) {
    return _favorites.any((fav) => fav.title == property.title);
  }

  // ADD THIS MISSING METHOD
  void addFavorite(Property property) {
    if (!isFavorite(property)) {
      _favorites.add(property);
      notifyListeners();
    }
  }

  void toggleFavorite(Property property) {
    if (isFavorite(property)) {
      _favorites.removeWhere((fav) => fav.title == property.title);
    } else {
      _favorites.add(property);
    }
    notifyListeners();
  }

  void removeFavorite(Property property) {
    _favorites.removeWhere((fav) => fav.title == property.title);
    notifyListeners();
  }

  void clearFavorites() {
    _favorites.clear();
    notifyListeners();
  }

  int get favoritesCount => _favorites.length;
}
