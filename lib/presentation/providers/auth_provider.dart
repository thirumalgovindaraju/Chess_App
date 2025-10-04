// // lib/providers/auth_provider.dart - Fixed Email & SMS Service
//
// import 'package:flutter/foundation.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
//
// enum LoginMethod { sms, whatsapp, email, username }
//
// class AuthProvider with ChangeNotifier {
//   bool _isLoading = false;
//   bool _isAuthenticated = false;
//   String? _errorMessage;
//   String? _userId;
//   String? _userEmail;
//   String? _userPhone;
//
//   // Your backend API base URL - UPDATE THIS!
//   // For local testing, use your computer's IP address
//   static const String _baseUrl = 'http://192.168.1.8:3000/api/auth';
//
//   bool get isLoading => _isLoading;
//   bool get isAuthenticated => _isAuthenticated;
//   String? get errorMessage => _errorMessage;
//   String? get userId => _userId;
//   String? get userEmail => _userEmail;
//   String? get userPhone => _userPhone;
//
//   /// Send verification code via SMS, WhatsApp, or Email
//   Future<void> sendVerificationCode(LoginMethod method, String recipient) async {
//     _isLoading = true;
//     _errorMessage = null;
//     notifyListeners();
//
//     try {
//       String endpoint;
//       Map<String, dynamic> body;
//
//       switch (method) {
//         case LoginMethod.sms:
//           endpoint = '/auth/send-sms-code';
//           body = {
//             'phoneNumber': recipient,
//             'countryCode': recipient.substring(0, 3), // Extract country code
//           };
//           break;
//
//         case LoginMethod.whatsapp:
//           endpoint = '/auth/send-whatsapp-code';
//           body = {
//             'phoneNumber': recipient,
//             'countryCode': recipient.substring(0, 3),
//           };
//           break;
//
//         case LoginMethod.email:
//           endpoint = '/auth/send-email-code';
//           body = {
//             'email': recipient,
//           };
//           break;
//
//         default:
//           throw Exception('Invalid login method');
//       }
//
//       final response = await http.post(
//         Uri.parse('$_baseUrl$endpoint'),
//         headers: {
//           'Content-Type': 'application/json',
//         },
//         body: json.encode(body),
//       ).timeout(
//         const Duration(seconds: 30),
//         onTimeout: () {
//           throw Exception('Request timeout. Please check your internet connection.');
//         },
//       );
//
//       if (response.statusCode == 200 || response.statusCode == 201) {
//         final data = json.decode(response.body);
//
//         // Success
//         if (data['success'] == true || data['status'] == 'success') {
//           _isLoading = false;
//           notifyListeners();
//         } else {
//           throw Exception(data['message'] ?? 'Failed to send verification code');
//         }
//       } else {
//         final errorData = json.decode(response.body);
//         throw Exception(errorData['message'] ?? 'Failed to send verification code');
//       }
//     } catch (e) {
//       _errorMessage = e.toString().replaceAll('Exception: ', '');
//       _isLoading = false;
//       notifyListeners();
//       rethrow;
//     }
//   }
//
//   /// Login with SMS
//   Future<void> loginWithSMS(String phoneNumber, String code) async {
//     await _login('/auth/verify-sms', {
//       'phoneNumber': phoneNumber,
//       'verificationCode': code,
//     });
//   }
//
//   /// Login with WhatsApp
//   Future<void> loginWithWhatsApp(String phoneNumber, String code) async {
//     await _login('/auth/verify-whatsapp', {
//       'phoneNumber': phoneNumber,
//       'verificationCode': code,
//     });
//   }
//
//   /// Login with Email
//   Future<void> loginWithEmail(String email, String code) async {
//     await _login('/auth/verify-email', {
//       'email': email,
//       'verificationCode': code,
//     });
//   }
//
//   /// Login with Username & Password
//   Future<void> loginWithUsername(String username, String password) async {
//     await _login('/auth/login-username', {
//       'username': username,
//       'password': password,
//     });
//   }
//
//   /// Generic login function
//   Future<void> _login(String endpoint, Map<String, dynamic> body) async {
//     _isLoading = true;
//     _errorMessage = null;
//     notifyListeners();
//
//     try {
//       final response = await http.post(
//         Uri.parse('$_baseUrl$endpoint'),
//         headers: {
//           'Content-Type': 'application/json',
//         },
//         body: json.encode(body),
//       ).timeout(
//         const Duration(seconds: 30),
//         onTimeout: () {
//           throw Exception('Request timeout. Please check your internet connection.');
//         },
//       );
//
//       if (response.statusCode == 200 || response.statusCode == 201) {
//         final data = json.decode(response.body);
//
//         if (data['success'] == true || data['token'] != null) {
//           _isAuthenticated = true;
//           _userId = data['userId'] ?? data['user']?['id'];
//
//           // Store user info
//           if (data['user'] != null) {
//             _userEmail = data['user']['email'];
//             _userPhone = data['user']['phoneNumber'];
//           }
//
//           // Save token for future requests
//           // You should use secure storage here (flutter_secure_storage)
//           final token = data['token'];
//
//           _isLoading = false;
//           notifyListeners();
//         } else {
//           throw Exception(data['message'] ?? 'Login failed');
//         }
//       } else {
//         final errorData = json.decode(response.body);
//         throw Exception(errorData['message'] ?? 'Login failed');
//       }
//     } catch (e) {
//       _errorMessage = e.toString().replaceAll('Exception: ', '');
//       _isLoading = false;
//       _isAuthenticated = false;
//       notifyListeners();
//       rethrow;
//     }
//   }
//
//   /// Logout
//   Future<void> logout() async {
//     _isAuthenticated = false;
//     _userId = null;
//     _userEmail = null;
//     _userPhone = null;
//     _errorMessage = null;
//     notifyListeners();
//   }
// }
// lib/presentation/providers/auth_provider.dart
import 'package:flutter/foundation.dart';

