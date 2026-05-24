# Implementation Plan: RT Management Application

## Overview

This implementation plan breaks down the RT Management Application into incremental coding tasks. The system consists of three main components:

1. **Backend API** (Next.js with TypeScript, Prisma ORM, PostgreSQL)
2. **Mobile Application** (Flutter with Dart, offline-first architecture)
3. **Integration** (Firebase Cloud Messaging, authentication flow, data synchronization)

The implementation follows a bottom-up approach: database schema → backend API → mobile app → integration and testing.

## Tasks

### Phase 1: Database and Backend Foundation

- [x] 1. Set up Next.js project and database infrastructure
  - Initialize Next.js 14+ project with TypeScript and App Router
  - Configure Prisma ORM with PostgreSQL connection
  - Set up environment variables for database URL and JWT secret
  - Create initial project structure: `/api/v1/*` routes, `/lib` for services
  - _Requirements: 13.2, 13.3, 17.1_

- [x] 2. Define database schema and run migrations
  - [x] 2.1 Create Prisma schema with all models
    - Define User model with Role enum (warga, pengurus)
    - Define JadwalRonda model with RondaStatus enum
    - Define KonfirmasiRonda model with unique constraint
    - Define Pengumuman model with PengumumanKategori enum
    - Define KasJenis and KasTransaksi models with TransaksiStatus enum
    - Define DeviceToken model for push notifications
    - Add appropriate indexes on foreign keys and frequently queried fields
    - _Requirements: 11.2, 11.6, 2.3, 3.3, 4.3, 5.3, 6.3, 7.3_
  
  - [x] 2.2 Generate and apply Prisma migrations
    - Run `prisma migrate dev` to create initial migration
    - Verify all tables, constraints, and indexes are created
    - _Requirements: 11.3, 11.4, 11.5, 11.7_
  
  - [ ]* 2.3 Create database seed script
    - Create seed data for testing: sample users, kas jenis, jadwal ronda
    - Run seed script to populate test database
    - _Requirements: 2.3, 6.3_

- [ ] 3. Implement authentication service and middleware
  - [ ] 3.1 Create authentication service
    - Implement password hashing with bcrypt (10 salt rounds)
    - Implement JWT token generation with user ID, role, and expiration
    - Implement JWT token verification function
    - Create login function that validates credentials and returns token
    - _Requirements: 1.1, 1.2, 18.1, 18.4_
  
  - [ ] 3.2 Create JWT verification middleware
    - Extract JWT token from Authorization header
    - Verify token signature and expiration
    - Attach decoded user payload to request object
    - Return 401 error for missing or invalid tokens
    - _Requirements: 1.4, 12.1, 12.7_
  
  - [ ] 3.3 Create role-based access control middleware
    - Check user role from JWT payload
    - Return 403 error if user lacks required role
    - Log access control violations
    - _Requirements: 12.2, 12.6_
  
  - [ ]* 3.4 Write unit tests for authentication service
    - Test password hashing and comparison
    - Test JWT token generation and verification
    - Test token expiration handling
    - _Requirements: 1.1, 1.2, 1.4_

- [ ] 4. Create Zod validation schemas
  - Define LoginSchema for authentication
  - Define CreateUserSchema and UpdateUserSchema
  - Define CreateJadwalRondaSchema and UpdateJadwalRondaSchema
  - Define CreateKonfirmasiSchema
  - Define CreatePengumumanSchema
  - Define CreateKasJenisSchema, CreateKasTransaksiSchema, UpdateKasTransaksiSchema
  - _Requirements: 10.1, 10.2, 10.3, 10.6_

- [ ] 5. Checkpoint - Verify foundation setup
  - Ensure database migrations applied successfully
  - Ensure authentication service generates and verifies tokens
  - Ensure Zod schemas validate correctly
  - Ask the user if questions arise

### Phase 2: Backend API Endpoints

