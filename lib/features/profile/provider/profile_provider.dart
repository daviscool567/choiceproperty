import 'package:choiceproperty/features/Favorite/provider/favorte_prover.dart';
import 'package:flutter/foundation.dart';

import '../../servics/booking_service.dart';
import '../models/user_status_model.dart';

class ProfileProvider extends ChangeNotifier {
  UserStatsModel _stats = UserStatsModel(
    propertiesViewed: 0,
    propertiesLoved: 0,
    propertiesBooked: 0,
  );

  UserStatsModel get stats => _stats;

  Future<void> loadUserStats(
    String token,
    FavoritesProvider favProvider,
  ) async {
    try {
      // Get bookings count
      final bookingsResult = await BookingService.getUserBookings(token);
      final bookingsCount = bookingsResult['success'] == true
          ? (bookingsResult['bookings'] as List).length
          : 0;

      // Get favorites count from favorites provider
      final favoritesCount = favProvider.favorites.length;

      // For now, we'll track viewed properties locally
      // In a real app, this would come from the backend
      _stats = UserStatsModel(
        propertiesViewed: _stats.propertiesViewed,
        propertiesLoved: favoritesCount,
        propertiesBooked: bookingsCount,
      );

      notifyListeners();
    } catch (e) {
      print('Error loading user stats: $e');
    }
  }

  void incrementViewedProperties() {
    _stats = UserStatsModel(
      propertiesViewed: _stats.propertiesViewed + 1,
      propertiesLoved: _stats.propertiesLoved,
      propertiesBooked: _stats.propertiesBooked,
    );
    notifyListeners();
  }

  // Update loved properties count when favorites change
  void updateLovedPropertiesCount(int count) {
    _stats = UserStatsModel(
      propertiesViewed: _stats.propertiesViewed,
      propertiesLoved: count,
      propertiesBooked: _stats.propertiesBooked,
    );
    notifyListeners();
  }

  // Update booked properties count
  void updateBookedPropertiesCount(int count) {
    _stats = UserStatsModel(
      propertiesViewed: _stats.propertiesViewed,
      propertiesLoved: _stats.propertiesLoved,
      propertiesBooked: count,
    );
    notifyListeners();
  }
}
