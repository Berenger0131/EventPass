import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:event_pass/features/navigation/presentation/main_scaffold.dart';
import 'package:event_pass/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:event_pass/features/auth/domain/entities/user_entity.dart';
import 'package:event_pass/features/admin/presentation/pages/admin_clubs_page.dart';
import 'package:event_pass/features/organizer/domain/entities/organizer_entities.dart';
import 'package:event_pass/features/organizer/domain/repositories/organizer_repository.dart';
import 'package:event_pass/core/utils/result.dart';
import 'package:get_it/get_it.dart';

class _MockAuthBloc extends Fake implements AuthBloc {
  final AuthState _state;
  final List<AuthEvent> dispatchedEvents = [];

  _MockAuthBloc(this._state);

  @override
  AuthState get state => _state;

  @override
  Stream<AuthState> get stream => Stream.value(_state);

  @override
  void add(AuthEvent event) {
    dispatchedEvents.add(event);
  }
}

class _MockOrganizerRepository extends Fake implements OrganizerRepository {
  List<ClubEntity> clubs = [
    const ClubEntity(
      id: 'c1',
      name: 'Club Musique',
      description: 'Groupe musical étudiant',
      category: 'arts',
      ownerId: 'u1',
      isVerified: false,
    ),
    const ClubEntity(
      id: 'c2',
      name: 'Club Sport Campus',
      description: 'Activités sportives',
      category: 'sports',
      ownerId: 'u2',
      isVerified: true,
    ),
  ];

  @override
  Future<Result<List<ClubEntity>>> getClubs() async {
    return Success(clubs);
  }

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

  @override
  Future<Result<ClubEntity>> createClub({
    required String name,
    required String description,
    required String category,
    String? logoUrl,
  }) async {
    final newClub = ClubEntity(
      id: 'c3',
      name: name,
      description: description,
      category: category,
      ownerId: 'admin1',
      isVerified: true,
    );
    clubs.add(newClub);
    return Success(newClub);
  }
}

void main() {
  setUp(() {
    GetIt.I.reset();
  });

  group('MainScaffold Navigation & Logout Icon Tests', () {
    testWidgets('Logout icon is the last item in bottom NavigationBar for Admin',
        (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final adminUser = UserEntity(
        id: 'a1',
        email: 'admin@eventpass.app',
        fullName: 'Admin Campus',
        role: UserRole.admin,
        createdAt: DateTime(2026, 1, 1),
      );

      final authBloc = _MockAuthBloc(AuthAuthenticated(adminUser));

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<AuthBloc>.value(
            value: authBloc,
            child: const MainScaffold(
              location: '/events',
              child: Scaffold(body: Text('Page Events')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(navBar.destinations.length, 4); // Événements, Clubs & Événements, Profil, Déconnexion
      final lastDest = navBar.destinations.last as NavigationDestination;
      expect(lastDest.icon, isA<Icon>());
      final lastIcon = lastDest.icon as Icon;
      expect(lastIcon.icon, Icons.logout_rounded);
      expect(lastDest.label, 'Déconnexion');

      // Tapping logout should open confirmation dialog
      await tester.tap(find.text('Déconnexion'));
      await tester.pumpAndSettle();

      expect(find.text('Êtes-vous sûr de vouloir vous déconnecter d\'Event Pass ?'),
          findsOneWidget);
    });

    testWidgets('Logout icon is the last item in bottom NavigationBar for Attendee',
        (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final attendeeUser = UserEntity(
        id: 'u1',
        email: 'user@eventpass.app',
        fullName: 'Étudiant Test',
        role: UserRole.attendee,
        createdAt: DateTime(2026, 1, 1),
      );

      final authBloc = _MockAuthBloc(AuthAuthenticated(attendeeUser));

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<AuthBloc>.value(
            value: authBloc,
            child: const MainScaffold(
              location: '/events',
              child: Scaffold(body: Text('Page Events')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(navBar.destinations.length, 4); // Événements, Mes Billets, Profil, Déconnexion
      final lastDest = navBar.destinations.last as NavigationDestination;
      expect(lastDest.label, 'Déconnexion');
    });
  });

  group('AdminClubsPage Interactive Buttons Tests', () {
    testWidgets('Displays clubs, validates club with button and deletes club',
        (tester) async {
      tester.view.physicalSize = const Size(900, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockRepo = _MockOrganizerRepository();
      GetIt.I.registerSingleton<OrganizerRepository>(mockRepo);

      await tester.pumpWidget(
        const MaterialApp(
          home: AdminClubsPage(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify the compact supervision controls are rendered
      expect(find.text('Tous (2)'), findsOneWidget);
      expect(find.text('Supervision des clubs (2)'), findsOneWidget);

      // Verify clubs are rendered
      expect(find.text('Club Musique'), findsOneWidget);
      expect(find.text('Club Sport Campus'), findsOneWidget);

      // Validate the unverified club with the "Valider le club" button
      expect(find.text('Valider le club'), findsOneWidget);
      await tester.tap(find.text('Valider le club'));
      await tester.pumpAndSettle();

      // After validation, it should say "VALIDÉ" and there is NO "Révoquer" button (only modern Supprimer button)
      expect(find.text('VALIDÉ'), findsNWidgets(2));
      expect(find.text('Révoquer'), findsNothing);

      // Test modern delete button
      final deleteButtons = find.widgetWithText(OutlinedButton, 'Supprimer');
      expect(deleteButtons, findsNWidgets(2));
      await tester.tap(deleteButtons.first);
      await tester.pumpAndSettle();

      // Confirm dialog appears
      expect(find.text('Supprimer le club ?'), findsOneWidget);
      await tester.tap(find.text('Supprimer').last);
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();

      // One club remaining
      expect(find.byType(Card), findsNWidgets(1));
    });
  });
}