enum LoginMethod { sms, whatsapp, email, username }

class AuthProvider with ChangeNotifier {
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _errorMessage;
  String? _userId;
  String? _userEmail;
  String? _userPhone;

  // Mock users database
  final Map<String, String> _mockUsers = {
    'DevThanu': 'PriThi\$12',
    'admin': 'admin123',
  };

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;
  String? get userId => _userId;
  String? get userEmail => _userEmail;
  String? get userPhone => _userPhone;

  Future<void> sendVerificationCode(LoginMethod method, String recipient) async {
    _isLoading = true;
    notifyListeners();

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // Mock: always succeed
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loginWithSMS(String phoneNumber, String code) async {
    await _mockLogin(phoneNumber: phoneNumber);
  }

  Future<void> loginWithWhatsApp(String phoneNumber, String code) async {
    await _mockLogin(phoneNumber: phoneNumber);
  }

  Future<void> loginWithEmail(String email, String code) async {
    await _mockLogin(email: email);
  }

  Future<void> loginWithUsername(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    // Check credentials
    if (_mockUsers.containsKey(username) && _mockUsers[username] == password) {
      _isAuthenticated = true;
      _userId = username;
      _userEmail = '$username@chess.com';
      _isLoading = false;
      notifyListeners();
    } else {
      _errorMessage = 'Invalid username or password';
      _isLoading = false;
      _isAuthenticated = false;
      notifyListeners();
      throw Exception('Invalid username or password');
    }
  }

  Future<void> _mockLogin({String? email, String? phoneNumber}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    _isAuthenticated = true;
    _userId = 'mock_user_123';
    _userEmail = email ?? 'user@chess.com';
    _userPhone = phoneNumber;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    _userId = null;
    _userEmail = null;
    _userPhone = null;
    _errorMessage = null;
    notifyListeners();
  }
}