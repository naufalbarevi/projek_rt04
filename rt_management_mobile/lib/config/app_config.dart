/// Application configuration
/// 
/// This file contains all configuration constants for the RT Management Mobile App.
/// Update the API_BASE_URL to point to your backend server.
class AppConfig {
  // API Configuration
  static const String API_BASE_URL = 'http://10.0.2.2:3000';
  static const String API_VERSION = 'v1';
  static const String API_PREFIX = '/api/$API_VERSION';
  
  // Timeout Configuration
  static const Duration CONNECT_TIMEOUT = Duration(seconds: 30);
  static const Duration RECEIVE_TIMEOUT = Duration(seconds: 30);
  static const Duration SEND_TIMEOUT = Duration(seconds: 30);
  
  // Storage Keys
  static const String AUTH_TOKEN_KEY = 'auth_token';
  static const String USER_DATA_KEY = 'user_data';
  
  // Hive Box Names
  static const String CACHE_BOX = 'cache_box';
  static const String SYNC_QUEUE_BOX = 'sync_queue_box';
  
  // Pagination
  static const int DEFAULT_PAGE_SIZE = 20;
  
  // App Information
  static const String APP_NAME = 'RT Management';
  static const String APP_VERSION = '1.0.0';
  
  // Firebase Configuration
  // Note: Firebase configuration is handled by google-services.json
  // This is just for reference
  static const bool ENABLE_PUSH_NOTIFICATIONS = true;
  
  // Development Mode
  static const bool IS_DEBUG = true; // Set to false in production
  
  // Sync Configuration
  static const Duration SYNC_INTERVAL = Duration(minutes: 5);
  static const int MAX_RETRY_ATTEMPTS = 3;
  
  // Private constructor to prevent instantiation
  AppConfig._();
}