- [ ] 6. Implement authentication endpoints
  - [ ] 6.1 Create POST /api/v1/auth/login endpoint
    - Validate request body with LoginSchema
    - Query user by username (noRumah field)
    - Compare password with stored hash
    - Generate JWT token on success
    - Return token and user data (excluding password)
    - Return 401 error for invalid credentials
    - _Requirements: 1.1, 1.2, 10.1, 10.2_
  
  - [ ]* 6.2 Write integration tests for login endpoint
    - Test successful login with valid credentials
    - Test failed login with invalid credentials
    - Test validation errors for missing fields
    - _Requirements: 1.1, 1.2_

- [ ] 7. Implement user management endpoints
  - [ ] 7.1 Create GET /api/v1/users endpoint
    - Apply JWT verification middleware
    - Apply pengurus role requirement
    - Query all users from database
    - Return user list (excluding passwords)
    - _Requirements: 2.1, 12.1, 12.2, 12.5_
  
  - [ ] 7.2 Create POST /api/v1/users endpoint
    - Apply JWT verification and pengurus role middleware
    - Validate request body with CreateUserSchema
    - Hash password with bcrypt
    - Create user with UUID primary key
    - Ensure noRumah uniqueness
    - Return created user (excluding password)
    - _Requirements: 2.1, 2.2, 2.3, 2.6, 2.7, 18.1_
  
  - [ ] 7.3 Create PUT /api/v1/users/:id endpoint
    - Apply JWT verification and pengurus role middleware
    - Validate request body with UpdateUserSchema
    - Update user fields
    - Return updated user
    - _Requirements: 2.4, 2.6_
  
  - [ ] 7.4 Create DELETE /api/v1/users/:id endpoint
    - Apply JWT verification and pengurus role middleware
    - Soft delete or hard delete user
    - Return success response
    - _Requirements: 2.5_
  
  - [ ]* 7.5 Write integration tests for user management
    - Test creating user with valid data
    - Test duplicate noRumah rejection
    - Test warga role cannot access endpoints
    - Test updating and deleting users
    - _Requirements: 2.1, 2.2, 2.4, 2.5, 12.2_

- [ ] 8. Implement patrol schedule endpoints
  - [ ] 8.1 Create GET /api/v1/jadwal-ronda endpoint
    - Apply JWT verification middleware
    - Support query parameters: petugasId, startDate, endDate
    - Filter jadwal ronda by query parameters
    - Include petugas user data in response
    - Return jadwal list sorted by date descending
    - _Requirements: 3.7, 12.1_
  
  - [ ] 8.2 Create POST /api/v1/jadwal-ronda endpoint
    - Apply JWT verification and pengurus role middleware
    - Validate request body with CreateJadwalRondaSchema
    - Verify petugasId references valid user
    - Create jadwal ronda with UUID and default status 'dijadwalkan'
    - Return created jadwal ronda
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5, 10.5_
  
  - [ ] 8.3 Create PUT /api/v1/jadwal-ronda/:id endpoint
    - Apply JWT verification and pengurus role middleware
    - Validate request body with UpdateJadwalRondaSchema
    - Update jadwal ronda status
    - Return updated jadwal ronda
    - _Requirements: 3.6_
  
  - [ ]* 8.4 Write integration tests for jadwal ronda endpoints
    - Test creating jadwal with valid data
    - Test querying jadwal by petugas
    - Test updating jadwal status
    - Test invalid petugasId rejection
    - _Requirements: 3.1, 3.2, 3.6, 10.5_

