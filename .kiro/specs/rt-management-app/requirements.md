# Requirements Document

## Introduction

The RT Management Application is a comprehensive neighborhood association management system designed for Indonesian RT (Rukun Tetangga) communities. The system consists of a Flutter mobile application for residents and a Next.js web application for administrators, backed by a PostgreSQL database. The application manages patrol schedules, announcements, cash transactions, and resident communications with offline-first capabilities and real-time push notifications.

## Glossary

- **RT_System**: The complete RT Management Application including mobile app, web admin, and backend API
- **Mobile_App**: The Flutter-based mobile application used by residents
- **Web_Admin**: The Next.js-based web application used by administrators
- **API_Server**: The Next.js API routes handling all backend operations
- **Database**: The PostgreSQL database storing all application data
- **JWT_Authenticator**: The authentication system using JSON Web Tokens
- **Notification_Service**: The Firebase Cloud Messaging service for push notifications
- **Local_Storage**: The Hive or Drift offline storage in the mobile app
- **Warga**: A resident user role with limited permissions
- **Pengurus**: An administrator user role with full permissions
- **Jadwal_Ronda**: Patrol schedule entries
- **Konfirmasi_Ronda**: Patrol attendance confirmation records
- **Pengumuman**: Announcement records
- **Kas_Transaksi**: Cash transaction records
- **Kas_Jenis**: Cash transaction type definitions
- **Sync_Engine**: The component responsible for synchronizing offline data with the server

## Requirements

### Requirement 1: User Authentication

**User Story:** As a resident or administrator, I want to securely log in to the system, so that I can access features appropriate to my role.

#### Acceptance Criteria

1. WHEN a user submits valid credentials, THE JWT_Authenticator SHALL generate a JWT token containing user ID, role, and expiration time
2. WHEN a user submits invalid credentials, THE JWT_Authenticator SHALL return an authentication error within 200ms
3. THE JWT_Authenticator SHALL support two roles: warga and pengurus
4. WHEN a JWT token expires, THE API_Server SHALL reject requests with an authentication error
5. THE Mobile_App SHALL store JWT tokens securely in Local_Storage
6. WHEN the Mobile_App makes an API request, THE HTTP_Client SHALL automatically include the JWT token in the Authorization header
7. THE Web_Admin SHALL use next-auth for session management with JWT strategy

### Requirement 2: User Management

**User Story:** As an administrator, I want to manage resident accounts, so that I can control who has access to the system.

#### Acceptance Criteria

1. WHERE the user has pengurus role, THE RT_System SHALL allow creating new user accounts
2. WHEN creating a user account, THE API_Server SHALL validate that nama, no_rumah, role, and telepon are provided
3. THE Database SHALL store each user with a UUID primary key
4. WHERE the user has pengurus role, THE RT_System SHALL allow updating user information
5. WHERE the user has pengurus role, THE RT_System SHALL allow deactivating user accounts
6. THE API_Server SHALL validate all user input using zod schemas before database operations
7. WHEN a user account is created, THE Database SHALL ensure no_rumah is unique within the RT

### Requirement 3: Patrol Schedule Management

**User Story:** As an administrator, I want to create and manage patrol schedules, so that residents know when they are assigned to patrol duty.

#### Acceptance Criteria

1. WHERE the user has pengurus role, THE RT_System SHALL allow creating Jadwal_Ronda entries
2. WHEN creating a Jadwal_Ronda entry, THE API_Server SHALL validate that tanggal and petugas_id are provided
3. THE Database SHALL store each Jadwal_Ronda with a UUID primary key
4. THE Jadwal_Ronda SHALL reference a valid user ID in the petugas_id field
5. THE Jadwal_Ronda SHALL have a status field with ENUM values: dijadwalkan, selesai, dibatalkan
6. WHERE the user has pengurus role, THE RT_System SHALL allow updating Jadwal_Ronda status
7. THE Mobile_App SHALL display upcoming patrol assignments for the logged-in user
8. WHEN a new Jadwal_Ronda is created, THE Notification_Service SHALL send a push notification to the assigned petugas

### Requirement 4: Patrol Attendance Confirmation

**User Story:** As a resident, I want to confirm my attendance for patrol duty, so that the administrator knows I completed my assignment.

#### Acceptance Criteria

