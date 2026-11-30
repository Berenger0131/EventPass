import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:event_pass/features/auth/presentation/pages/login_page.dart';
import 'package:event_pass/features/auth/presentation/widgets/phone_input_field.dart';
import 'package:event_pass/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:event_pass/features/events/presentation/widgets/payment_options_modal.dart';
import 'package:event_pass/features/events/domain/entities/event_entity.dart';

class _MockAuthBloc extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  _MockAuthBloc() : super(const AuthUnauthenticated()) {
    on<AuthLoginRequested>((event, emit) {
      lastLoginEvent = event;
    });
  }

  AuthLoginRequested? lastLoginEvent;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final testEvent = EventEntity(
    id: 'ev-test-123',
    clubId: 'club-1',
    clubName: 'Club Informatique',
    title: 'Gala Annuel du Campus',
    description: 'Grande soirée festive',
    venue: 'Grand Amphithéâtre A',
    category: 'culture',
    startDate: DateTime(2026, 12, 15, 20, 0),
    endDate: DateTime(2026, 12, 16, 2, 0),
    capacity: 200,
    registeredCount: 50,
    checkedInCount: 10,
    status: 'published',
    price: 5000,
  );

  group('Modern Country Selector & Phone Input Tests', () {
    testWidgets('Displays flag and dial code with interactive picker modal',
        (WidgetTester tester) async {
      CountryDialCode selected = supportedCountries.first; // Burkina Faso +226
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return PhoneInputField(
                  controller: controller,
                  selectedCountry: selected,
                  onCountryChanged: (c) => setState(() => selected = c),
                );
              },
            ),
          ),
        ),
      );

      // Verify Burkina Faso is default
      expect(find.text('🇧🇫'), findsOneWidget);
      expect(find.text('+226'), findsOneWidget);

      // Open country picker
      await tester.tap(find.text('+226'));
      await tester.pumpAndSettle();

      // Verify modal opened with header and search
      expect(find.text('Sélectionnez votre pays'), findsOneWidget);
      expect(find.text('Tous'), findsOneWidget);
      expect(find.text('Populaires ⭐'), findsOneWidget);
      expect(find.text('Afrique de l\'Ouest'), findsOneWidget);

      // Search for Côte d'Ivoire
      await tester.enterText(find.byType(TextField).first, 'Ivoire');
      await tester.pumpAndSettle();

      expect(find.text('Côte d\'Ivoire'), findsOneWidget);
      expect(find.text('+225'), findsOneWidget);

      // Tap Côte d'Ivoire
      await tester.tap(find.text('Côte d\'Ivoire'));
      await tester.pumpAndSettle();

      // Selected country is now Côte d'Ivoire
      expect(selected.dialCode, '+225');
      expect(find.text('🇨🇮'), findsOneWidget);
      expect(find.text('+225'), findsOneWidget);
    });

    testWidgets('Quick selector chips allow instant 1-tap country change',
        (WidgetTester tester) async {
      CountryDialCode selected = supportedCountries.first;
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return PhoneInputField(
                  controller: controller,
                  selectedCountry: selected,
                  onCountryChanged: (c) => setState(() => selected = c),
                );
              },
            ),
          ),
        ),
      );

      // Open picker
      await tester.tap(find.text('+226'));
      await tester.pumpAndSettle();

      // Quick access row contains France (+33) or Senegal (+221)
      expect(find.text('Accès rapide :'), findsOneWidget);
      final senegalQuickTap = find.text('+221');
      expect(senegalQuickTap, findsWidgets);

      await tester.tap(senegalQuickTap.first);
      await tester.pumpAndSettle();

      expect(selected.dialCode, '+221');
      expect(find.text('🇸🇳'), findsOneWidget);
    });
  });

  group('Modern LoginPage Country Selector & Phone Mode Tests', () {
    testWidgets('LoginPage switches between E-mail and Téléphone mode',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockAuth = _MockAuthBloc();

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<AuthBloc>.value(
            value: mockAuth,
            child: const LoginPage(),
          ),
        ),
      );

      // Initial mode is E-mail
      expect(find.text('E-mail'), findsWidgets);
      expect(find.text('Téléphone'), findsWidgets);
      expect(find.text('Adresse e-mail personnelle'), findsOneWidget);

      // Switch to Téléphone mode
      await tester.tap(find.text('Téléphone').first);
      await tester.pumpAndSettle();

      // Phone mode shows country selector (+226) and phone input
      expect(find.text('🇧🇫'), findsOneWidget);
      expect(find.text('+226'), findsOneWidget);
      expect(find.text('Numéro de téléphone'), findsOneWidget);

      // Switch back to E-mail mode
      await tester.tap(find.text('E-mail').first);
      await tester.pumpAndSettle();
      expect(find.text('Adresse e-mail personnelle'), findsOneWidget);
    });

    testWidgets('LoginPage submits with selected country code and phone number',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockAuth = _MockAuthBloc();

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<AuthBloc>.value(
            value: mockAuth,
            child: const LoginPage(),
          ),
        ),
      );

      // Switch to Téléphone mode
      await tester.tap(find.text('Téléphone').first);
      await tester.pumpAndSettle();

      // Enter phone number (8 digits for Burkina Faso)
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Numéro de téléphone'),
        '70123456',
      );

      // Enter password
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Mot de passe personnel'),
        'Secret123!',
      );

      // Tap submit
      await tester.tap(find.text('Se connecter').first);
      await tester.pumpAndSettle();

      // Verified: submitted with +22670123456
      expect(mockAuth.lastLoginEvent, isNotNull);
      expect(mockAuth.lastLoginEvent!.email, '+22670123456');
      expect(mockAuth.lastLoginEvent!.password, 'Secret123!');
    });
  });

  group('Modern Payment Options Modal Tests', () {
    testWidgets('Renders all modern payment options and categories',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(600, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      String? confirmedMethod;
      String? confirmedRef;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () {
                  PaymentOptionsModal.show(
                    ctx,
                    event: testEvent,
                    onConfirmed: (m, r) {
                      confirmedMethod = m;
                      confirmedRef = r;
                    },
                  );
                },
                child: const Text('Open Payment'),
              ),
            ),
          ),
        ),
      );

      // Open payment modal
      await tester.tap(find.text('Open Payment'));
      await tester.pumpAndSettle();

      // Check Header & Price
      expect(find.text('Moyens de paiement'), findsOneWidget);
      expect(find.text('5 000 FCFA'), findsOneWidget);

      // Check Category Chips
      expect(find.text('Tous'), findsOneWidget);
      expect(find.text('Mobile Money'), findsOneWidget);
      expect(find.text('Cartes & Banques'), findsOneWidget);
      expect(find.text('Wallets'), findsOneWidget);
      expect(find.text('Sur place'), findsOneWidget);

      // Check Mobile Money Providers
      expect(find.text('Wave'), findsOneWidget);
      expect(find.text('Orange Money'), findsOneWidget);
      expect(find.text('MTN MoMo'), findsOneWidget);
      expect(find.text('Moov Money'), findsOneWidget);

      // Select Orange Money
      await tester.tap(find.text('Orange Money'));
      await tester.pumpAndSettle();

      expect(find.text('Numéro de compte Orange Money'), findsOneWidget);

      // Filter by 'Wallets'
      await tester.tap(find.text('Wallets'));
      await tester.pumpAndSettle();

      expect(find.text('Apple Pay'), findsOneWidget);
      expect(find.text('Google Pay'), findsOneWidget);
      expect(find.text('Wave'), findsNothing);

      // Filter by 'Sur place'
      await tester.tap(find.text('Sur place'));
      await tester.pumpAndSettle();

      expect(find.text('Guichet Campus'), findsOneWidget);
      expect(find.text('Sans carte'), findsOneWidget);

      // Confirm with Guichet Campus
      await tester.tap(find.text('Guichet Campus'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Confirmer la réservation au guichet'));
      await tester.pumpAndSettle();

      expect(confirmedMethod, 'campus_desk');
      expect(confirmedRef, 'CAMPUS-DESK-PENDING');
    });

    testWidgets('Wave payment submits phone number with dial code',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(600, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      String? confirmedMethod;
      String? confirmedRef;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () {
                  PaymentOptionsModal.show(
                    ctx,
                    event: testEvent,
                    initialPhone: '70112233',
                    onConfirmed: (m, r) {
                      confirmedMethod = m;
                      confirmedRef = r;
                    },
                  );
                },
                child: const Text('Pay Wave'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Pay Wave'));
      await tester.pumpAndSettle();

      // Wave is selected by default
      expect(find.text('Wave'), findsOneWidget);

      // Tap Pay button
      await tester.tap(find.text('Payer 5 000 FCFA via Wave'));
      await tester.pumpAndSettle();

      expect(confirmedMethod, 'wave');
      expect(confirmedRef, '+22670112233');
    });
  });
}