- [ ] 9. Implement patrol confirmation endpoints
  - [ ] 9.1 Create POST /api/v1/jadwal-ronda/:id/konfirmasi endpoint
    - Apply JWT verification middleware
    - Validate request body with CreateKonfirmasiSchema
    - Get wargaId from JWT payload
    - Verify rondaId exists
    - Create konfirmasi with unique constraint (rondaId, wargaId)
    - Return 409 error if duplicate konfirmasi
    - Return created konfirmasi
    - _Requirements: 4.2, 4.3, 4.4, 4.5, 4.6_
  
  - [ ] 9.2 Create GET /api/v1/jadwal-ronda/:id/konfirmasi endpoint
    - Apply JWT verification middleware
    - Require pengurus role for viewing all konfirmasi
    - Query all konfirmasi for given rondaId
    - Include warga user data in response
    - Return konfirmasi list
    - _Requirements: 4.7_
  
  - [ ]* 9.3 Write integration tests for konfirmasi endpoints
    - Test creating konfirmasi with valid data
    - Test duplicate konfirmasi rejection
    - Test pengurus can view all konfirmasi
    - _Requirements: 4.2, 4.6, 4.7_

- [ ] 10. Implement announcement endpoints
  - [ ] 10.1 Create GET /api/v1/pengumuman endpoint
    - Apply JWT verification middleware
    - Support query parameters: kategori, page, limit
    - Query pengumuman with pagination
    - Filter by kategori if provided
    - Sort by createdAt descending
    - Return pengumuman list with total count
    - _Requirements: 5.8, 17.6_
  
  - [ ] 10.2 Create POST /api/v1/pengumuman endpoint
    - Apply JWT verification and pengurus role middleware
    - Validate request body with CreatePengumumanSchema
    - Get dibuatOleh from JWT payload
    - Create pengumuman with UUID
    - Return created pengumuman
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 5.6_
  
  - [ ]* 10.3 Write integration tests for pengumuman endpoints
    - Test creating pengumuman with valid data
    - Test querying with pagination
    - Test filtering by kategori
    - Test warga can view but not create
    - _Requirements: 5.1, 5.8, 12.2_

- [ ] 11. Implement cash transaction endpoints
  - [ ] 11.1 Create GET /api/v1/kas/jenis endpoint
    - Apply JWT verification middleware
    - Query all kas jenis from database
    - Return kas jenis list
    - _Requirements: 6.1_
  
  - [ ] 11.2 Create POST /api/v1/kas/jenis endpoint
    - Apply JWT verification and pengurus role middleware
    - Validate request body with CreateKasJenisSchema
    - Create kas jenis with UUID
    - Return created kas jenis
    - _Requirements: 6.1, 6.2, 6.3, 6.4_
  
  - [ ] 11.3 Create GET /api/v1/kas/transaksi endpoint
    - Apply JWT verification middleware
    - Support query parameters: wargaId, status, page, limit
    - If user is warga, filter to only their transactions
    - If user is pengurus, allow viewing all transactions
    - Return transaksi list with pagination and total count
    - _Requirements: 7.9, 12.3, 12.4, 17.6_
  
  - [ ] 11.4 Create POST /api/v1/kas/transaksi endpoint
    - Apply JWT verification and pengurus role middleware
    - Validate request body with CreateKasTransaksiSchema
    - Use Prisma transaction for ACID guarantees
    - Verify wargaId and jenisId exist
    - Create kas transaksi with UUID and default status 'tertunda'
    - Rollback on any error
    - Return created transaksi
    - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7, 7.8, 14.1, 14.2, 14.3, 14.4, 14.6_
  
  - [ ] 11.5 Create PUT /api/v1/kas/transaksi/:id endpoint
    - Apply JWT verification and pengurus role middleware
    - Validate request body with UpdateKasTransaksiSchema
    - Update transaksi status
    - Return updated transaksi
    - _Requirements: 7.6_
  
  - [ ]* 11.6 Write integration tests for kas endpoints
    - Test creating kas jenis and transaksi
    - Test warga can only view own transactions
    - Test pengurus can view all transactions
    - Test transaction rollback on database error
    - Test duplicate prevention
    - _Requirements: 7.1, 7.7, 7.8, 12.3, 12.4, 14.2_

- [ ] 12. Checkpoint - Verify all API endpoints
  - Test all endpoints with Postman or similar tool
  - Verify authentication and authorization work correctly
  - Verify validation errors return appropriate messages
  - Ask the user if questions arise

