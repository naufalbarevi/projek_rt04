# Services Directory

This directory contains service classes for cross-cutting concerns.

## Structure

Services handle specific technical concerns:

```
services/
├── http/
│   ├── dio_client.dart
│   ├── auth_interceptor.dart
│   └── error_interceptor.dart
├── storage/
│   ├── secure_storage_service.dart
│   └── cache_service.dart
├── sync/
│   ├── sync_engine.dart
│   ├── sync_queue.dart
│   └── conflict_resolver.dart
├── notification/
│   ├── notification_service.dart
│   └── notification_router.dart
└── connectivity/
    └── connectivity_monitor.dart
```

## Service Examples

### 1. HTTP Client Service (Dio)

```dart
class DioClient {
  late final Dio dio;

  DioClient() {
    dio = Dio(BaseOptions(
      baseUrl: AppConfig.API_BASE_URL,
      connectTimeout: AppConfig.CONNECT_TIMEOUT,
      receiveTimeout: AppConfig.RECEIVE_TIMEOUT,
    ));

    // Add interceptors
    dio.interceptors.add(AuthInterceptor());
    dio.interceptors.add(ErrorInterceptor());
    
    if (AppConfig.IS_DEBUG) {
      dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
      ));
    }
  }
}
```

### 2. Auth Interceptor

```dart
class AuthInterceptor extends Interceptor {
  final SecureStorageService _storage;

  AuthInterceptor(this._storage);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Add JWT token to headers
    final token = await _storage.getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}
```

### 3. Error Interceptor

```dart
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // Token expired, redirect to login
      // Use navigation service or event bus
    }
    handler.next(err);
  }
}
```

### 4. Secure Storage Service

```dart
class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService(this._storage);

  Future<void> saveToken(String token) async {
    await _storage.write(key: AppConfig.AUTH_TOKEN_KEY, value: token);
  }

  Future<String?> getToken() async {
    return await _storage.read(key: AppConfig.AUTH_TOKEN_KEY);
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: AppConfig.AUTH_TOKEN_KEY);
  }
}
```

### 5. Sync Engine

```dart
class SyncEngine {
  final Dio _dio;
  final SyncQueue _queue;
  final ConnectivityMonitor _connectivity;

  SyncEngine(this._dio, this._queue, this._connectivity);

  Future<void> sync() async {
    if (!await _connectivity.isConnected()) {
      return;
    }

    final pending = await _queue.getPending();
    
    for (final operation in pending) {
      try {
        await _executeOperation(operation);
        await _queue.markComplete(operation.id);
      } catch (e) {
        await _queue.markFailed(operation.id, e.toString());
      }
    }
  }

  Future<void> _executeOperation(PendingOperation op) async {
    switch (op.type) {
      case 'create_konfirmasi':
        await _dio.post(op.endpoint, data: op.data);
        break;
      // Handle other operation types
    }
  }
}
```

### 6. Notification Service

```dart
class NotificationService {
  final FirebaseMessaging _fcm;

  NotificationService(this._fcm);

  Future<void> initialize() async {
    // Request permission
    await _fcm.requestPermission();

    // Get token
    final token = await _fcm.getToken();
    if (token != null) {
      await _registerToken(token);
    }

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForeground);

    // Handle background messages
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackground);
  }

  void _handleForeground(RemoteMessage message) {
    // Show in-app notification
  }

  void _handleBackground(RemoteMessage message) {
    // Navigate to relevant screen
  }

  Future<void> _registerToken(String token) async {
    // Send token to backend
  }
}
```

### 7. Connectivity Monitor

```dart
class ConnectivityMonitor {
  final Connectivity _connectivity;

  ConnectivityMonitor(this._connectivity);

  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map((result) {
      return result != ConnectivityResult.none;
    });
  }

  Future<bool> isConnected() async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }
}
```

## Service Providers

```dart
// HTTP Client
final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});

// Secure Storage
final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService(const FlutterSecureStorage());
});

// Sync Engine
final syncEngineProvider = Provider<SyncEngine>((ref) {
  return SyncEngine(
    ref.read(dioClientProvider).dio,
    ref.read(syncQueueProvider),
    ref.read(connectivityMonitorProvider),
  );
});

// Notification Service
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(FirebaseMessaging.instance);
});
```

## Usage in Repositories

```dart
class ExampleRepository {
  final Dio _dio;
  final CacheService _cache;

  ExampleRepository(this._dio, this._cache);

  Future<List<Item>> getItems() async {
    try {
      final response = await _dio.get('/api/v1/items');
      final items = (response.data as List)
          .map((e) => Item.fromJson(e))
          .toList();
      
      await _cache.set('items', items);
      return items;
    } catch (e) {
      // Return cached data if offline
      return await _cache.get('items') ?? [];
    }
  }
}
```