1. WHEN a resident views their assigned Jadwal_Ronda, THE Mobile_App SHALL display a confirmation button
2. WHEN a resident confirms attendance, THE API_Server SHALL create a Konfirmasi_Ronda record
3. THE Database SHALL store each Konfirmasi_Ronda with a UUID primary key
4. THE Konfirmasi_Ronda SHALL reference valid jadwal_ronda and warga_id foreign keys
5. THE Konfirmasi_Ronda SHALL have a hadir field indicating attendance status
6. THE API_Server SHALL prevent duplicate Konfirmasi_Ronda records for the same ronda_id and warga_id combination
7. WHERE the user has pengurus role, THE Web_Admin SHALL display all Konfirmasi_Ronda records for a given Jadwal_Ronda
8. WHEN a Konfirmasi_Ronda is created while offline, THE Sync_Engine SHALL queue it for synchronization when connectivity is restored

### Requirement 5: Announcements System

**User Story:** As an administrator, I want to publish announcements to all residents, so that I can communicate important information about RT activities.

#### Acceptance Criteria

1. WHERE the user has pengurus role, THE RT_System SHALL allow creating Pengumuman entries
2. WHEN creating a Pengumuman, THE API_Server SHALL validate that judul and kategori are provided
3. THE Database SHALL store each Pengumuman with a UUID primary key
4. THE Pengumuman SHALL have a kategori field with ENUM values: umum, acara, darurat, pengingat
5. THE Pengumuman SHALL optionally include a tanggal_acara field for event announcements
6. THE Pengumuman SHALL reference the creating user in the dibuat_oleh field
7. WHEN a new Pengumuman is created, THE Notification_Service SHALL send push notifications to all residents
8. THE Mobile_App SHALL display Pengumuman entries sorted by creation date in descending order
9. WHERE kategori is darurat, THE Notification_Service SHALL use high-priority push notification delivery
10. THE Mobile_App SHALL cache Pengumuman entries in Local_Storage for offline viewing

### Requirement 6: Cash Transaction Types Management

**User Story:** As an administrator, I want to define types of cash transactions, so that I can standardize dues and fees collection.

#### Acceptance Criteria

1. WHERE the user has pengurus role, THE RT_System SHALL allow creating Kas_Jenis entries
2. WHEN creating a Kas_Jenis, THE API_Server SHALL validate that nama and nominal_default are provided
3. THE Database SHALL store each Kas_Jenis with a UUID primary key
4. THE Kas_Jenis SHALL have a nominal_default field of type NUMERIC with precision for currency
5. WHERE the user has pengurus role, THE RT_System SHALL allow updating Kas_Jenis entries
6. THE API_Server SHALL prevent deletion of Kas_Jenis entries that are referenced by existing Kas_Transaksi records

### Requirement 7: Cash Transaction Management

**User Story:** As an administrator, I want to record cash transactions for residents, so that I can track dues payments and financial obligations.

#### Acceptance Criteria

1. WHERE the user has pengurus role, THE RT_System SHALL allow creating Kas_Transaksi entries
2. WHEN creating a Kas_Transaksi, THE API_Server SHALL validate that warga_id, jenis_id, and jumlah are provided
3. THE Database SHALL store each Kas_Transaksi with a UUID primary key
4. THE Kas_Transaksi SHALL reference valid warga_id and jenis_id foreign keys
5. THE Kas_Transaksi SHALL have a jumlah field of type NUMERIC with precision for currency
6. THE Kas_Transaksi SHALL have a status field with ENUM values: tertunda, lunas, dibatalkan
7. THE Database SHALL use ACID transactions for all Kas_Transaksi operations to prevent duplicate entries or data loss
8. WHEN a database connection drops during Kas_Transaksi creation, THE Database SHALL rollback the incomplete transaction
9. THE Mobile_App SHALL display Kas_Transaksi history for the logged-in resident
10. WHERE the user has pengurus role, THE Web_Admin SHALL display aggregate financial reports across all Kas_Transaksi records

### Requirement 8: Push Notifications

**User Story:** As a resident, I want to receive push notifications for important updates, so that I stay informed about RT activities without constantly checking the app.

#### Acceptance Criteria