### Phase 3: Push Notification Service

- [ ] 13. Implement Firebase Cloud Messaging integration
  - [ ] 13.1 Set up Firebase Admin SDK
    - Install firebase-admin package
    - Initialize Firebase Admin with service account credentials
    - Create NotificationService class with FCM client
    - _Requirements: 8.3_
  
  - [ ] 13.2 Create device token management endpoints
    - Create POST /api/v1/device-tokens endpoint
    - Apply JWT verification middleware
    - Store device token associated with user ID
    - Handle duplicate tokens (upsert)
    - _Requirements: 8.2, 8.3_
  
  - [ ] 13.3 Implement notification sending functions
    - Create sendToUser function that sends to all user's devices
    - Create sendToAll function that sends to all registered devices
    - Create sendToRole function that sends to users with specific role
    - Handle FCM errors (invalid tokens, rate limits)
    - Remove invalid tokens from database
    - _Requirements: 8.4, 8.5_
  
  - [ ] 13.4 Integrate notifications with business logic
    - Send notification when jadwal ronda is created (to assigned petugas)
    - Send notification when pengumuman is created (to all users)
    - Use high priority for darurat kategori pengumuman
    - _Requirements: 3.8, 5.7, 5.9_
  
  - [ ]* 13.5 Write integration tests for notification service
    - Test device token registration
    - Test sending notifications to users
    - Test invalid token removal
    - Mock FCM client for testing
    - _Requirements: 8.2, 8.3, 8.4_

### Phase 4: Flutter Mobile Application Foundation

- [x] 14. Set up Flutter project and dependencies
  - Initialize Flutter project with appropriate package name
  - Add dependencies: riverpod, dio, hive/drift, firebase_messaging
  - Configure Android build settings
  - Set up project structure: /lib/models, /lib/providers, /lib/repositories, /lib/screens, /lib/services
  - _Requirements: 13.5_

- [ ] 15. Create data models
  - [ ] 15.1 Create User model
    - Define User class with id, nama, noRumah, role, telepon fields
    - Implement fromJson and toJson methods
    - _Requirements: 2.3_
  
  - [ ] 15.2 Create JadwalRonda model
    - Define JadwalRonda class with id, tanggal, petugasId, status, petugas fields
    - Implement fromJson and toJson methods
    - _Requirements: 3.3_
  
  - [ ] 15.3 Create Pengumuman model
    - Define Pengumuman class with id, judul, isi, kategori, tanggalAcara, createdAt fields
    - Implement fromJson and toJson methods
    - _Requirements: 5.3_
  
  - [ ] 15.4 Create KasTransaksi and KasJenis models
    - Define KasJenis class with id, nama, nominalDefault fields
    - Define KasTransaksi class with id, wargaId, jenisId, jumlah, status, createdAt, jenis fields
    - Implement fromJson and toJson methods for both
    - _Requirements: 6.3, 7.3_
  
  - [ ]* 15.5 Write unit tests for data models
    - Test JSON serialization and deserialization
    - Test with sample API responses
    - _Requirements: 2.3, 3.3, 5.3, 6.3, 7.3_

- [ ] 16. Implement HTTP client and authentication
  - [ ] 16.1 Create DioClient with interceptors
    - Configure dio with base URL, timeouts
    - Create AuthInterceptor to add JWT token to requests
    - Create ErrorInterceptor to handle 401/403 errors
    - Add logging interceptor for development
    - _Requirements: 1.6, 16.1, 16.2, 16.3, 16.5, 16.6_
  
  - [ ] 16.2 Create SecureStorageService
    - Use flutter_secure_storage for token storage
    - Implement saveToken, getToken, deleteToken methods
    - _Requirements: 1.5, 18.7_
  
  - [ ] 16.3 Create AuthRepository
    - Implement login method that calls API and stores token
    - Implement logout method that clears token
    - Implement getCurrentUser method
    - Implement isAuthenticated method
    - _Requirements: 1.1, 1.5_
  
  - [ ] 16.4 Create AuthProvider with Riverpod
    - Create StateNotifier for authentication state
    - Expose login, logout, and current user
    - Handle loading and error states
    - _Requirements: 15.1, 15.2, 15.4_
  
  - [ ]* 16.5 Write unit tests for authentication
    - Test login with valid credentials
    - Test login with invalid credentials
    - Test token storage and retrieval
    - Mock dio client for testing
    - _Requirements: 1.1, 1.2, 1.5_

