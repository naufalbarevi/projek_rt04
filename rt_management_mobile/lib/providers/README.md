# Providers Directory

This directory contains Riverpod providers for state management.

## Structure

Providers manage application state and provide data to UI widgets.

## Provider Types

### 1. State Providers
Simple state that can be read and modified:
```dart
final counterProvider = StateProvider<int>((ref) => 0);
```

### 2. Future Providers
Asynchronous data fetching:
```dart
final userProvider = FutureProvider<User>((ref) async {
  final authRepo = ref.read(authRepositoryProvider);
  return await authRepo.getCurrentUser();
});
```

### 3. Stream Providers
Real-time data streams:
```dart
final connectivityProvider = StreamProvider<ConnectivityResult>((ref) {
  return Connectivity().onConnectivityChanged;
});
```

### 4. StateNotifier Providers
Complex state management:
```dart
final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider));
});
```

## Example Providers to Implement

- `auth_provider.dart` - Authentication state
- `jadwal_ronda_provider.dart` - Patrol schedule state
- `pengumuman_provider.dart` - Announcements state
- `kas_transaksi_provider.dart` - Cash transactions state
- `connectivity_provider.dart` - Network connectivity state
- `sync_provider.dart` - Offline sync state

## Usage in Widgets

```dart
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    
    return authState.when(
      data: (user) => Text('Hello ${user.nama}'),
      loading: () => CircularProgressIndicator(),
      error: (error, stack) => Text('Error: $error'),
    );
  }
}
```