1. WHEN the Mobile_App is installed, THE Mobile_App SHALL request notification permissions from the user
2. WHEN notification permission is granted, THE Mobile_App SHALL register the device token with Firebase Cloud Messaging
3. THE API_Server SHALL store device tokens associated with user accounts
4. WHEN an administrator creates a new Pengumuman, THE Notification_Service SHALL send push notifications to all registered devices
5. WHEN a new Jadwal_Ronda is assigned to a resident, THE Notification_Service SHALL send a push notification to that resident's device
6. THE Mobile_App SHALL display notification content when the app is in foreground
7. WHEN a push notification is received while the app is in background, THE Mobile_App SHALL display a system notification
8. WHEN a user taps a notification, THE Mobile_App SHALL navigate to the relevant content screen

### Requirement 9: Offline-First Mobile Functionality

**User Story:** As a resident, I want to use the mobile app even without internet connectivity, so that I can view information and queue actions for later synchronization.

#### Acceptance Criteria

1. THE Mobile_App SHALL use Hive or Drift for Local_Storage of application data
2. WHEN the Mobile_App fetches data from the API_Server, THE Mobile_App SHALL cache the response in Local_Storage
3. WHEN the Mobile_App is offline, THE Mobile_App SHALL serve data from Local_Storage
4. WHEN a user performs a write operation while offline, THE Sync_Engine SHALL queue the operation in Local_Storage
5. WHEN connectivity is restored, THE Sync_Engine SHALL automatically synchronize queued operations with the API_Server
6. THE Sync_Engine SHALL handle conflict resolution when local and server data diverge
7. THE Mobile_App SHALL display a visual indicator when operating in offline mode
8. WHEN synchronization fails due to validation errors, THE Sync_Engine SHALL notify the user and retain the queued operation for manual review

### Requirement 10: API Input Validation

**User Story:** As a system administrator, I want all API inputs to be validated, so that invalid data cannot corrupt the database or cause security vulnerabilities.

#### Acceptance Criteria

1. THE API_Server SHALL use zod schemas to validate all request bodies at every endpoint
2. WHEN an API request contains invalid data, THE API_Server SHALL return a 400 status code with descriptive error messages
3. THE API_Server SHALL validate data types, required fields, and format constraints before processing requests
4. THE API_Server SHALL sanitize string inputs to prevent SQL injection attacks
5. THE API_Server SHALL validate that foreign key references exist before creating related records
6. THE API_Server SHALL validate that ENUM values match defined constants
7. THE API_Server SHALL validate numeric fields for reasonable ranges appropriate to the business domain

### Requirement 11: Database Schema and Migrations

**User Story:** As a developer, I want automated database migrations, so that schema changes can be applied consistently across environments.

#### Acceptance Criteria

1. THE RT_System SHALL use Prisma ORM for all database operations
2. THE Prisma_Schema SHALL define all tables with UUID primary keys
3. WHEN a schema change is made, THE Developer SHALL generate a Prisma migration
4. THE Prisma_Migration SHALL be applied automatically during deployment
5. THE Database SHALL enforce foreign key constraints for all relationships
6. THE Database SHALL use appropriate indexes on frequently queried fields
7. THE Database SHALL enforce NOT NULL constraints on required fields as defined in the schema

### Requirement 12: Role-Based Access Control

**User Story:** As a system administrator, I want role-based access control enforced at the API level, so that residents cannot access administrative functions.

#### Acceptance Criteria

1. THE API_Server SHALL verify JWT token validity on every protected endpoint request
2. WHEN a request requires pengurus role, THE API_Server SHALL reject requests from warga users with a 403 status code
3. THE API_Server SHALL allow warga users to view their own Jadwal_Ronda and Kas_Transaksi records
4. THE API_Server SHALL prevent warga users from viewing other residents' personal data
5. THE API_Server SHALL allow pengurus users to access all data and administrative functions
6. THE API_Server SHALL log all access control violations for security auditing
7. WHEN a JWT token is missing or invalid, THE API_Server SHALL return a 401 status code

### Requirement 13: Deployment and Infrastructure

**User Story:** As a system administrator, I want the application deployed on reliable infrastructure, so that residents can access the system with minimal downtime.

#### Acceptance Criteria

1. THE RT_System SHALL be deployable to Railway or Supabase platforms
2. THE API_Server SHALL use environment variables for all configuration including database connection strings and JWT secrets
3. THE Database SHALL use connection pooling to handle concurrent requests efficiently
4. THE API_Server SHALL implement health check endpoints for monitoring
5. THE Mobile_App SHALL be buildable for Android with APK output for sideloading
6. THE Mobile_App SHALL be publishable to Google Play Store
7. THE RT_System SHALL use Firebase Cloud Messaging free tier for push notifications
8. THE Deployment_Configuration SHALL include automated database backups

