# Design Document: RT Management Application

## Overview

The RT Management Application is a full-stack neighborhood association management system designed for Indonesian RT (Rukun Tetangga) communities. The system follows a three-tier architecture:

1. **Mobile Client**: Flutter-based mobile application for residents (warga) and administrators (pengurus)
2. **Backend API**: Next.js API routes providing RESTful endpoints with JWT authentication
3. **Database Layer**: PostgreSQL database with Prisma ORM for type-safe data access

### Key Design Principles

- **Offline-First**: Mobile app functions without connectivity, synchronizing when online
- **Security-First**: JWT authentication, role-based access control, input validation at all layers
- **Type Safety**: TypeScript on backend, Dart on mobile, Prisma for database schema
- **Atomic Transactions**: ACID guarantees for financial operations
- **Real-Time Communication**: Firebase Cloud Messaging for push notifications

### Technology Stack

**Mobile Application (Flutter)**
- Framework: Flutter 3.x
- State Management: Riverpod
- HTTP Client: dio with interceptors
- Local Storage: Hive or Drift
- Push Notifications: firebase_messaging

**Backend (Next.js)**
- Framework: Next.js 14+ with App Router
- Authentication: next-auth with JWT strategy
- Validation: zod schemas
- ORM: Prisma
- API Structure: RESTful under /api/v1/*

**Database**
- PostgreSQL 15+
- Connection Pooling: Prisma connection pool
- Migrations: Prisma Migrate

**Infrastructure**
- Deployment: Railway or Supabase
- Push Notifications: Firebase Cloud Messaging (free tier)
- File Storage: Local filesystem or cloud storage (future)

## Architecture

### System Architecture Diagram

```mermaid
graph TB
    subgraph "Mobile Clients"
        MA[Flutter Mobile App]
        LS[Local Storage<br/>Hive/Drift]
        MA --> LS
    end
    
    subgraph "Backend Services"
        API[Next.js API Server<br/>/api/v1/*]
        AUTH[JWT Authenticator]
        VAL[Zod Validators]
        API --> AUTH
        API --> VAL
    end
    
    subgraph "Data Layer"
        PRISMA[Prisma ORM]
        DB[(PostgreSQL<br/>Database)]
        PRISMA --> DB
    end
    
    subgraph "External Services"
        FCM[Firebase Cloud<br/>Messaging]
    end
    
    MA -->|HTTPS + JWT| API
    API --> PRISMA
    API --> FCM
    FCM -->|Push Notifications| MA
    
    WA[Web Admin<br/>Next.js] -->|HTTPS + JWT| API
```

### Component Architecture

#### Mobile Application Architecture

```mermaid
graph TB
    subgraph "Presentation Layer"
        UI[UI Widgets]
        SCREENS[Screens]
    end
    
    subgraph "State Management"
        PROVIDERS[Riverpod Providers]
        NOTIFIERS[State Notifiers]
    end
    
    subgraph "Business Logic"
        REPOS[Repositories]
        SERVICES[Services]
    end
    
    subgraph "Data Layer"
        HTTP[Dio HTTP Client]
        CACHE[Local Cache<br/>Hive/Drift]
        SYNC[Sync Engine]
    end
    
    UI --> PROVIDERS
    SCREENS --> PROVIDERS
    PROVIDERS --> NOTIFIERS
    NOTIFIERS --> REPOS
    REPOS --> SERVICES
    SERVICES --> HTTP
    SERVICES --> CACHE
    SYNC --> HTTP
    SYNC --> CACHE
```

#### Backend API Architecture

```mermaid
graph TB
    subgraph "API Routes"
        AUTH_ROUTE[/api/v1/auth/*]
        USER_ROUTE[/api/v1/users/*]
        RONDA_ROUTE[/api/v1/jadwal-ronda/*]
        PENGUMUMAN_ROUTE[/api/v1/pengumuman/*]
        KAS_ROUTE[/api/v1/kas/*]
    end
    
    subgraph "Middleware"
        JWT_MW[JWT Verification]
        RBAC_MW[Role-Based Access Control]
        VAL_MW[Zod Validation]
    end
    
    subgraph "Services"
        AUTH_SVC[Auth Service]
        USER_SVC[User Service]
        RONDA_SVC[Ronda Service]
        NOTIF_SVC[Notification Service]
        KAS_SVC[Kas Service]
    end
    
    subgraph "Data Access"
        PRISMA_CLIENT[Prisma Client]
    end
    
    AUTH_ROUTE --> JWT_MW
    USER_ROUTE --> JWT_MW
    RONDA_ROUTE --> JWT_MW
    PENGUMUMAN_ROUTE --> JWT_MW
    KAS_ROUTE --> JWT_MW
    
    JWT_MW --> RBAC_MW
    RBAC_MW --> VAL_MW
    
    VAL_MW --> AUTH_SVC
    VAL_MW --> USER_SVC
    VAL_MW --> RONDA_SVC
    VAL_MW --> NOTIF_SVC
    VAL_MW --> KAS_SVC
    
    AUTH_SVC --> PRISMA_CLIENT
    USER_SVC --> PRISMA_CLIENT
    RONDA_SVC --> PRISMA_CLIENT
    NOTIF_SVC --> PRISMA_CLIENT
    KAS_SVC --> PRISMA_CLIENT
```

### Data Flow Patterns

#### Authentication Flow

```mermaid
sequenceDiagram
    participant User
    participant MobileApp
    participant API
    participant JWT
    participant DB
    
    User->>MobileApp: Enter credentials
    MobileApp->>API: POST /api/v1/auth/login
    API->>DB: Query user by credentials
    DB-->>API: User record
    API->>JWT: Generate token
    JWT-->>API: JWT token
    API-->>MobileApp: {token, user}
    MobileApp->>MobileApp: Store token in secure storage
    MobileApp-->>User: Navigate to home
```

#### Offline-First Data Flow

```mermaid
sequenceDiagram
    participant User
    participant UI
    participant Provider
    participant Repo
    participant Cache
    participant API
    participant SyncEngine
    
    User->>UI: Request data
    UI->>Provider: Get data
    Provider->>Repo: Fetch data
    Repo->>Cache: Check local cache
    
    alt Data in cache
        Cache-->>Repo: Return cached data
        Repo-->>Provider: Data
        Provider-->>UI: Update UI
        Repo->>API: Fetch fresh data (background)
        API-->>Repo: Fresh data
        Repo->>Cache: Update cache
    else No cache
        Cache-->>Repo: Cache miss
        Repo->>API: Fetch from server
        
        alt Online
            API-->>Repo: Data
            Repo->>Cache: Store in cache
            Repo-->>Provider: Data
            Provider-->>UI: Update UI
        else Offline
            API-->>Repo: Network error
            Repo-->>Provider: Error state
            Provider-->>UI: Show offline message
        end
    end
    
    User->>UI: Perform write action
    UI->>Provider: Submit data
    Provider->>Repo: Save data
    
    alt Online
        Repo->>API: POST data
        API-->>Repo: Success
        Repo->>Cache: Update cache
        Repo-->>Provider: Success
    else Offline
        Repo->>Cache: Queue for sync
        Repo->>SyncEngine: Register pending operation
        Repo-->>Provider: Queued for sync
    end
    
    Note over SyncEngine: When connectivity restored
    SyncEngine->>Cache: Get pending operations
    Cache-->>SyncEngine: Pending ops
    SyncEngine->>API: Sync operations
    API-->>SyncEngine: Results
    SyncEngine->>Cache: Update cache
```

## Components and Interfaces

### Mobile Application Components

#### 1. Authentication Module

**Purpose**: Handle user login, token management, and session persistence

**Key Classes**:
- `AuthRepository`: Manages authentication state and API calls
- `AuthProvider`: Riverpod provider for authentication state
- `SecureStorageService`: Handles secure token storage

**Interfaces**:
```dart
abstract class AuthRepository {
  Future<AuthResult> login(String username, String password);
  Future<void> logout();
  Future<User?> getCurrentUser();
  Future<bool> isAuthenticated();
  Future<String?> getToken();
}

class AuthResult {
  final User? user;
  final String? token;
  final String? error;
}
```

#### 2. HTTP Client Module

**Purpose**: Centralized HTTP communication with automatic JWT injection

**Key Classes**:
- `DioClient`: Configured dio instance with interceptors
- `AuthInterceptor`: Adds JWT to requests
- `ErrorInterceptor`: Handles errors and token refresh

**Configuration**:
```dart
class DioClient {
  final Dio dio;
  
  DioClient(this.dio) {
    dio.options.baseUrl = Config.apiBaseUrl;
    dio.options.connectTimeout = Duration(seconds: 30);
    dio.options.receiveTimeout = Duration(seconds: 30);
    
    dio.interceptors.add(AuthInterceptor());
    dio.interceptors.add(ErrorInterceptor());
    dio.interceptors.add(LogInterceptor()); // Dev only
  }
}
```

#### 3. Local Storage Module

**Purpose**: Offline data persistence and caching

**Key Classes**:
- `CacheService`: Generic caching interface
- `HiveCache` or `DriftCache`: Implementation
- `SyncQueue`: Manages pending operations

**Interfaces**:
```dart
abstract class CacheService {
  Future<T?> get<T>(String key);
  Future<void> set<T>(String key, T value);
  Future<void> delete(String key);
  Future<List<T>> getList<T>(String key);
  Future<void> setList<T>(String key, List<T> values);
}

abstract class SyncQueue {
  Future<void> enqueue(PendingOperation operation);
  Future<List<PendingOperation>> getPending();
  Future<void> markComplete(String operationId);
  Future<void> markFailed(String operationId, String error);
}
```

#### 4. Sync Engine Module

**Purpose**: Synchronize offline operations with server

**Key Classes**:
- `SyncEngine`: Orchestrates synchronization
- `ConflictResolver`: Handles data conflicts
- `ConnectivityMonitor`: Monitors network status

**Sync Strategy**:
```dart
class SyncEngine {
  Future<SyncResult> sync() async {
    if (!await _connectivityMonitor.isConnected()) {
      return SyncResult.offline();
    }
    
    final pending = await _syncQueue.getPending();
    final results = <OperationResult>[];
    
    for (final operation in pending) {
      try {
        final result = await _executeOperation(operation);
        await _syncQueue.markComplete(operation.id);
        results.add(result);
      } catch (e) {
        if (e is ConflictError) {
          final resolved = await _conflictResolver.resolve(operation, e);
          results.add(resolved);
        } else {
          await _syncQueue.markFailed(operation.id, e.toString());
          results.add(OperationResult.failed(operation, e));
        }
      }
    }
    
    return SyncResult(results);
  }
}
```

#### 5. Notification Module

**Purpose**: Handle push notifications via Firebase Cloud Messaging

**Key Classes**:
- `NotificationService`: FCM integration
- `NotificationHandler`: Process incoming notifications
- `NotificationRouter`: Navigate to relevant screens

**Implementation**:
```dart
class NotificationService {
  final FirebaseMessaging _fcm;
  
  Future<void> initialize() async {
    await _requestPermission();
    final token = await _fcm.getToken();
    await _registerToken(token);
    
    FirebaseMessaging.onMessage.listen(_handleForeground);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackground);
  }
  
  Future<void> _handleForeground(RemoteMessage message) async {
    // Show in-app notification
  }
  
  Future<void> _handleBackground(RemoteMessage message) async {
    // Navigate to relevant screen
  }
}
```

### Backend API Components

#### 1. Authentication Service

**Purpose**: JWT generation, validation, and user authentication

**Key Functions**:
```typescript
interface AuthService {
  login(username: string, password: string): Promise<AuthResponse>;
  verifyToken(token: string): Promise<TokenPayload>;
  generateToken(user: User): string;
  hashPassword(password: string): Promise<string>;
  comparePassword(password: string, hash: string): Promise<boolean>;
}

interface TokenPayload {
  userId: string;
  role: 'warga' | 'pengurus';
  exp: number;
}
```

#### 2. Middleware Stack

**Purpose**: Request processing pipeline

**Middleware Chain**:
```typescript
// JWT Verification Middleware
async function verifyJWT(req: NextRequest) {
  const token = req.headers.get('authorization')?.replace('Bearer ', '');
  if (!token) throw new UnauthorizedError();
  
  const payload = await authService.verifyToken(token);
  req.user = payload;
}

// Role-Based Access Control Middleware
function requireRole(role: 'warga' | 'pengurus') {
  return async function(req: NextRequest) {
    if (req.user.role !== role && role === 'pengurus') {
      throw new ForbiddenError();
    }
  };
}

// Validation Middleware
function validate(schema: z.ZodSchema) {
  return async function(req: NextRequest) {
    const body = await req.json();
    const result = schema.safeParse(body);
    if (!result.success) {
      throw new ValidationError(result.error);
    }
    req.validatedData = result.data;
  };
}
```

#### 3. Notification Service

**Purpose**: Send push notifications via Firebase Admin SDK

**Key Functions**:
```typescript
interface NotificationService {
  sendToUser(userId: string, notification: Notification): Promise<void>;
  sendToAll(notification: Notification): Promise<void>;
  sendToRole(role: string, notification: Notification): Promise<void>;
  registerDeviceToken(userId: string, token: string): Promise<void>;
}

interface Notification {
  title: string;
  body: string;
  data?: Record<string, string>;
  priority?: 'normal' | 'high';
}
```

#### 4. Repository Pattern

**Purpose**: Abstract database operations

**Example Repository**:
```typescript
class JadwalRondaRepository {
  constructor(private prisma: PrismaClient) {}
  
  async create(data: CreateJadwalRondaDto): Promise<JadwalRonda> {
    return this.prisma.jadwalRonda.create({
      data: {
        id: randomUUID(),
        tanggal: data.tanggal,
        petugasId: data.petugasId,
        status: 'dijadwalkan',
        createdAt: new Date(),
      },
    });
  }
  
  async findByPetugas(petugasId: string): Promise<JadwalRonda[]> {
    return this.prisma.jadwalRonda.findMany({
      where: { petugasId },
      orderBy: { tanggal: 'desc' },
    });
  }
  
  async updateStatus(id: string, status: RondaStatus): Promise<JadwalRonda> {
    return this.prisma.jadwalRonda.update({
      where: { id },
      data: { status },
    });
  }
}
```

### API Endpoints

#### Authentication Endpoints

```
POST /api/v1/auth/login
  Request: { username: string, password: string }
  Response: { token: string, user: User }
  
POST /api/v1/auth/refresh
  Request: { refreshToken: string }
  Response: { token: string }
```

#### User Management Endpoints

```
GET /api/v1/users
  Auth: pengurus
  Response: { users: User[] }
  
POST /api/v1/users
  Auth: pengurus
  Request: { nama: string, noRumah: string, role: string, telepon: string }
  Response: { user: User }
  
PUT /api/v1/users/:id
  Auth: pengurus
  Request: { nama?: string, noRumah?: string, telepon?: string }
  Response: { user: User }
  
DELETE /api/v1/users/:id
  Auth: pengurus
  Response: { success: boolean }
```

#### Patrol Schedule Endpoints

```
GET /api/v1/jadwal-ronda
  Auth: warga, pengurus
  Query: ?petugasId=<id>&startDate=<date>&endDate=<date>
  Response: { jadwal: JadwalRonda[] }
  
POST /api/v1/jadwal-ronda
  Auth: pengurus
  Request: { tanggal: string, petugasId: string }
  Response: { jadwal: JadwalRonda }
  
PUT /api/v1/jadwal-ronda/:id
  Auth: pengurus
  Request: { status: RondaStatus }
  Response: { jadwal: JadwalRonda }
  
POST /api/v1/jadwal-ronda/:id/konfirmasi
  Auth: warga
  Request: { hadir: boolean }
  Response: { konfirmasi: KonfirmasiRonda }
```

#### Announcement Endpoints

```
GET /api/v1/pengumuman
  Auth: warga, pengurus
  Query: ?kategori=<kategori>&page=<n>&limit=<n>
  Response: { pengumuman: Pengumuman[], total: number }
  
POST /api/v1/pengumuman
  Auth: pengurus
  Request: { judul: string, isi: string, kategori: string, tanggalAcara?: string }
  Response: { pengumuman: Pengumuman }
```

#### Cash Transaction Endpoints

```
GET /api/v1/kas/jenis
  Auth: warga, pengurus
  Response: { jenis: KasJenis[] }
  
POST /api/v1/kas/jenis
  Auth: pengurus
  Request: { nama: string, nominalDefault: number }
  Response: { jenis: KasJenis }
  
GET /api/v1/kas/transaksi
  Auth: warga (own only), pengurus (all)
  Query: ?wargaId=<id>&status=<status>&page=<n>&limit=<n>
  Response: { transaksi: KasTransaksi[], total: number }
  
POST /api/v1/kas/transaksi
  Auth: pengurus
  Request: { wargaId: string, jenisId: string, jumlah: number }
  Response: { transaksi: KasTransaksi }
  
PUT /api/v1/kas/transaksi/:id
  Auth: pengurus
  Request: { status: TransaksiStatus }
  Response: { transaksi: KasTransaksi }
```

## Data Models

### Database Schema (Prisma)

```prisma
// schema.prisma

generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

enum Role {
  warga
  pengurus
}

enum RondaStatus {
  dijadwalkan
  selesai
  dibatalkan
}

enum PengumumanKategori {
  umum
  acara
  darurat
  pengingat
}

enum TransaksiStatus {
  tertunda
  lunas
  dibatalkan
}

model User {
  id        String   @id @default(uuid())
  nama      String
  noRumah   String   @unique
  role      Role
  telepon   String
  password  String
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt
  
  // Relations
  jadwalRonda       JadwalRonda[]
  konfirmasiRonda   KonfirmasiRonda[]
  pengumuman        Pengumuman[]
  kasTransaksi      KasTransaksi[]
  deviceTokens      DeviceToken[]
  
  @@index([noRumah])
  @@index([role])
}

model JadwalRonda {
  id         String       @id @default(uuid())
  tanggal    DateTime
  petugasId  String
  status     RondaStatus  @default(dijadwalkan)
  createdAt  DateTime     @default(now())
  updatedAt  DateTime     @updatedAt
  
  // Relations
  petugas    User                @relation(fields: [petugasId], references: [id])
  konfirmasi KonfirmasiRonda[]
  
  @@index([petugasId])
  @@index([tanggal])
  @@index([status])
}

model KonfirmasiRonda {
  id            String   @id @default(uuid())
  rondaId       String
  wargaId       String
  hadir         Boolean
  waktuKonfirmasi DateTime @default(now())
  createdAt     DateTime @default(now())
  
  // Relations
  jadwalRonda   JadwalRonda @relation(fields: [rondaId], references: [id])
  warga         User        @relation(fields: [wargaId], references: [id])
  
  @@unique([rondaId, wargaId])
  @@index([rondaId])
  @@index([wargaId])
}

model Pengumuman {
  id           String              @id @default(uuid())
  judul        String
  isi          String              @db.Text
  kategori     PengumumanKategori
  tanggalAcara DateTime?
  dibuatOleh   String
  createdAt    DateTime            @default(now())
  updatedAt    DateTime            @updatedAt
  
  // Relations
  pembuat      User                @relation(fields: [dibuatOleh], references: [id])
  
  @@index([kategori])
  @@index([createdAt])
}

model KasJenis {
  id             String   @id @default(uuid())
  nama           String
  nominalDefault Decimal  @db.Decimal(10, 2)
  createdAt      DateTime @default(now())
  updatedAt      DateTime @updatedAt
  
  // Relations
  transaksi      KasTransaksi[]
}

model KasTransaksi {
  id        String           @id @default(uuid())
  wargaId   String
  jenisId   String
  jumlah    Decimal          @db.Decimal(10, 2)
  status    TransaksiStatus  @default(tertunda)
  createdAt DateTime         @default(now())
  updatedAt DateTime         @updatedAt
  
  // Relations
  warga     User             @relation(fields: [wargaId], references: [id])
  jenis     KasJenis         @relation(fields: [jenisId], references: [id])
  
  @@index([wargaId])
  @@index([jenisId])
  @@index([status])
  @@index([createdAt])
}

model DeviceToken {
  id        String   @id @default(uuid())
  userId    String
  token     String   @unique
  platform  String
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt
  
  // Relations
  user      User     @relation(fields: [userId], references: [id])
  
  @@index([userId])
}
```

### Data Transfer Objects (DTOs)

#### Zod Validation Schemas

```typescript
import { z } from 'zod';

// Auth DTOs
export const LoginSchema = z.object({
  username: z.string().min(1),
  password: z.string().min(6),
});

// User DTOs
export const CreateUserSchema = z.object({
  nama: z.string().min(1),
  noRumah: z.string().min(1),
  role: z.enum(['warga', 'pengurus']),
  telepon: z.string().min(10),
  password: z.string().min(6),
});

export const UpdateUserSchema = z.object({
  nama: z.string().min(1).optional(),
  noRumah: z.string().min(1).optional(),
  telepon: z.string().min(10).optional(),
});

// Jadwal Ronda DTOs
export const CreateJadwalRondaSchema = z.object({
  tanggal: z.string().datetime(),
  petugasId: z.string().uuid(),
});

export const UpdateJadwalRondaSchema = z.object({
  status: z.enum(['dijadwalkan', 'selesai', 'dibatalkan']),
});

export const CreateKonfirmasiSchema = z.object({
  hadir: z.boolean(),
});

// Pengumuman DTOs
export const CreatePengumumanSchema = z.object({
  judul: z.string().min(1),
  isi: z.string().min(1),
  kategori: z.enum(['umum', 'acara', 'darurat', 'pengingat']),
  tanggalAcara: z.string().datetime().optional(),
});

// Kas DTOs
export const CreateKasJenisSchema = z.object({
  nama: z.string().min(1),
  nominalDefault: z.number().positive(),
});

export const CreateKasTransaksiSchema = z.object({
  wargaId: z.string().uuid(),
  jenisId: z.string().uuid(),
  jumlah: z.number().positive(),
});

export const UpdateKasTransaksiSchema = z.object({
  status: z.enum(['tertunda', 'lunas', 'dibatalkan']),
});
```

### Mobile Data Models

```dart
// User Model
class User {
  final String id;
  final String nama;
  final String noRumah;
  final String role;
  final String telepon;
  
  User({
    required this.id,
    required this.nama,
    required this.noRumah,
    required this.role,
    required this.telepon,
  });
  
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      nama: json['nama'],
      noRumah: json['noRumah'],
      role: json['role'],
      telepon: json['telepon'],
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'noRumah': noRumah,
      'role': role,
      'telepon': telepon,
    };
  }
}

// JadwalRonda Model
class JadwalRonda {
  final String id;
  final DateTime tanggal;
  final String petugasId;
  final String status;
  final User? petugas;
  
  JadwalRonda({
    required this.id,
    required this.tanggal,
    required this.petugasId,
    required this.status,
    this.petugas,
  });
  
  factory JadwalRonda.fromJson(Map<String, dynamic> json) {
    return JadwalRonda(
      id: json['id'],
      tanggal: DateTime.parse(json['tanggal']),
      petugasId: json['petugasId'],
      status: json['status'],
      petugas: json['petugas'] != null ? User.fromJson(json['petugas']) : null,
    );
  }
}

// Pengumuman Model
class Pengumuman {
  final String id;
  final String judul;
  final String isi;
  final String kategori;
  final DateTime? tanggalAcara;
  final DateTime createdAt;
  
  Pengumuman({
    required this.id,
    required this.judul,
    required this.isi,
    required this.kategori,
    this.tanggalAcara,
    required this.createdAt,
  });
  
  factory Pengumuman.fromJson(Map<String, dynamic> json) {
    return Pengumuman(
      id: json['id'],
      judul: json['judul'],
      isi: json['isi'],
      kategori: json['kategori'],
      tanggalAcara: json['tanggalAcara'] != null 
          ? DateTime.parse(json['tanggalAcara']) 
          : null,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

// KasTransaksi Model
class KasTransaksi {
  final String id;
  final String wargaId;
  final String jenisId;
  final double jumlah;
  final String status;
  final DateTime createdAt;
  final KasJenis? jenis;
  
  KasTransaksi({
    required this.id,
    required this.wargaId,
    required this.jenisId,
    required this.jumlah,
    required this.status,
    required this.createdAt,
    this.jenis,
  });
  
  factory KasTransaksi.fromJson(Map<String, dynamic> json) {
    return KasTransaksi(
      id: json['id'],
      wargaId: json['wargaId'],
      jenisId: json['jenisId'],
      jumlah: double.parse(json['jumlah'].toString()),
      status: json['status'],
      createdAt: DateTime.parse(json['createdAt']),
      jenis: json['jenis'] != null ? KasJenis.fromJson(json['jenis']) : null,
    );
  }
}
```



## Error Handling

### Error Handling Strategy

The RT Management Application implements comprehensive error handling across all layers to ensure system reliability and provide clear feedback to users.

#### Mobile Application Error Handling

**Network Errors**
- **Connection Timeout**: Display user-friendly message "Koneksi terputus. Silakan coba lagi."
- **No Internet**: Automatically switch to offline mode with visual indicator
- **Server Unreachable**: Queue operations for later sync and notify user
- **Retry Strategy**: Exponential backoff for transient failures (3 retries with 1s, 2s, 4s delays)

**Authentication Errors**
- **401 Unauthorized**: Clear stored token and redirect to login screen
- **403 Forbidden**: Display "Anda tidak memiliki akses untuk fitur ini"
- **Token Expired**: Attempt automatic refresh, fallback to login if refresh fails

**Validation Errors**
- **400 Bad Request**: Parse error messages from API and display field-specific errors
- **Duplicate Entry**: Display "Data sudah ada. Silakan gunakan nilai lain."
- **Invalid Format**: Highlight invalid fields with inline error messages

**Sync Errors**
- **Conflict Detection**: Present conflict resolution UI showing local vs server data
- **Partial Sync Failure**: Mark failed operations for manual review, continue with successful ones
- **Data Integrity**: Validate data before sync, reject invalid queued operations

**Error Logging**
- Development: Log all errors to console with stack traces
- Production: Send critical errors to crash reporting service (e.g., Sentry, Firebase Crashlytics)
- User Privacy: Sanitize logs to remove sensitive data (passwords, tokens)

#### Backend API Error Handling

**Request Validation Errors**
```typescript
class ValidationError extends Error {
  constructor(public errors: z.ZodError) {
    super('Validation failed');
  }
  
  toResponse() {
    return {
      status: 400,
      body: {
        error: 'Validation failed',
        details: this.errors.format(),
      },
    };
  }
}
```

**Authentication Errors**
```typescript
class UnauthorizedError extends Error {
  toResponse() {
    return {
      status: 401,
      body: { error: 'Authentication required' },
    };
  }
}

class ForbiddenError extends Error {
  toResponse() {
    return {
      status: 403,
      body: { error: 'Insufficient permissions' },
    };
  }
}
```

**Database Errors**
```typescript
class DatabaseError extends Error {
  constructor(public originalError: Error) {
    super('Database operation failed');
  }
  
  toResponse() {
    // Log full error for debugging
    logger.error('Database error:', this.originalError);
    
    // Return sanitized error to client
    return {
      status: 500,
      body: { error: 'Internal server error' },
    };
  }
}
```

**Transaction Rollback**
```typescript
async function createKasTransaksi(data: CreateKasTransaksiDto) {
  try {
    return await prisma.$transaction(async (tx) => {
      // Validate foreign keys exist
      const warga = await tx.user.findUnique({ where: { id: data.wargaId } });
      if (!warga) throw new NotFoundError('Warga not found');
      
      const jenis = await tx.kasJenis.findUnique({ where: { id: data.jenisId } });
      if (!jenis) throw new NotFoundError('Jenis kas not found');
      
      // Create transaction
      const transaksi = await tx.kasTransaksi.create({
        data: {
          id: randomUUID(),
          wargaId: data.wargaId,
          jenisId: data.jenisId,
          jumlah: data.jumlah,
          status: 'tertunda',
        },
      });
      
      return transaksi;
    });
  } catch (error) {
    if (error instanceof NotFoundError) {
      throw error;
    }
    throw new DatabaseError(error);
  }
}
```

**Rate Limiting Errors**
```typescript
class RateLimitError extends Error {
  toResponse() {
    return {
      status: 429,
      body: { error: 'Too many requests. Please try again later.' },
      headers: { 'Retry-After': '60' },
    };
  }
}
```

**Global Error Handler**
```typescript
export function errorHandler(error: Error): Response {
  if (error instanceof ValidationError) {
    return error.toResponse();
  }
  
  if (error instanceof UnauthorizedError || error instanceof ForbiddenError) {
    return error.toResponse();
  }
  
  if (error instanceof NotFoundError) {
    return {
      status: 404,
      body: { error: error.message },
    };
  }
  
  if (error instanceof RateLimitError) {
    return error.toResponse();
  }
  
  // Log unexpected errors
  logger.error('Unexpected error:', error);
  
  // Return generic error to client
  return {
    status: 500,
    body: { error: 'Internal server error' },
  };
}
```

#### Database Error Handling

**Connection Pooling**
- Configure Prisma connection pool: `connection_limit=10, pool_timeout=20s`
- Handle pool exhaustion: Queue requests or return 503 Service Unavailable
- Monitor connection health with periodic health checks

**Transaction Failures**
- Automatic rollback on any error within transaction block
- Retry transient failures (connection drops, deadlocks) up to 3 times
- Log transaction failures with operation context for debugging

**Constraint Violations**
- Unique constraint: Return 409 Conflict with descriptive message
- Foreign key constraint: Return 400 Bad Request indicating invalid reference
- Check constraint: Return 400 Bad Request with constraint details

**Data Integrity**
- Use database-level constraints as last line of defense
- Validate data at application level before database operations
- Implement idempotency using client-generated UUIDs to prevent duplicates

#### Push Notification Error Handling

**FCM Errors**
- **Invalid Token**: Remove token from database and log for investigation
- **Token Expired**: Remove token and wait for device to re-register
- **Message Too Large**: Truncate notification body and retry
- **Rate Limit**: Implement exponential backoff and batch notifications
- **Service Unavailable**: Queue notifications for retry after delay

**Notification Delivery**
```typescript
async function sendNotification(userId: string, notification: Notification) {
  const tokens = await getDeviceTokens(userId);
  
  const results = await Promise.allSettled(
    tokens.map(token => fcm.send({ token, ...notification }))
  );
  
  // Handle failures
  results.forEach((result, index) => {
    if (result.status === 'rejected') {
      const error = result.reason;
      
      if (error.code === 'messaging/invalid-registration-token') {
        // Remove invalid token
        removeDeviceToken(tokens[index]);
      } else if (error.code === 'messaging/message-rate-exceeded') {
        // Queue for retry
        queueNotification(userId, notification);
      } else {
        // Log unexpected error
        logger.error('FCM error:', error);
      }
    }
  });
}
```

### Error Response Format

All API errors follow a consistent JSON format:

```typescript
interface ErrorResponse {
  error: string;              // Human-readable error message
  code?: string;              // Machine-readable error code
  details?: Record<string, any>; // Additional error context
  timestamp: string;          // ISO 8601 timestamp
  path: string;               // Request path that caused error
}
```

Example error responses:

```json
// Validation Error
{
  "error": "Validation failed",
  "code": "VALIDATION_ERROR",
  "details": {
    "nama": "Required field",
    "telepon": "Must be at least 10 characters"
  },
  "timestamp": "2024-01-15T10:30:00Z",
  "path": "/api/v1/users"
}

// Authentication Error
{
  "error": "Authentication required",
  "code": "UNAUTHORIZED",
  "timestamp": "2024-01-15T10:30:00Z",
  "path": "/api/v1/jadwal-ronda"
}

// Not Found Error
{
  "error": "User not found",
  "code": "NOT_FOUND",
  "timestamp": "2024-01-15T10:30:00Z",
  "path": "/api/v1/users/123"
}
```

## Testing Strategy

### Overview

The RT Management Application uses a multi-layered testing approach appropriate for a full-stack CRUD application with offline capabilities. **Property-based testing is not applicable** for this feature because it primarily involves database operations, UI rendering, side effects (push notifications), and infrastructure concerns rather than pure functional transformations.

### Testing Approach by Layer

#### 1. Backend API Testing

**Unit Tests**
- **Validation Logic**: Test zod schemas with valid and invalid inputs
- **Business Rules**: Test service layer logic (e.g., duplicate prevention, status transitions)
- **Utility Functions**: Test helper functions (password hashing, token generation)
- **Error Handling**: Test error classes and error response formatting

**Integration Tests**
- **API Endpoints**: Test complete request/response cycle for each endpoint
- **Database Operations**: Test CRUD operations with real database (test container)
- **Authentication Flow**: Test login, token generation, token verification
- **Authorization**: Test role-based access control for each endpoint
- **Transaction Handling**: Test ACID properties for financial operations

**Test Framework**: Jest or Vitest
**Database**: PostgreSQL test container (Testcontainers)
**Coverage Target**: 80% code coverage for business logic

Example Integration Test:
```typescript
describe('POST /api/v1/kas/transaksi', () => {
  it('should create kas transaksi with valid data', async () => {
    const response = await request(app)
      .post('/api/v1/kas/transaksi')
      .set('Authorization', `Bearer ${pengurusToken}`)
      .send({
        wargaId: testWargaId,
        jenisId: testJenisId,
        jumlah: 50000,
      });
    
    expect(response.status).toBe(201);
    expect(response.body.transaksi).toMatchObject({
      wargaId: testWargaId,
      jenisId: testJenisId,
      jumlah: '50000.00',
      status: 'tertunda',
    });
  });
  
  it('should reject request from warga role', async () => {
    const response = await request(app)
      .post('/api/v1/kas/transaksi')
      .set('Authorization', `Bearer ${wargaToken}`)
      .send({
        wargaId: testWargaId,
        jenisId: testJenisId,
        jumlah: 50000,
      });
    
    expect(response.status).toBe(403);
  });
  
  it('should rollback on database error', async () => {
    // Simulate database failure
    jest.spyOn(prisma.kasTransaksi, 'create').mockRejectedValue(new Error('DB error'));
    
    const response = await request(app)
      .post('/api/v1/kas/transaksi')
      .set('Authorization', `Bearer ${pengurusToken}`)
      .send({
        wargaId: testWargaId,
        jenisId: testJenisId,
        jumlah: 50000,
      });
    
    expect(response.status).toBe(500);
    
    // Verify no data was created
    const count = await prisma.kasTransaksi.count();
    expect(count).toBe(0);
  });
});
```

#### 2. Mobile Application Testing

**Unit Tests**
- **Data Models**: Test JSON serialization/deserialization
- **Validation Logic**: Test input validation functions
- **Business Logic**: Test repository and service methods with mocked dependencies
- **State Management**: Test Riverpod providers and notifiers

**Widget Tests**
- **UI Components**: Test individual widgets with mock data
- **User Interactions**: Test button clicks, form submissions, navigation
- **State Updates**: Test UI updates when provider state changes
- **Error States**: Test error message display and retry actions

**Integration Tests**
- **API Integration**: Test HTTP client with mock server (mockito, http_mock_adapter)
- **Local Storage**: Test cache operations with in-memory storage
- **Sync Engine**: Test offline queue and synchronization logic
- **Authentication Flow**: Test login, token storage, auto-logout

**Test Framework**: Flutter test framework
**Mocking**: mockito, mocktail
**Coverage Target**: 70% code coverage

Example Widget Test:
```dart
testWidgets('Login screen shows error on invalid credentials', (tester) async {
  final mockAuthRepo = MockAuthRepository();
  
  when(mockAuthRepo.login(any, any))
      .thenAnswer((_) async => AuthResult(error: 'Invalid credentials'));
  
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(mockAuthRepo),
      ],
      child: MaterialApp(home: LoginScreen()),
    ),
  );
  
  await tester.enterText(find.byKey(Key('username')), 'testuser');
  await tester.enterText(find.byKey(Key('password')), 'wrongpass');
  await tester.tap(find.byKey(Key('loginButton')));
  await tester.pumpAndSettle();
  
  expect(find.text('Invalid credentials'), findsOneWidget);
});
```

Example Sync Engine Test:
```dart
test('Sync engine processes queued operations when online', () async {
  final mockApi = MockApiClient();
  final mockCache = MockCacheService();
  final syncEngine = SyncEngine(mockApi, mockCache);
  
  final pendingOps = [
    PendingOperation(
      id: '1',
      type: 'CREATE_KONFIRMASI',
      data: {'rondaId': 'r1', 'hadir': true},
    ),
  ];
  
  when(mockCache.getPendingOperations())
      .thenAnswer((_) async => pendingOps);
  
  when(mockApi.post('/api/v1/jadwal-ronda/r1/konfirmasi', any))
      .thenAnswer((_) async => Response(statusCode: 201, data: {}));
  
  final result = await syncEngine.sync();
  
  expect(result.successCount, 1);
  expect(result.failureCount, 0);
  verify(mockCache.removePendingOperation('1')).called(1);
});
```

#### 3. End-to-End Testing

**Critical User Flows**
- **Resident Login → View Patrol Schedule → Confirm Attendance**
- **Admin Login → Create Announcement → Verify Push Notification**
- **Admin Login → Create Kas Transaction → Verify in Resident App**
- **Offline Mode → Create Konfirmasi → Go Online → Verify Sync**

**Test Framework**: Appium or Flutter integration tests for mobile, Playwright for web admin
**Test Environment**: Staging environment with test database
**Frequency**: Run on every release candidate

Example E2E Test:
```dart
testWidgets('Complete patrol confirmation flow', (tester) async {
  // Login as warga
  await tester.pumpWidget(MyApp());
  await tester.enterText(find.byKey(Key('username')), 'warga1');
  await tester.enterText(find.byKey(Key('password')), 'password');
  await tester.tap(find.byKey(Key('loginButton')));
  await tester.pumpAndSettle();
  
  // Navigate to patrol schedule
  await tester.tap(find.text('Jadwal Ronda'));
  await tester.pumpAndSettle();
  
  // Confirm attendance
  await tester.tap(find.byKey(Key('confirmButton')));
  await tester.pumpAndSettle();
  
  // Verify success message
  expect(find.text('Konfirmasi berhasil'), findsOneWidget);
  
  // Verify API was called
  // (requires mock server or test API)
});
```

#### 4. Database Testing

**Schema Validation**
- Test Prisma migrations apply successfully
- Test all foreign key constraints are enforced
- Test unique constraints prevent duplicates
- Test NOT NULL constraints are enforced

**Data Integrity**
- Test ACID properties for transactions
- Test rollback on constraint violations
- Test cascade deletes work correctly
- Test indexes improve query performance

**Test Approach**: Integration tests with PostgreSQL test container

Example Database Test:
```typescript
describe('KasTransaksi ACID properties', () => {
  it('should rollback transaction on error', async () => {
    const initialCount = await prisma.kasTransaksi.count();
    
    await expect(
      prisma.$transaction(async (tx) => {
        await tx.kasTransaksi.create({
          data: {
            id: randomUUID(),
            wargaId: testWargaId,
            jenisId: testJenisId,
            jumlah: 50000,
            status: 'tertunda',
          },
        });
        
        // Force error
        throw new Error('Simulated error');
      })
    ).rejects.toThrow();
    
    const finalCount = await prisma.kasTransaksi.count();
    expect(finalCount).toBe(initialCount);
  });
  
  it('should prevent duplicate konfirmasi', async () => {
    await prisma.konfirmasiRonda.create({
      data: {
        id: randomUUID(),
        rondaId: testRondaId,
        wargaId: testWargaId,
        hadir: true,
      },
    });
    
    await expect(
      prisma.konfirmasiRonda.create({
        data: {
          id: randomUUID(),
          rondaId: testRondaId,
          wargaId: testWargaId,
          hadir: false,
        },
      })
    ).rejects.toThrow(/unique constraint/i);
  });
});
```

#### 5. Security Testing

**Authentication Tests**
- Test JWT token generation and validation
- Test token expiration handling
- Test password hashing with bcrypt
- Test secure token storage in mobile app

**Authorization Tests**
- Test role-based access control for each endpoint
- Test warga cannot access pengurus-only endpoints
- Test warga can only view their own data
- Test access control violations are logged

**Input Validation Tests**
- Test SQL injection prevention (parameterized queries)
- Test XSS prevention (input sanitization)
- Test CSRF protection (if applicable)
- Test request size limits

**Test Approach**: Security-focused integration tests and manual penetration testing

Example Security Test:
```typescript
describe('Authorization', () => {
  it('should prevent warga from creating users', async () => {
    const response = await request(app)
      .post('/api/v1/users')
      .set('Authorization', `Bearer ${wargaToken}`)
      .send({
        nama: 'New User',
        noRumah: '10',
        role: 'warga',
        telepon: '08123456789',
        password: 'password',
      });
    
    expect(response.status).toBe(403);
    expect(response.body.error).toContain('Insufficient permissions');
  });
  
  it('should prevent SQL injection', async () => {
    const response = await request(app)
      .get('/api/v1/users')
      .set('Authorization', `Bearer ${pengurusToken}`)
      .query({ noRumah: "1' OR '1'='1" });
    
    // Should return empty or specific user, not all users
    expect(response.status).toBe(200);
    expect(response.body.users.length).toBeLessThanOrEqual(1);
  });
});
```

#### 6. Performance Testing

**Load Testing**
- Test API can handle 100 concurrent requests
- Test database connection pool handles load
- Test push notification batching for large user base
- Test mobile app performance with large datasets

**Test Tools**: k6, Artillery, or JMeter
**Metrics**: Response time, throughput, error rate
**Targets**: 
  - API response time < 200ms for 95th percentile
  - Database queries < 100ms
  - Mobile app UI remains responsive with 1000+ cached items

### Test Data Management

**Test Fixtures**
- Create seed data for common test scenarios
- Use factories for generating test objects
- Clean up test data after each test suite

**Test Database**
- Use PostgreSQL test container for isolation
- Reset database state between test suites
- Use transactions for test isolation where possible

### Continuous Integration

**CI Pipeline**
- Run unit tests on every commit
- Run integration tests on every pull request
- Run E2E tests on release candidates
- Generate code coverage reports
- Fail build if coverage drops below threshold

**Test Execution Order**
1. Linting and type checking
2. Unit tests (fast feedback)
3. Integration tests
4. E2E tests (slowest, run last)

### Manual Testing Checklist

**Pre-Release Testing**
- [ ] Test on multiple Android devices (different screen sizes, OS versions)
- [ ] Test offline mode in various scenarios
- [ ] Test push notifications on real devices
- [ ] Test with slow/unstable network connection
- [ ] Verify all error messages are user-friendly and in Indonesian
- [ ] Test accessibility features (screen readers, font scaling)
- [ ] Verify data persistence across app restarts
- [ ] Test concurrent access scenarios (multiple admins)

### Why Property-Based Testing Is Not Applicable

Property-based testing (PBT) is not appropriate for this application because:

1. **CRUD Operations**: The core functionality is database CRUD operations, which are side-effect heavy and not pure functions suitable for PBT.

2. **UI Rendering**: Both Flutter mobile app and Next.js web admin involve UI rendering and layout, which are better tested with snapshot tests and visual regression tests.

3. **External Services**: The application heavily relies on external services (PostgreSQL, Firebase Cloud Messaging) that cannot be meaningfully tested with property-based approaches.

4. **Side Effects**: Most operations have side effects (database writes, push notifications, file storage) rather than pure input/output transformations.

5. **Infrastructure**: Deployment, database migrations, and infrastructure concerns are not amenable to property-based testing.

**Appropriate Testing Strategy**: The testing strategy focuses on:
- **Unit tests** for validation logic and business rules
- **Integration tests** for API endpoints and database operations
- **E2E tests** for critical user flows
- **Mock-based tests** for external services
- **Manual testing** for UI/UX and accessibility

This approach provides comprehensive coverage appropriate for a full-stack CRUD application with offline capabilities.

