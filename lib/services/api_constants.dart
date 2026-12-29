class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://emowell-backend.onrender.com';
  static const String home = '/';
  static const String chat = '/chat';

  static String chatHistory(String userId) => '/chat/$userId';
}
