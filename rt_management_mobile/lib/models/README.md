# Models Directory

This directory contains all data models used in the RT Management Mobile App.

## Structure

Data models represent the structure of data received from the API and stored locally.

## Example Models to Implement

- `user.dart` - User model (id, nama, noRumah, role, telepon)
- `jadwal_ronda.dart` - Patrol schedule model
- `konfirmasi_ronda.dart` - Patrol confirmation model
- `pengumuman.dart` - Announcement model
- `kas_jenis.dart` - Cash transaction type model
- `kas_transaksi.dart` - Cash transaction model
- `auth_result.dart` - Authentication result model
- `pending_operation.dart` - Offline sync queue model

## Model Template

```dart
import 'package:json_annotation/json_annotation.dart';

part 'model_name.g.dart';

@JsonSerializable()
class ModelName {
  final String id;
  final String name;
  final DateTime createdAt;

  ModelName({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  factory ModelName.fromJson(Map<String, dynamic> json) =>
      _$ModelNameFromJson(json);

  Map<String, dynamic> toJson() => _$ModelNameToJson(this);
}
```

## Code Generation

After creating models with `@JsonSerializable()`, run:

```bash
flutter pub run build_runner build
```

This will generate the `.g.dart` files with serialization code.
