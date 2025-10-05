import 'dart:convert';

import 'package:http/http.dart' as http;

class BookingService {
  static const String baseUrl =
      'https://1stchoice-api-production.up.railway.app';

  // Create booking - FIXED: propertyId in URL, not body
  static Future<Map<String, dynamic>> createBooking({
    required String token,
    required String propertyId,
    required String name,
    required String email,
    required String phone,
    required String message,
  }) async {
    try {
      print('📤 Sending booking request to: $baseUrl/bookings/$propertyId');
      print('📝 Request body:');
      print('  - name: $name');
      print('  - phone: $phone');
      print('  - address: $email');
      print('  - message: $message');
      print('  - bookingType: APARTMENT_VIEWING');

      final response = await http.post(
        Uri.parse('$baseUrl/bookings/$propertyId'), // FIXED: propertyId in URL
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'name': name,
          'phone': phone,
          'address': email,
          'message': message,
          'bookingType': 'APARTMENT_VIEWING',
          'scheduleTime': _getDefaultScheduleTime(),
        }),
      );

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      final responseData = json.decode(response.body);
      String messageText = _extractSafeMessage(responseData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': messageText,
          'data': responseData['data'],
        };
      } else {
        return {'success': false, 'message': messageText};
      }
    } catch (e) {
      print('❌ Booking error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Create public booking (without authentication) - FIXED: propertyId in URL
  static Future<Map<String, dynamic>> createPublicBooking({
    required String propertyId,
    required String name,
    required String email,
    required String phone,
    required String message,
  }) async {
    try {
      print(
        '📤 Sending PUBLIC booking request to: $baseUrl/bookings/$propertyId',
      );
      print('📝 Request body:');
      print('  - name: $name');
      print('  - phone: $phone');
      print('  - address: $email');
      print('  - message: $message');
      print('  - bookingType: APARTMENT_VIEWING');

      final response = await http.post(
        Uri.parse('$baseUrl/bookings/$propertyId'), // FIXED: propertyId in URL
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name,
          'phone': phone,
          'address': email,
          'message': message,
          'bookingType': 'APARTMENT_VIEWING',
          'scheduleTime': _getDefaultScheduleTime(),
        }),
      );

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      final responseData = json.decode(response.body);

      // Debug logging to see actual response structure
      print('🔍 Response type analysis:');
      print('  - responseData type: ${responseData.runtimeType}');
      print('  - message type: ${responseData['message']?.runtimeType}');
      print('  - error type: ${responseData['error']?.runtimeType}');
      print('  - data type: ${responseData['data']?.runtimeType}');

      String messageText = _extractSafeMessage(responseData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': messageText.isEmpty
              ? 'Booking request submitted successfully'
              : messageText,
          'data': responseData['data'] ?? responseData,
        };
      } else {
        return {
          'success': false,
          'message': messageText.isEmpty
              ? 'Booking failed with status ${response.statusCode}'
              : messageText,
        };
      }
    } catch (e) {
      print('❌ Public booking error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Helper method to safely extract message from response
  static String _extractSafeMessage(Map<String, dynamic> responseData) {
    dynamic message = responseData['message'];
    dynamic error = responseData['error'];

    // Handle message field
    if (message is String) {
      return message;
    } else if (message is List) {
      return message.join(', ');
    }
    // Handle error field if message is not available
    else if (error is String) {
      return error;
    } else if (error is List) {
      return error.join(', ');
    }
    // Handle cases where errors might be in different fields
    else if (responseData['errors'] is List) {
      return (responseData['errors'] as List).join(', ');
    }
    // Handle validation errors structure
    else if (responseData['validationErrors'] is Map) {
      final errors = <String>[];
      (responseData['validationErrors'] as Map).forEach((key, value) {
        if (value is List) {
          errors.add('$key: ${value.join(', ')}');
        } else {
          errors.add('$key: $value');
        }
      });
      return errors.join('; ');
    }
    // Default case
    else {
      return '';
    }
  }

  // Helper method to get default schedule time (tomorrow at 10 AM UTC)
  static String _getDefaultScheduleTime() {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1, 10, 0);
    return tomorrow.toUtc().toIso8601String();
  }

  // Get user's bookings
  static Future<Map<String, dynamic>> getUserBookings(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/bookings/my-bookings'),
        headers: {'Authorization': 'Bearer $token'},
      );

      print('📥 Get bookings response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'success': true,
          'bookings': data['data'] ?? [],
          'message': data['message'] ?? 'Bookings loaded successfully',
        };
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Failed to load bookings',
        };
      }
    } catch (e) {
      print('❌ Get bookings error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Get booking by ID
  static Future<Map<String, dynamic>> getBookingById(
    String token,
    String bookingId,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/bookings/$bookingId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      print('📥 Get booking by ID response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'success': true,
          'booking': data['data'],
          'message': data['message'] ?? 'Booking loaded successfully',
        };
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Booking not found',
        };
      }
    } catch (e) {
      print('❌ Get booking by ID error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Cancel booking
  static Future<Map<String, dynamic>> cancelBooking(
    String token,
    String bookingId,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/bookings/$bookingId/cancel'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📥 Cancel booking response: ${response.statusCode}');

      final responseData = json.decode(response.body);
      String messageText = _extractSafeMessage(responseData);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': messageText.isEmpty
              ? 'Booking cancelled successfully'
              : messageText,
          'data': responseData['data'],
        };
      } else {
        return {
          'success': false,
          'message': messageText.isEmpty
              ? 'Failed to cancel booking'
              : messageText,
        };
      }
    } catch (e) {
      print('❌ Cancel booking error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }
}
