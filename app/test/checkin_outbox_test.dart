import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:event_pass/core/utils/result.dart';
import 'package:event_pass/features/checkin/domain/entities/checkin_entities.dart';
import 'package:event_pass/features/checkin/domain/usecases/checkin_usecases.dart';
import 'package:event_pass/features/checkin/presentation/bloc/checkin_bloc.dart';
import 'package:event_pass/features/checkin/presentation/bloc/checkin_event.dart';
import 'package:event_pass/features/checkin/presentation/bloc/checkin_state.dart';

class MockVerifyCheckInUseCase extends Mock implements VerifyCheckInUseCase {}

class MockSyncOutboxUseCase extends Mock implements SyncOutboxUseCase {}

class MockGetPendingOutboxUseCase extends Mock
    implements GetPendingOutboxUseCase {}

class MockClearSyncedOutboxUseCase extends Mock
    implements ClearSyncedOutboxUseCase {}

void main() {
  late MockVerifyCheckInUseCase mockVerifyCheckInUseCase;
  late MockSyncOutboxUseCase mockSyncOutboxUseCase;
  late MockGetPendingOutboxUseCase mockGetPendingOutboxUseCase;
  late MockClearSyncedOutboxUseCase mockClearSyncedOutboxUseCase;
  late CheckInBloc checkInBloc;

  final tScan = CheckInScanEntity(
    id: 'scan-1',
    qrPayload: 'dGVzdA==',
    ticketNumber: 'EP-12345678',
    eventId: 'ev-1',
    attendeeId: 'user-1',
    deviceTimestamp: DateTime(2026, 11, 24, 18, 0),
    isSynced: false,
  );

  setUp(() {
    mockVerifyCheckInUseCase = MockVerifyCheckInUseCase();
    mockSyncOutboxUseCase = MockSyncOutboxUseCase();
    mockGetPendingOutboxUseCase = MockGetPendingOutboxUseCase();
    mockClearSyncedOutboxUseCase = MockClearSyncedOutboxUseCase();

    when(() => mockGetPendingOutboxUseCase()).thenAnswer((_) async => []);

    checkInBloc = CheckInBloc(
      verifyCheckInUseCase: mockVerifyCheckInUseCase,
      syncOutboxUseCase: mockSyncOutboxUseCase,
      getPendingOutboxUseCase: mockGetPendingOutboxUseCase,
      clearSyncedOutboxUseCase: mockClearSyncedOutboxUseCase,
    );
  });

  tearDown(() {
    checkInBloc.close();
  });

  group('CheckInBloc & Outbox Pattern Tests', () {
    test('initial state has pendingOutboxCount: 0', () {
      expect(checkInBloc.state.pendingOutboxCount, equals(0));
      expect(checkInBloc.state.isOfflineMode, equals(false));
    });

    blocTest<CheckInBloc, CheckInState>(
      'toggles offline mode correctly',
      build: () {
        when(() => mockGetPendingOutboxUseCase())
            .thenAnswer((_) async => [tScan]);
        return checkInBloc;
      },
      act: (bloc) => bloc.add(const CheckInOfflineModeToggled(true)),
      expect: () => [
        const CheckInReady(isOfflineMode: true, pendingOutboxCount: 1),
      ],
    );

    blocTest<CheckInBloc, CheckInState>(
      'validates scan successfully in online mode',
      build: () {
        when(() => mockVerifyCheckInUseCase(
                qrPayload: 'valid-qr', forceOffline: false))
            .thenAnswer((_) async => const Success(CheckInResultEntity(
                  isValid: true,
                  message: 'Entrée validée',
                  ticketNumber: 'EP-12345678',
                  isOffline: false,
                  status: 'success',
                )));
        return checkInBloc;
      },
      act: (bloc) => bloc.add(const CheckInScanSubmitted('valid-qr')),
      expect: () => [
        const CheckInProcessing(isOfflineMode: false, pendingOutboxCount: 0),
        const CheckInScanSuccess(
          result: CheckInResultEntity(
            isValid: true,
            message: 'Entrée validée',
            ticketNumber: 'EP-12345678',
            isOffline: false,
            status: 'success',
          ),
          isOfflineMode: false,
          pendingOutboxCount: 0,
        ),
      ],
    );

    blocTest<CheckInBloc, CheckInState>(
      'queues scan in offline outbox when offline mode is active',
      build: () {
        when(() => mockVerifyCheckInUseCase(
                qrPayload: 'offline-qr', forceOffline: true))
            .thenAnswer((_) async => const Success(CheckInResultEntity(
                  isValid: true,
                  message: 'Sauvegardé hors-ligne',
                  ticketNumber: 'EP-12345678',
                  isOffline: true,
                  status: 'success',
                )));
        when(() => mockGetPendingOutboxUseCase())
            .thenAnswer((_) async => [tScan]);
        return checkInBloc;
      },
      act: (bloc) async {
        bloc.add(const CheckInOfflineModeToggled(true));
        bloc.add(const CheckInScanSubmitted('offline-qr'));
      },
      expect: () => [
        const CheckInReady(isOfflineMode: true, pendingOutboxCount: 1),
        const CheckInProcessing(isOfflineMode: true, pendingOutboxCount: 1),
        const CheckInScanSuccess(
          result: CheckInResultEntity(
            isValid: true,
            message: 'Sauvegardé hors-ligne',
            ticketNumber: 'EP-12345678',
            isOffline: true,
            status: 'success',
          ),
          isOfflineMode: true,
          pendingOutboxCount: 1,
        ),
      ],
    );

    blocTest<CheckInBloc, CheckInState>(
      'synchronizes outbox scans when requested',
      build: () {
        when(() => mockSyncOutboxUseCase())
            .thenAnswer((_) async => const Success(1));
        when(() => mockGetPendingOutboxUseCase()).thenAnswer((_) async => [
              tScan.copyWith(isSynced: true),
            ]);
        return checkInBloc;
      },
      act: (bloc) => bloc.add(const CheckInOutboxSyncRequested()),
      expect: () => [
        const CheckInSyncing(isOfflineMode: false, pendingOutboxCount: 0),
        CheckInSyncCompleted(
          syncedCount: 1,
          outbox: [tScan.copyWith(isSynced: true)],
          isOfflineMode: false,
          pendingOutboxCount: 0,
        ),
      ],
    );
  });
}
