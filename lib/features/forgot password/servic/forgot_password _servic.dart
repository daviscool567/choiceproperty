// import 'dart:convert';
//
// import 'package:http/http.dart' as http;
//
// class ForgotPasswordResponse {
//   final bool success;
//   final String message;
//
//   ForgotPasswordResponse({required this.success, required this.message});
//
//   factory ForgotPasswordResponse.fromJson(Map<String, dynamic> json) {
//     return ForgotPasswordResponse(
//       success: json['success'] ?? false,
//       message: json['message'] ?? 'Unknown error',
//     );
//   }
// }
//
// class AuthService {
//   static const String baseUrl =
//       'https://1stchoice-api-production.up.railway.app';
//
//   static Future<ForgotPasswordResponse> forgotPassword(String email) async {
//     final uri = Uri.parse('$baseUrl/auth/forgot-password');
//
//     final response = await http.post(
//       uri,
//       headers: {
//         'Content-Type': 'application/json',
//         'Accept': 'application/json',
//       },
//       body: json.encode({'email': email}),
//     );
//
//     if (response.statusCode == 200 || response.statusCode == 201) {
//       final jsonData = json.decode(response.body);
//       return ForgotPasswordResponse.fromJson(jsonData);
//     } else {
//       throw Exception(
//         'Failed to send forgot password request. Status: ${response.statusCode}',
//       );
//     }
//   }
// }
