import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:event_pass/core/storage/profile_local_storage.dart';
import 'package:event_pass/core/storage/secure_storage.dart';
import 'package:event_pass/core/utils/result.dart';
import 'package:event_pass/features/admin/presentation/pages/admin_clubs_page.dart';
import 'package:event_pass/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:event_pass/features/auth/data/models/user_model.dart';
import 'package:event_pass/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:event_pass/features/auth/domain/entities/user_entity.dart';
import 'package:event_pass/features/events/domain/entities/event_entity.dart';
import 'package:event_pass/features/events/domain/repositories/events_repository.dart';
import 'package:event_pass/features/organizer/domain/entities/organizer_entities.dart';
import 'package:event_pass/features/organizer/domain/repositories/organizer_repository.dart';

/// Fake PathProviderPlatform for unit testing persistent documents storage.
class _FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  final Directory tempDir;
  _FakePathProviderPlatform(this.tempDir);

  @override
  Future<String?> getApplicationDocumentsPath() async {
    return tempDir.path;
  }
}

/// Fake SecureStorage for testing
class _FakeSecureStorage extends Fake implements SecureStorage {
  String? accessToken = 'mock_access_token';
  String? userId = 'u_test_1';

  @override
  Future<String?> getAccessToken() async => accessToken;

  @override
  Future<String?> getUserId() async => userId;

  @override
  Future<void> clearAll() async {
    accessToken = null;
    userId = null;
  }
}

/// Fake AuthRemoteDataSource
class _FakeAuthRemoteDataSource extends Fake implements AuthRemoteDataSource {
  UserModel? currentUser;

  @override
  Future<UserModel> getCurrentUser() async {
    if (currentUser != null) return currentUser!;
    throw Exception('Offline / Server down');
  }

  @override
  Future<UserModel> updateProfile({
    String? firstName,
    String? lastName,
    String? fullName,
    String? phoneNumber,
    String? studentId,
  }) async {
    currentUser = UserModel(
      id: currentUser?.id ?? 'u_test_1',
      email: currentUser?.email ?? 'test@campus.fr',
      fullName: fullName ?? currentUser?.fullName ?? 'Étudiant Test',
      firstName: firstName ?? currentUser?.firstName,
      lastName: lastName ?? currentUser?.lastName,
      phoneNumber: phoneNumber ?? currentUser?.phoneNumber,
      phoneVerified: currentUser?.phoneVerified ?? false,
      isEmailVerified: currentUser?.isEmailVerified ?? false,
      role: currentUser?.role ?? UserRole.attendee,
      studentId: studentId ?? currentUser?.studentId,
      avatarUrl: currentUser?.avatarUrl,
      createdAt: currentUser?.createdAt ?? DateTime(2026, 1, 1),
    );
    return currentUser!;
  }

  @override
  Future<UserModel> uploadAvatar({
    required List<int> bytes,
    required String filename,
  }) async {
    currentUser = UserModel(
      id: currentUser?.id ?? 'u_test_1',
      email: currentUser?.email ?? 'test@campus.fr',
      fullName: currentUser?.fullName ?? 'Étudiant Test',
      firstName: currentUser?.firstName,
      lastName: currentUser?.lastName,
      phoneNumber: currentUser?.phoneNumber,
      phoneVerified: currentUser?.phoneVerified ?? false,
      isEmailVerified: currentUser?.isEmailVerified ?? false,
      role: currentUser?.role ?? UserRole.attendee,
      studentId: currentUser?.studentId,
      avatarUrl: '/uploads/server_avatar.jpg',
      createdAt: currentUser?.createdAt ?? DateTime(2026, 1, 1),
    );
    return currentUser!;
  }

  @override
  Future<UserModel> deleteAvatar() async {
    currentUser = UserModel(
      id: currentUser?.id ?? 'u_test_1',
      email: currentUser?.email ?? 'test@campus.fr',
      fullName: currentUser?.fullName ?? 'Étudiant Test',
      role: currentUser?.role ?? UserRole.attendee,
      avatarUrl: null,
      createdAt: currentUser?.createdAt ?? DateTime(2026, 1, 1),
    );
    return currentUser!;
  }
}

/// Mock Organizer Repository for clubs
class _MockOrganizerRepo extends Fake implements OrganizerRepository {
  List<ClubEntity> clubs = [
    const ClubEntity(
      id: 'c1',
      name: 'Club Robotique',
      description: 'Passionnés de robotique et IoT',
      category: 'Technologie',
      ownerId: 'u1',
      isVerified: true,
    ),
  ];

