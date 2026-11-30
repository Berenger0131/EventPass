import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:event_pass/features/navigation/presentation/main_scaffold.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:event_pass/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:event_pass/features/auth/domain/entities/user_entity.dart';
import 'package:event_pass/features/auth/presentation/pages/login_page.dart';
import 'package:event_pass/features/auth/presentation/pages/register_page.dart';
import 'package:event_pass/features/events/domain/entities/event_entity.dart';
import 'package:event_pass/features/events/presentation/bloc/events_bloc.dart';
import 'package:event_pass/features/events/presentation/bloc/events_state.dart';
import 'package:event_pass/features/events/presentation/pages/events_feed_page.dart';

// Minimal mock/stub for AuthBloc
class _FakeAuthBloc extends Fake implements AuthBloc {
  final AuthState _state;
  _FakeAuthBloc(this._state);

  @override
  AuthState get state => _state;

  @override
  Stream<AuthState> get stream => Stream.value(_state);
}

// Minimal mock/stub for EventsBloc
class _FakeEventsBloc extends Fake implements EventsBloc {
  final EventsState _state;
  _FakeEventsBloc(this._state);

  @override
  EventsState get state => _state;

  @override
  Stream<EventsState> get stream => Stream.value(_state);

  @override
  void add(dynamic event) {}
}

void main() {
  group('EventPass Responsive Layout & No Phone Frame Tests', () {
    final testUser = UserEntity(
      id: 'u1',
      email: 'test@eventpass.app',
      fullName: 'Alice Martin',
      role: UserRole.attendee,
      createdAt: DateTime(2026, 1, 1),
    );

    testWidgets('PC 1920x1080 - MainScaffold uses Desktop Sidebar NavigationRail',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<AuthBloc>.value(
            value: _FakeAuthBloc(AuthAuthenticated(testUser)),
            child: const MainScaffold(
              location: '/events',
              child: Center(child: Text('Contenu Événements')),
            ),
          ),
        ),
      );

      // Desktop: NavigationRail must be present
      expect(find.byType(NavigationRail), findsOneWidget);
      // Desktop: Bottom NavigationBar must NOT be present
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('Contenu Événements'), findsOneWidget);
      expect(find.text('EVENT PASS'), findsOneWidget);
    });

    testWidgets('PC 1440x900 - LoginPage renders Desktop Two-Column Split Layout',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<AuthBloc>.value(
            value: _FakeAuthBloc(const AuthUnauthenticated()),
            child: const LoginPage(),
          ),
        ),
      );

      // Desktop Split Layout contains the left showcase panel text
      expect(find.textContaining('Vivez pleinement'), findsOneWidget);
      expect(find.text('Connexion'), findsOneWidget);
      expect(find.text('Se connecter'), findsOneWidget);
      expect(find.text('Continuer avec Google'), findsNothing);
    });

    testWidgets('PC 1366x768 - EventsFeedPage renders Multi-Column Responsive Grid',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final List<EventEntity> testEvents = [
        EventEntity(
          id: 'ev1',
          clubId: 'club1',
          clubName: 'Club Rock',
          title: 'Concert Campus Rock',
          description: 'Soirée concert live',
          venue: 'Amphi B',
          category: 'Concert',
          startDate: DateTime(2026, 12, 1, 20),
          endDate: DateTime(2026, 12, 1, 23),
          capacity: 200,
          registeredCount: 50,
          checkedInCount: 0,
          status: 'published',
        ),
        EventEntity(
          id: 'ev2',
          clubId: 'club2',
          clubName: 'Club Informatique',
          title: 'Hackathon IA & Web',
          description: '24h de hackathon intensif',
          venue: 'Hall Sciences',
          category: 'Formation',
          startDate: DateTime(2026, 12, 5, 9),
          endDate: DateTime(2026, 12, 6, 18),
          capacity: 100,
          registeredCount: 80,
          checkedInCount: 0,
          status: 'published',
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<EventsBloc>.value(
            value: _FakeEventsBloc(EventsLoaded(
              events: testEvents,
              selectedCategory: 'Tous',
            )),
            child: const EventsFeedPage(),
          ),
        ),
      );

      // Desktop: GridView is used instead of single column ListView
      expect(find.byType(GridView), findsOneWidget);
      expect(find.text('Concert Campus Rock'), findsOneWidget);
      expect(find.text('Hackathon IA & Web'), findsOneWidget);
    });

    testWidgets('Tablette 800x1280 - MainScaffold uses compact NavigationRail',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1280);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<AuthBloc>.value(
            value: _FakeAuthBloc(AuthAuthenticated(testUser)),
            child: const MainScaffold(
              location: '/events',
              child: Center(child: Text('Tablette Contenu')),
            ),
          ),
        ),
      );

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('Tablette Contenu'), findsOneWidget);
    });

    testWidgets('Mobile Android 390x844 - MainScaffold uses Bottom NavigationBar',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<AuthBloc>.value(
            value: _FakeAuthBloc(AuthAuthenticated(testUser)),
            child: const MainScaffold(
              location: '/events',
              child: Center(child: Text('Mobile Contenu')),
            ),
          ),
        ),
      );

      // Mobile: Bottom NavigationBar is used
      expect(find.byType(NavigationBar), findsOneWidget);
      // Mobile: NavigationRail is NOT used
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.text('Mobile Contenu'), findsOneWidget);
    });

    testWidgets('Mobile Android 390x844 - LoginPage renders Mobile Single Column without phone frame',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<AuthBloc>.value(
            value: _FakeAuthBloc(const AuthUnauthenticated()),
            child: const LoginPage(),
          ),
        ),
      );

      // Mobile view uses single column with top header and fields
      expect(find.text('Bienvenue sur Event Pass'), findsOneWidget);
      expect(find.text('Se connecter'), findsOneWidget);
      expect(find.text('Continuer avec Google'), findsNothing);

      // Artificial phone frame indicators must be absent!
      expect(find.text('Android 15'), findsNothing);
      expect(find.text('5G'), findsNothing);
    });

    testWidgets('Mobile Android 390x844 - RegisterPage matches image design with zero overflow',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<AuthBloc>.value(
            value: _FakeAuthBloc(const AuthUnauthenticated()),
            child: const RegisterPage(),
          ),
        ),
      );

      // Header verification
      expect(find.text('EVENT PASS'), findsOneWidget);
      expect(find.text('Inscription & Nouveau Pass'), findsOneWidget);

      // Body Titles
      expect(find.text('Créer votre compte'), findsOneWidget);
      expect(find.text('Renseignez vos véritables coordonnées personnelles'),
          findsOneWidget);

      // Section 1
      expect(find.text('1. Informations personnelles'), findsOneWidget);
      expect(find.text('Nom'), findsOneWidget);
      expect(find.text('Prénom'), findsOneWidget);
      expect(find.text('Adresse e-mail personnelle'), findsOneWidget);
      expect(find.text('Numéro de téléphone'), findsOneWidget);

      // Section 2
      expect(find.text('2. Sécurité & Mot de passe'), findsOneWidget);
      expect(find.text('Mot de passe personnel'), findsOneWidget);
      expect(find.text('Confirmer le mot de passe'), findsOneWidget);

      // Section 3
      expect(find.text('3. Espace & Rôle'), findsOneWidget);
      expect(find.text('Votre profil utilisateur'), findsOneWidget);
      expect(find.text('Participant (Étudiant / Public)'), findsOneWidget);
      expect(find.text('Numéro étudiant / Matricule (Optionnel)'),
          findsOneWidget);

      // Verify no RenderFlex overflow exceptions were thrown
      expect(tester.takeException(), isNull);
    });
  });
}