- [ ] 17. Implement local storage and caching
  - [ ] 17.1 Create CacheService interface and implementation
    - Choose Hive or Drift for local storage
    - Implement get, set, delete, getList, setList methods
    - Initialize storage on app startup
    - _Requirements: 9.1, 9.2_
  
  - [ ] 17.2 Create repositories with caching
    - Create JadwalRondaRepository with cache-first strategy
    - Create PengumumanRepository with cache-first strategy
    - Create KasTransaksiRepository with cache-first strategy
    - Fetch from cache first, then API in background
    - Update cache with fresh data from API
    - _Requirements: 9.2, 9.3, 5.10_
  
  - [ ]* 17.3 Write unit tests for caching logic
    - Test cache hit returns cached data
    - Test cache miss fetches from API
    - Test cache updates with fresh data
    - _Requirements: 9.2, 9.3_

- [ ] 18. Checkpoint - Verify mobile app foundation
  - Ensure HTTP client makes authenticated requests
  - Ensure authentication flow works end-to-end
  - Ensure data models serialize correctly
  - Ensure caching stores and retrieves data
  - Ask the user if questions arise

### Phase 5: Flutter Mobile Application UI

- [ ] 19. Create authentication screens
  - [ ] 19.1 Create LoginScreen
    - Build login form with username and password fields
    - Connect to AuthProvider for login action
    - Show loading indicator during login
    - Display error messages for failed login
    - Navigate to home screen on success
    - _Requirements: 1.1, 1.2_
  
  - [ ]* 19.2 Write widget tests for LoginScreen
    - Test form validation
    - Test error message display
    - Test navigation on success
    - _Requirements: 1.1, 1.2_

- [ ] 20. Create home screen and navigation
  - [ ] 20.1 Create HomeScreen with bottom navigation
    - Create tabs for: Jadwal Ronda, Pengumuman, Kas, Profile
    - Implement navigation between tabs
    - Show user role badge (warga/pengurus)
    - _Requirements: 3.7, 5.8, 7.9_
  
  - [ ] 20.2 Create AppBar with offline indicator
    - Show connectivity status in app bar
    - Display "Offline Mode" badge when no connection
    - _Requirements: 9.7_

- [ ] 21. Create patrol schedule screens
  - [ ] 21.1 Create JadwalRondaListScreen
    - Display list of jadwal ronda for logged-in user
    - Show tanggal, status, and petugas name
    - Filter upcoming vs past schedules
    - Pull-to-refresh to fetch latest data
    - _Requirements: 3.7_
  
  - [ ] 21.2 Create JadwalRondaDetailScreen
    - Show full jadwal ronda details
    - Show confirmation button for assigned petugas
    - Call konfirmasi API on button tap
    - Show success message after confirmation
    - _Requirements: 4.1, 4.2_
  
  - [ ]* 21.3 Write widget tests for jadwal ronda screens
    - Test list displays correctly
    - Test confirmation button interaction
    - Test success message display
    - _Requirements: 3.7, 4.1, 4.2_

