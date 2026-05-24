# Screens Directory

This directory contains all UI screens for the RT Management Mobile App.

## Structure

Organize screens by feature:

```
screens/
├── auth/
│   ├── login_screen.dart
│   └── splash_screen.dart
├── home/
│   └── home_screen.dart
├── jadwal_ronda/
│   ├── jadwal_ronda_list_screen.dart
│   └── jadwal_ronda_detail_screen.dart
├── pengumuman/
│   ├── pengumuman_list_screen.dart
│   ├── pengumuman_detail_screen.dart
│   └── create_pengumuman_screen.dart (admin only)
├── kas/
│   ├── kas_transaksi_list_screen.dart
│   └── kas_transaksi_detail_screen.dart
└── user/
    ├── user_list_screen.dart (admin only)
    ├── create_user_screen.dart (admin only)
    └── profile_screen.dart
```

## Screen Template

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExampleScreen extends ConsumerWidget {
  const ExampleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch providers for state
    final dataState = ref.watch(dataProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Example Screen'),
      ),
      body: dataState.when(
        data: (data) => _buildContent(context, data),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _buildError(context, error),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Data data) {
    return ListView(
      children: [
        // Your content here
      ],
    );
  }

  Widget _buildError(BuildContext context, Object error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          Text('Error: $error'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              // Retry logic
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
```

## Navigation

Use named routes or direct navigation:

```dart
// Direct navigation
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => DetailScreen(id: id)),
);

// Named routes (define in main.dart)
Navigator.pushNamed(context, '/detail', arguments: id);
```

## State Management in Screens

```dart
class ExampleScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<ExampleScreen> createState() => _ExampleScreenState();
}

class _ExampleScreenState extends ConsumerState<ExampleScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize data
    Future.microtask(() => ref.read(dataProvider.notifier).loadData());
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(dataProvider);
    // Build UI
  }
}
```

## Offline Indicator

Show offline status in AppBar:

```dart
AppBar(
  title: const Text('Screen Title'),
  actions: [
    Consumer(
      builder: (context, ref, child) {
        final isOnline = ref.watch(connectivityProvider);
        if (!isOnline) {
          return const Chip(
            label: Text('Offline'),
            backgroundColor: Colors.orange,
          );
        }
        return const SizedBox.shrink();
      },
    ),
  ],
)
```
