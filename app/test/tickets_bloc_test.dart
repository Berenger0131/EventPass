import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:event_pass/core/utils/result.dart';
import 'package:event_pass/features/tickets/domain/entities/ticket_entity.dart';
import 'package:event_pass/features/tickets/domain/usecases/tickets_usecases.dart';
import 'package:event_pass/features/tickets/presentation/bloc/tickets_bloc.dart';
import 'package:event_pass/features/tickets/presentation/bloc/tickets_event.dart';
import 'package:event_pass/features/tickets/presentation/bloc/tickets_state.dart';

class MockGetMyTicketsUseCase extends Mock implements GetMyTicketsUseCase {}

class MockBookTicketUseCase extends Mock implements BookTicketUseCase {}

class MockCancelTicketUseCase extends Mock implements CancelTicketUseCase {}

class MockJoinWaitlistUseCase extends Mock implements JoinWaitlistUseCase {}

void main() {
  late MockGetMyTicketsUseCase mockGetMyTicketsUseCase;
  late MockBookTicketUseCase mockBookTicketUseCase;
  late MockCancelTicketUseCase mockCancelTicketUseCase;
  late MockJoinWaitlistUseCase mockJoinWaitlistUseCase;
  late TicketsBloc ticketsBloc;

  final tTicket = TicketEntity(
    id: 'ticket-1',
    ticketNumber: 'EP-ABC12345',
    eventId: 'ev-1',
    eventTitle: 'Hackathon 2026',
    eventStartDate: DateTime(2026, 12, 1, 9, 0),
    eventVenue: 'Amphi Turing',
    userId: 'user-1',
    status: TicketStatusEnum.issued,
    qrPayload: 'eyJ0ZXN0IjoidmFsaWQifQ==',
    signature: 'a1b2c3d4e5f6',
    createdAt: DateTime(2026, 11, 20),
  );

  setUp(() {
    mockGetMyTicketsUseCase = MockGetMyTicketsUseCase();
    mockBookTicketUseCase = MockBookTicketUseCase();
    mockCancelTicketUseCase = MockCancelTicketUseCase();
    mockJoinWaitlistUseCase = MockJoinWaitlistUseCase();

    ticketsBloc = TicketsBloc(
      getMyTicketsUseCase: mockGetMyTicketsUseCase,
      bookTicketUseCase: mockBookTicketUseCase,
      cancelTicketUseCase: mockCancelTicketUseCase,
      joinWaitlistUseCase: mockJoinWaitlistUseCase,
    );
  });

  tearDown(() {
    ticketsBloc.close();
  });

  group('TicketsBloc Tests', () {
    test('initial state should be TicketsInitial', () {
      expect(ticketsBloc.state, equals(const TicketsInitial()));
    });

    blocTest<TicketsBloc, TicketsState>(
      'emits [TicketsLoading, TicketsLoaded] when fetching my tickets succeeds',
      build: () {
        when(() => mockGetMyTicketsUseCase(status: any(named: 'status')))
            .thenAnswer((_) async => Success([tTicket]));
        return ticketsBloc;
      },
      act: (bloc) => bloc.add(const TicketsFetchRequested()),
      expect: () => [
        const TicketsLoading(),
        TicketsLoaded(tickets: [tTicket]),
      ],
    );

    blocTest<TicketsBloc, TicketsState>(
      'emits [TicketActionInProgress, TicketActionSuccess] when booking ticket succeeds',
      build: () {
        when(() => mockBookTicketUseCase('ev-1'))
            .thenAnswer((_) async => Success(tTicket));
        when(() => mockGetMyTicketsUseCase(status: any(named: 'status')))
            .thenAnswer((_) async => Success([tTicket]));
        return ticketsBloc;
      },
      act: (bloc) => bloc.add(const TicketBookRequested('ev-1')),
      expect: () => [
        const TicketActionInProgress('Réservation de votre place en cours...'),
        TicketActionSuccess(
            message: 'Billet réservé avec succès !', ticket: tTicket),
        TicketsLoaded(tickets: [tTicket]),
      ],
    );

    blocTest<TicketsBloc, TicketsState>(
      'emits [TicketActionInProgress, TicketActionSuccess] when joining waitlist succeeds',
      build: () {
        when(() => mockJoinWaitlistUseCase('ev-1'))
            .thenAnswer((_) async => const Success(null));
        return ticketsBloc;
      },
      act: (bloc) => bloc.add(const TicketJoinWaitlistRequested('ev-1')),
      expect: () => [
        const TicketActionInProgress('Inscription sur la file d\'attente...'),
        const TicketActionSuccess(
          message:
              'Vous êtes inscrit sur la file d\'attente ! Vous serez automatiquement promu en cas de désistement.',
        ),
      ],
    );

    blocTest<TicketsBloc, TicketsState>(
      'emits [TicketActionInProgress, TicketActionSuccess] when cancelling ticket succeeds',
      build: () {
        when(() => mockCancelTicketUseCase('ticket-1'))
            .thenAnswer((_) async => const Success(null));
        when(() => mockGetMyTicketsUseCase(status: any(named: 'status')))
            .thenAnswer((_) async => const Success([]));
        return ticketsBloc;
      },
      act: (bloc) => bloc.add(const TicketCancelRequested('ticket-1')),
      expect: () => [
        const TicketActionInProgress('Annulation de votre billet...'),
        const TicketActionSuccess(message: 'Votre réservation a été annulée.'),
        const TicketsLoaded(tickets: []),
      ],
    );
  });
}