- [ ] 22. Create announcement screens
  - [ ] 22.1 Create PengumumanListScreen
    - Display list of pengumuman sorted by date
    - Show judul, kategori badge, and date
    - Implement pagination with infinite scroll
    - Pull-to-refresh to fetch latest data
    - _Requirements: 5.8_
  
  - [ ] 22.2 Create PengumumanDetailScreen
    - Show full pengumuman content (judul, isi, kategori, tanggalAcara)
    - Format tanggalAcara for event announcements
    - _Requirements: 5.8_
  
  - [ ] 22.3 Create CreatePengumumanScreen (pengurus only)
    - Build form with judul, isi, kategori, tanggalAcara fields
    - Validate required fields
    - Call API to create pengumuman
    - Show success message and navigate back
    - _Requirements: 5.1, 5.2_
  
  - [ ]* 22.4 Write widget tests for pengumuman screens
    - Test list displays correctly
    - Test detail screen shows full content
    - Test create form validation
    - _Requirements: 5.1, 5.8_

- [ ] 23. Create cash transaction screens
  - [ ] 23.1 Create KasTransaksiListScreen
    - Display list of kas transaksi for logged-in user
    - Show jenis name, jumlah, status, and date
    - Filter by status (tertunda, lunas, dibatalkan)
    - Pull-to-refresh to fetch latest data
    - _Requirements: 7.9_
  
  - [ ] 23.2 Create KasTransaksiDetailScreen
    - Show full transaksi details
    - Display jenis information
    - Show status badge with color coding
    - _Requirements: 7.9_
  
  - [ ]* 23.3 Write widget tests for kas screens
    - Test list displays correctly
    - Test filtering by status
    - Test detail screen shows full information
    - _Requirements: 7.9_

- [ ] 24. Create user management screens (pengurus only)
  - [ ] 24.1 Create UserListScreen
    - Display list of all users
    - Show nama, noRumah, role, telepon
    - Add button to create new user
    - _Requirements: 2.1_
  
  - [ ] 24.2 Create CreateUserScreen
    - Build form with nama, noRumah, role, telepon, password fields
    - Validate required fields and formats
    - Call API to create user
    - Show success message and navigate back
    - _Requirements: 2.1, 2.2_
  
  - [ ]* 24.3 Write widget tests for user management screens
    - Test list displays correctly
    - Test create form validation
    - Test success flow
    - _Requirements: 2.1, 2.2_

### Phase 6: Offline Synchronization

- [ ] 25. Implement sync engine
  - [ ] 25.1 Create SyncQueue for pending operations
    - Define PendingOperation model with id, type, data, timestamp
    - Implement enqueue, getPending, markComplete, markFailed methods
    - Store pending operations in local storage
    - _Requirements: 9.4_
  
  - [ ] 25.2 Create ConnectivityMonitor
    - Use connectivity_plus package to monitor network status
    - Expose stream of connectivity changes
    - _Requirements: 9.4, 9.5_
  
  - [ ] 25.3 Create SyncEngine
    - Implement sync method that processes pending operations
    - Execute operations in order (FIFO)
    - Handle success: remove from queue, update cache
    - Handle failure: keep in queue, notify user
    - Implement conflict resolution for data divergence
    - _Requirements: 9.4, 9.5, 9.6, 9.8_
  
  - [ ] 25.4 Integrate sync with repositories
    - Modify repositories to queue write operations when offline
    - Trigger sync automatically when connectivity restored
    - Show sync status in UI
    - _Requirements: 9.4, 9.5_
  
  - [ ]* 25.5 Write unit tests for sync engine
    - Test queuing operations when offline
    - Test processing queue when online
    - Test conflict resolution
    - Test error handling
    - _Requirements: 9.4, 9.5, 9.6, 9.8_

### Phase 7: Push Notifications Integration