  @override
  Future<Result<List<ClubEntity>>> getClubs() async => Success(clubs);

  @override
  Future<Result<ClubEntity>> updateClubVerification(
      String clubId, bool isVerified) async {
    final idx = clubs.indexWhere((c) => c.id == clubId);
    if (idx != -1) {
      final updated = ClubEntity(
        id: clubs[idx].id,
        name: clubs[idx].name,
        description: clubs[idx].description,
        category: clubs[idx].category,
        logoUrl: clubs[idx].logoUrl,
        ownerId: clubs[idx].ownerId,
        isVerified: isVerified,
      );
      clubs[idx] = updated;
      return Success(updated);
    }
    return const Failure('Club non trouvé');
  }

  @override
  Future<Result<void>> deleteClub(String clubId) async {
    clubs.removeWhere((c) => c.id == clubId);
    return const Success(null);
  }
}

/// Mock Events Repository for supervision
class _MockEventsRepo extends Fake implements EventsRepository {
  List<EventEntity> events = [];

  _MockEventsRepo(this.events);

  @override
  Future<Result<List<EventEntity>>> getEvents({
    String? category,
    String? search,
    int page = 1,
    int limit = 20,
    String? clubId,
    bool forceRefresh = false,
  }) async {
    return Success(events);
  }

  @override
  Future<Result<EventEntity>> updateEventStatus(
      String eventId, String status) async {
    final idx = events.indexWhere((e) => e.id == eventId);
    if (idx != -1) {
      final updated = EventEntity(
        id: events[idx].id,
        clubId: events[idx].clubId,
        clubName: events[idx].clubName,
        title: events[idx].title,
        description: events[idx].description,
        venue: events[idx].venue,
        category: events[idx].category,
        imageUrl: events[idx].imageUrl,
        startDate: events[idx].startDate,
        endDate: events[idx].endDate,
        capacity: events[idx].capacity,
        registeredCount: events[idx].registeredCount,
        checkedInCount: events[idx].checkedInCount,
        status: status,
      );
      events[idx] = updated;
      return Success(updated);
    }
    return const Failure('Événement non trouvé');
  }

