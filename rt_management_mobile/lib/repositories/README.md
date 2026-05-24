# Repositories Directory

This directory contains repository classes that handle data operations.

## Structure

Repositories abstract data sources (API + local cache) and provide a clean interface for data access.

## Repository Pattern

Repositories implement the offline-first pattern:
1. Check local cache first
2. Return cached data immediately
3. Fetch fresh data from API in background
4. Update cache with fresh data
5. If offline, queue write operations for later sync

## Example Repository Template

```dart
class ExampleRepository {
  final Dio _dio;
  final Box _cacheBox;
  final Box _syncQueue;

  ExampleRepository(this._dio, this._cacheBox, this._syncQueue);

  // Read operation (cache-first)
  Future<List<Item>> getItems() async {
    try {
      // 1. Return cached data immediately
      final cached = _cacheBox.get('items');
      if (cached != null) {
        // Return cached data
        final items = (cached as List).map((e) => Item.fromJson(e)).toList();
        
        // Fetch fresh data in background
        _fetchFreshItems();
        
        return items;
      }
      
      // 2. No cache, fetch from API
      return await _fetchFreshItems();
    } catch (e) {
      // If offline and no cache, throw error
      throw Exception('No data available offline');
    }
  }

  Future<List<Item>> _fetchFreshItems() async {
    final response = await _dio.get('/api/v1/items');
    final items = (response.data as List).map((e) => Item.fromJson(e)).toList();
    
    // Update cache
    await _cacheBox.put('items', items.map((e) => e.toJson()).toList());
    
    return items;
  }

  // Write operation (queue if offline)
  Future<Item> createItem(Item item) async {
    try {
      final response = await _dio.post('/api/v1/items', data: item.toJson());
      final created = Item.fromJson(response.data);
      
      // Update cache
      final cached = _cacheBox.get('items') as List? ?? [];
      cached.add(created.toJson());
      await _cacheBox.put('items', cached);
      
      return created;
    } catch (e) {
      // If offline, queue for sync
      await _syncQueue.add({
        'id': uuid.v4(),
        'type': 'create_item',
        'data': item.toJson(),
        'timestamp': DateTime.now().toIso8601String(),
      });
      
      throw Exception('Queued for sync when online');
    }
  }
}
```

## Repositories to Implement

- `auth_repository.dart` - Authentication operations
- `user_repository.dart` - User management
- `jadwal_ronda_repository.dart` - Patrol schedules
- `pengumuman_repository.dart` - Announcements
- `kas_repository.dart` - Cash transactions
- `notification_repository.dart` - Device token management

## Dependency Injection with Riverpod

```dart
final dioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(baseUrl: AppConfig.API_BASE_URL));
});

final cacheBoxProvider = Provider<Box>((ref) {
  return Hive.box(AppConfig.CACHE_BOX);
});

final exampleRepositoryProvider = Provider<ExampleRepository>((ref) {
  return ExampleRepository(
    ref.read(dioProvider),
    ref.read(cacheBoxProvider),
    ref.read(syncQueueProvider),
  );
});
```