- [ ] 26. Implement Firebase Cloud Messaging in mobile app
  - [ ] 26.1 Configure Firebase for Android
    - Add google-services.json to Android project
    - Configure Firebase in Android build files
    - Request notification permissions
    - _Requirements: 8.1_
  
  - [ ] 26.2 Create NotificationService
    - Initialize Firebase Messaging
    - Request notification permissions from user
    - Get FCM device token
    - Register device token with backend API
    - _Requirements: 8.1, 8.2, 8.3_
  
  - [ ] 26.3 Implement notification handlers
    - Handle foreground notifications (show in-app)
    - Handle background notifications (show system notification)
    - Handle notification tap (navigate to relevant screen)
    - _Requirements: 8.6, 8.7, 8.8_
  
  - [ ] 26.4 Create NotificationRouter
    - Parse notification data to determine target screen
    - Navigate to JadwalRondaDetail for ronda notifications
    - Navigate to PengumumanDetail for announcement notifications
    - _Requirements: 8.8_
  
  - [ ]* 26.5 Write integration tests for notifications
    - Test device token registration
    - Test notification display in foreground
    - Test navigation on notification tap
    - _Requirements: 8.2, 8.6, 8.8_

### Phase 8: Integration and Testing

- [ ] 27. Implement error handling and user feedback
  - [ ] 27.1 Create global error handler
    - Catch and display network errors with user-friendly messages
    - Handle authentication errors (redirect to login)
    - Handle validation errors (show field-specific messages)
    - _Requirements: 16.7_
  
  - [ ] 27.2 Add loading indicators and empty states
    - Show loading spinners during API calls
    - Show empty state messages when no data
    - Show error state with retry button
    - _Requirements: 15.5_
  
  - [ ] 27.3 Implement Indonesian error messages
    - Translate all error messages to Indonesian
    - Use user-friendly language for technical errors
    - _Requirements: 1.2_

- [ ] 28. Add API rate limiting and security headers
  - [ ] 28.1 Implement rate limiting middleware
    - Use rate limiting library (express-rate-limit or similar)
    - Configure limits per endpoint
    - Return 429 error when limit exceeded
    - _Requirements: 17.5, 18.8_
  
  - [ ] 28.2 Configure security headers
    - Enable CORS with appropriate origins
    - Add security headers (helmet.js or similar)
    - Enforce HTTPS in production
    - _Requirements: 18.2, 18.3_
  
  - [ ]* 28.3 Write security tests
    - Test rate limiting enforcement
    - Test CORS policy
    - Test SQL injection prevention
    - _Requirements: 17.5, 18.3, 18.6_

- [ ] 29. Create deployment configuration
  - [ ] 29.1 Create environment configuration files
    - Create .env.example with all required variables
    - Document environment variables in README
    - _Requirements: 13.2_
  
  - [ ] 29.2 Configure database connection pooling
    - Set Prisma connection pool limits
    - Configure pool timeout
    - _Requirements: 13.3_
  
  - [ ] 29.3 Create health check endpoint
    - Create GET /api/health endpoint
    - Check database connectivity
    - Return status and version information
    - _Requirements: 13.4_
  
  - [ ] 29.4 Create deployment documentation
    - Document Railway/Supabase deployment steps
    - Document Firebase setup for push notifications
    - Document database migration process
    - _Requirements: 13.1, 13.7, 13.8_

- [ ] 30. Final checkpoint - End-to-end testing
  - Test complete user flows: login → view data → create data → logout
  - Test offline mode: go offline → create data → go online → verify sync
  - Test push notifications: create announcement → verify notification received
  - Test role-based access: verify warga cannot access pengurus features
  - Test on multiple Android devices with different screen sizes
  - Ensure all tests pass, ask the user if questions arise

## Notes

- Tasks marked with `*` are optional testing tasks and can be skipped for faster MVP delivery
- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation and provide opportunities for user feedback
- The implementation follows a bottom-up approach: database → backend → mobile → integration
- All code should follow the technology stack specified in the design document
- Use TypeScript for backend (Next.js) and Dart for mobile (Flutter)
- Ensure all API endpoints follow RESTful conventions under `/api/v1/*`
- Ensure all database operations use Prisma ORM with proper error handling
- Ensure mobile app implements offline-first architecture with sync engine