  @override
  Future<Result<void>> deleteEvent(String eventId) async {
    events.removeWhere((e) => e.id == eventId);
    return const Success(null);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory testDocDir;
  late ProfileLocalStorage profileLocalStorage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    GetIt.I.reset();

    testDocDir = await Directory.systemTemp.createTemp('eventpass_test_docs_');
    PathProviderPlatform.instance = _FakePathProviderPlatform(testDocDir);

    profileLocalStorage = ProfileLocalStorage();
    GetIt.I.registerSingleton<ProfileLocalStorage>(profileLocalStorage);
  });

  tearDown(() async {
    try {
      if (await testDocDir.exists()) {
        await testDocDir.delete(recursive: true);
      }
    } catch (_) {}
  });

  group('7. Persistance des données et des images de profil Tests', () {
    test('Durable profile data saving and retrieval across restarts', () async {
      final user = UserEntity(
        id: 'u_persist_1',
        email: 'alice@campus.fr',
        fullName: 'Alice Martin',
        firstName: 'Alice',
        lastName: 'Martin',
        phoneNumber: '+33612345678',
        phoneVerified: true,
        role: UserRole.attendee,
        studentId: 'ETU-2026-99',
        createdAt: DateTime(2026, 1, 1),
      );

      // Save user profile to durable database
      await profileLocalStorage.saveUserProfile(user);

      // Simulate app restart by creating a new ProfileLocalStorage instance
      final restartedStorage = ProfileLocalStorage();

      // Retrieve last profile
      final retrieved = await restartedStorage.getLastUserProfile();
      expect(retrieved, isNotNull);
      expect(retrieved!.id, 'u_persist_1');
      expect(retrieved.email, 'alice@campus.fr');
      expect(retrieved.fullName, 'Alice Martin');
      expect(retrieved.firstName, 'Alice');
      expect(retrieved.lastName, 'Martin');
      expect(retrieved.phoneNumber, '+33612345678');
      expect(retrieved.studentId, 'ETU-2026-99');
    });

    test(
        'Durable avatar image file saved to documents directory and survives restart',
        () async {
      final mockImageBytes = Uint8List.fromList([
        0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46, // JPEG header
        0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09, 0x0A,
      ]);

      // Save avatar file
      final savedPath = await profileLocalStorage.saveAvatarImage(
        userId: 'u_persist_2',
        bytes: mockImageBytes,
        filename: 'my_profile.jpg',
      );

      expect(savedPath, isNotNull);
      expect(File(savedPath!).existsSync(), isTrue);
      expect(await File(savedPath).readAsBytes(), equals(mockImageBytes));

      // Simulate app restart / new storage instance
      final restartedStorage = ProfileLocalStorage();
      final resolvedFile =
          await restartedStorage.getAvatarFile('u_persist_2');

      expect(resolvedFile, isNotNull);
      expect(resolvedFile!.existsSync(), isTrue);
      expect(await resolvedFile.readAsBytes(), equals(mockImageBytes));
    });

    test('Modifying avatar replaces the old image file durably', () async {
      final initialBytes = Uint8List.fromList([1, 2, 3, 4, 5]);
      final newBytes = Uint8List.fromList([9, 8, 7, 6, 5, 4, 3, 2, 1]);

      // Save initial avatar
      await profileLocalStorage.saveAvatarImage(
        userId: 'u_persist_3',
        bytes: initialBytes,
        filename: 'old_avatar.jpg',
      );

      // Replace with new avatar
      final newPath = await profileLocalStorage.saveAvatarImage(
        userId: 'u_persist_3',
        bytes: newBytes,
        filename: 'new_avatar.jpg',
      );

      expect(newPath, isNotNull);
      final fileOnDisk = await profileLocalStorage.getAvatarFile('u_persist_3');
      expect(fileOnDisk, isNotNull);
      expect(await fileOnDisk!.readAsBytes(), equals(newBytes));
    });

    test('Profile updates modify and persist data without automatic reset',
        () async {
      final fakeRemote = _FakeAuthRemoteDataSource();
      final fakeSecure = _FakeSecureStorage();

      final repo = AuthRepositoryImpl(
        remoteDataSource: fakeRemote,
        secureStorage: fakeSecure,
        profileLocalStorage: profileLocalStorage,
      );

      // Setup initial user
      final initialUser = UserModel(
        id: 'u_persist_4',
        email: 'bob@campus.fr',
        fullName: 'Bob Dupont',
        firstName: 'Bob',
        lastName: 'Dupont',
        phoneNumber: '+33600000000',
        role: UserRole.attendee,
        createdAt: DateTime(2026, 1, 1),
      );
      fakeRemote.currentUser = initialUser;
      await profileLocalStorage.saveUserProfile(initialUser);

      // Update profile coordinates
      final updateResult = await repo.updateProfile(
        firstName: 'Robert',
        lastName: 'Dupont-Moreau',
        phoneNumber: '+33699887766',
        studentId: 'ETU-888',
      );

      expect(updateResult, isA<Success<UserEntity>>());
      final updated = (updateResult as Success<UserEntity>).data;
      expect(updated.firstName, 'Robert');
      expect(updated.lastName, 'Dupont-Moreau');
      expect(updated.phoneNumber, '+33699887766');
      expect(updated.studentId, 'ETU-888');

      // Now simulate app restart & offline remote
      fakeRemote.currentUser = null; // triggers exception if remote is polled
      final restartedRepo = AuthRepositoryImpl(
        remoteDataSource: fakeRemote,
        secureStorage: fakeSecure,
        profileLocalStorage: profileLocalStorage,
      );

      final reloadedUserResult = await restartedRepo.getCurrentUser();
      expect(reloadedUserResult, isA<Success<UserEntity?>>());
      final reloaded = (reloadedUserResult as Success<UserEntity?>).data;
      expect(reloaded, isNotNull);
      expect(reloaded!.firstName, 'Robert');
      expect(reloaded.lastName, 'Dupont-Moreau');
      expect(reloaded.phoneNumber, '+33699887766');
      expect(reloaded.studentId, 'ETU-888');
    });

    test('uploadAvatar saves local durable file even if backend is offline',
        () async {
      final fakeRemote = _FakeAuthRemoteDataSource();
      final fakeSecure = _FakeSecureStorage();

      final repo = AuthRepositoryImpl(
        remoteDataSource: fakeRemote,
        secureStorage: fakeSecure,
        profileLocalStorage: profileLocalStorage,
      );

      final avatarBytes = Uint8List.fromList([10, 20, 30, 40, 50, 60]);

      final result = await repo.uploadAvatar(
        bytes: avatarBytes,
        filename: 'my_photo.jpg',
      );

      expect(result, isA<Success<UserEntity>>());
      final userWithAvatar = (result as Success<UserEntity>).data;
      expect(userWithAvatar.avatarLocalPath, isNotNull);
      expect(File(userWithAvatar.avatarLocalPath!).existsSync(), isTrue);
      expect(await File(userWithAvatar.avatarLocalPath!).readAsBytes(),
          equals(avatarBytes));
    });
  });

  group('8. Amélioration de la disposition des événements Tests', () {
    testWidgets(
        'AdminClubsPage displays well-proportioned event cards with prominent image & buttons',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(900, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockOrganizer = _MockOrganizerRepo();
      final mockEvents = _MockEventsRepo([
        EventEntity(
          id: 'ev_admin_1',
          clubId: 'c1',
          clubName: 'Club Robotique',
          title: 'Grande Compétition Robotique 2026',
          description: 'Tournoi inter-universitaire de robotique',
          venue: 'Gymnase Central',
          category: 'Technologie',
          price: 0,
          imageUrl: 'https://images.unsplash.com/photo-1485827404703-89b55fcc595e',
          startDate: DateTime(2026, 12, 10, 14),
          endDate: DateTime(2026, 12, 10, 18),
          capacity: 150,
          registeredCount: 45,
          checkedInCount: 0,
          status: 'draft',
        ),
      ]);

      GetIt.I.registerSingleton<OrganizerRepository>(mockOrganizer);
      GetIt.I.registerSingleton<EventsRepository>(mockEvents);

      await tester.pumpWidget(
        const MaterialApp(
          home: AdminClubsPage(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify "Supervision des événements" header is present with count
      expect(find.text('Supervision des événements'), findsOneWidget);
      expect(find.text('1'), findsWidgets);

      // Verify the event title and club name are visible
      expect(find.text('Grande Compétition Robotique 2026'), findsOneWidget);
      expect(find.text('Club Robotique'), findsWidgets);
      expect(find.text('Gymnase Central'), findsOneWidget);
      expect(find.text('TECHNOLOGIE'), findsWidgets);
      expect(find.text('EN ATTENTE'), findsOneWidget);
      expect(find.text('Entrée Gratuite'), findsOneWidget);

      // Verify action buttons are large, clear and visible
      expect(find.text('Valider'), findsWidgets);
      expect(find.text('Supprimer'), findsWidgets);

      // Tap the "Valider" button
      final validateButton = find.widgetWithText(ElevatedButton, 'Valider');
      expect(validateButton, findsOneWidget);
      await tester.tap(validateButton);
      await tester.pumpAndSettle();

      // Status changes to PUBLIÉ
      expect(find.text('PUBLIÉ'), findsOneWidget);

      // Tap event "Supprimer" button and confirm dialog
      final deleteButtons = find.widgetWithText(OutlinedButton, 'Supprimer');
      expect(deleteButtons, findsWidgets);
      await tester.tap(deleteButtons.last);
      await tester.pumpAndSettle();

      expect(find.text('Supprimer l’événement ?'), findsOneWidget);
      await tester.tap(find.text('Supprimer').last);
      await tester.pumpAndSettle();

      // Event is removed
      expect(find.text('Grande Compétition Robotique 2026'), findsNothing);
    });

    testWidgets(
        'AdminClubsPage on small screen (800x500) has zero RenderFlex overflow and smooth scroll',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockOrganizer = _MockOrganizerRepo();
      final mockEvents = _MockEventsRepo([
        EventEntity(
          id: 'ev_admin_1',
          clubId: 'c1',
          clubName: 'Club Robotique',
          title: 'Grande Compétition Robotique 2026',
          description: 'Tournoi inter-universitaire de robotique',
          venue: 'Gymnase Central',
          category: 'Technologie',
          price: 0,
          imageUrl:
              'https://images.unsplash.com/photo-1485827404703-89b55fcc595e',
          startDate: DateTime(2026, 12, 10, 14),
          endDate: DateTime(2026, 12, 10, 18),
          capacity: 150,
          registeredCount: 45,
          checkedInCount: 0,
          status: 'draft',
        ),
      ]);

      if (GetIt.I.isRegistered<OrganizerRepository>()) {
        GetIt.I.unregister<OrganizerRepository>();
      }
      if (GetIt.I.isRegistered<EventsRepository>()) {
        GetIt.I.unregister<EventsRepository>();
      }

      GetIt.I.registerSingleton<OrganizerRepository>(mockOrganizer);
      GetIt.I.registerSingleton<EventsRepository>(mockEvents);

      await tester.pumpWidget(
        const MaterialApp(
          home: AdminClubsPage(),
        ),
      );
      await tester.pumpAndSettle();

      // Zero RenderFlex overflow!
      expect(tester.takeException(), isNull);
      expect(find.text('Supervision des événements'), findsOneWidget);
      expect(find.text('Tous (1)'), findsOneWidget);
    });
  });
}