### Requirement 14: Data Integrity and Transactions

**User Story:** As a financial administrator, I want all cash transactions to be atomic and consistent, so that no money is lost or duplicated due to technical failures.

#### Acceptance Criteria

1. THE Database SHALL use PostgreSQL ACID properties for all Kas_Transaksi operations
2. WHEN a Kas_Transaksi operation fails, THE Database SHALL rollback all changes from that transaction
3. THE API_Server SHALL use database transactions for operations that modify multiple tables
4. WHEN a connection is lost during a transaction, THE Database SHALL automatically rollback incomplete changes
5. THE Database SHALL prevent duplicate Kas_Transaksi entries through unique constraints or application-level checks
6. THE API_Server SHALL implement idempotency for Kas_Transaksi creation using client-generated UUIDs
7. THE Database SHALL maintain referential integrity for all foreign key relationships

### Requirement 15: State Management in Mobile App

**User Story:** As a mobile app developer, I want predictable state management, so that the UI remains consistent and responsive.

#### Acceptance Criteria

1. THE Mobile_App SHALL use Riverpod for all state management
2. THE Mobile_App SHALL separate UI state from business logic using providers
3. WHEN data is fetched from the API_Server, THE Mobile_App SHALL update Riverpod providers to trigger UI updates
4. THE Mobile_App SHALL use StateNotifier or AsyncNotifier for complex state transitions
5. THE Mobile_App SHALL handle loading, success, and error states for all asynchronous operations
6. THE Mobile_App SHALL dispose of providers properly to prevent memory leaks
7. THE Mobile_App SHALL use Riverpod's dependency injection for testability

### Requirement 16: HTTP Client Configuration

**User Story:** As a mobile app developer, I want a configured HTTP client with automatic JWT handling, so that API requests are authenticated consistently.

#### Acceptance Criteria

1. THE Mobile_App SHALL use dio package for all HTTP requests
2. THE Mobile_App SHALL configure a dio interceptor to automatically add JWT tokens to request headers
3. WHEN a JWT token is expired, THE HTTP_Client SHALL attempt to refresh the token before retrying the request
4. WHEN a request fails with a 401 status, THE Mobile_App SHALL redirect the user to the login screen
5. THE HTTP_Client SHALL implement timeout handling with appropriate retry logic
6. THE HTTP_Client SHALL log request and response details for debugging in development mode
7. THE HTTP_Client SHALL handle network errors gracefully and provide user-friendly error messages

### Requirement 17: API Versioning and Structure

**User Story:** As an API developer, I want a versioned API structure, so that future changes can be made without breaking existing clients.

#### Acceptance Criteria

1. THE API_Server SHALL expose all endpoints under the /api/v1/* path prefix
2. THE API_Server SHALL handle requests from both Mobile_App and Web_Admin clients
3. THE API_Server SHALL return consistent JSON response formats with status, data, and error fields
4. THE API_Server SHALL use appropriate HTTP status codes for all responses
5. THE API_Server SHALL implement rate limiting to prevent abuse
6. THE API_Server SHALL support pagination for list endpoints with page and limit parameters
7. THE API_Server SHALL include API version in response headers for client compatibility checking

### Requirement 18: Security Best Practices

**User Story:** As a security administrator, I want the system to follow security best practices, so that resident data is protected from unauthorized access.

#### Acceptance Criteria

1. THE RT_System SHALL store passwords using bcrypt hashing with appropriate salt rounds
2. THE API_Server SHALL use HTTPS for all communications in production
3. THE API_Server SHALL implement CORS policies to restrict cross-origin requests
4. THE JWT_Authenticator SHALL use secure random secrets for token signing
5. THE API_Server SHALL sanitize all user inputs to prevent XSS attacks
6. THE Database SHALL use parameterized queries through Prisma to prevent SQL injection
7. THE Mobile_App SHALL store sensitive data encrypted in Local_Storage
8. THE API_Server SHALL implement request size limits to prevent denial-of-service attacks
9. THE RT_System SHALL log security events including failed login attempts and access violations

