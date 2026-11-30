import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import 'core/network/api_client.dart';
import 'core/storage/profile_local_storage.dart';
import 'core/storage/secure_storage.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/get_current_user_usecase.dart';
import 'features/auth/domain/usecases/login_usecase.dart';
import 'features/auth/domain/usecases/logout_usecase.dart';
import 'features/auth/domain/usecases/register_usecase.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

// Events
import 'features/events/data/datasources/events_local_datasource.dart';
import 'features/events/data/datasources/events_remote_datasource.dart';
import 'features/events/data/repositories/events_repository_impl.dart';
import 'features/events/domain/repositories/events_repository.dart';
import 'features/events/domain/usecases/create_event_usecase.dart';
import 'features/events/domain/usecases/get_event_by_id_usecase.dart';
import 'features/events/domain/usecases/get_events_usecase.dart';
import 'features/events/domain/usecases/update_event_usecase.dart';
import 'features/events/presentation/bloc/events_bloc.dart';

// Tickets
import 'features/tickets/data/datasources/tickets_remote_datasource.dart';
import 'features/tickets/data/repositories/tickets_repository_impl.dart';
import 'features/tickets/domain/repositories/tickets_repository.dart';
import 'features/tickets/domain/usecases/tickets_usecases.dart';
import 'features/tickets/presentation/bloc/tickets_bloc.dart';

// CheckIn
import 'features/checkin/data/datasources/checkin_local_datasource.dart';
import 'features/checkin/data/datasources/checkin_remote_datasource.dart';
import 'features/checkin/data/repositories/checkin_repository_impl.dart';
import 'features/checkin/domain/repositories/checkin_repository.dart';
import 'features/checkin/domain/usecases/checkin_usecases.dart';
import 'features/checkin/presentation/bloc/checkin_bloc.dart';

// Organizer
import 'features/organizer/data/datasources/organizer_remote_datasource.dart';
import 'features/organizer/data/repositories/organizer_repository_impl.dart';
import 'features/organizer/domain/repositories/organizer_repository.dart';

/// Global service-locator instance.
final getIt = GetIt.instance;

/// Registers every dependency in the correct order.
Future<void> setupLocator() async {
  // --------------------------------------------------------------------------
  // Core – Storage
  // --------------------------------------------------------------------------
  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    ),
  );

  getIt.registerLazySingleton<SecureStorage>(
    () => SecureStorage(getIt<FlutterSecureStorage>()),
  );

  getIt.registerLazySingleton<ProfileLocalStorage>(
    () => ProfileLocalStorage(),
  );

  getIt.registerLazySingleton<ThemeController>(
    () => ThemeController(),
  );

  // --------------------------------------------------------------------------
  // Core – Network
  // --------------------------------------------------------------------------
  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(
      secureStorage: getIt<SecureStorage>(),
      onLogout: () {
        try {
          getIt<AuthBloc>().add(const AuthLogoutRequested());
        } catch (_) {}
      },
    ),
  );

  // --------------------------------------------------------------------------
  // Auth
  // --------------------------------------------------------------------------
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      apiClient: getIt<ApiClient>(),
      secureStorage: getIt<SecureStorage>(),
    ),
  );

  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: getIt<AuthRemoteDataSource>(),
      secureStorage: getIt<SecureStorage>(),
      profileLocalStorage: getIt<ProfileLocalStorage>(),
    ),
  );

  getIt.registerLazySingleton<LoginUseCase>(
      () => LoginUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton<RegisterUseCase>(
      () => RegisterUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton<LogoutUseCase>(
      () => LogoutUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton<GetCurrentUserUseCase>(
      () => GetCurrentUserUseCase(getIt<AuthRepository>()));

  getIt.registerLazySingleton<AuthBloc>(
    () => AuthBloc(
      loginUseCase: getIt<LoginUseCase>(),
      registerUseCase: getIt<RegisterUseCase>(),
      logoutUseCase: getIt<LogoutUseCase>(),
      getCurrentUserUseCase: getIt<GetCurrentUserUseCase>(),
      authRepository: getIt<AuthRepository>(),
    ),
  );

  // --------------------------------------------------------------------------
  // Events
  // --------------------------------------------------------------------------
  getIt.registerLazySingleton<EventsLocalDataSource>(
      () => EventsLocalDataSourceImpl());
  getIt.registerLazySingleton<EventsRemoteDataSource>(
    () => EventsRemoteDataSourceImpl(apiClient: getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<EventsRepository>(
    () => EventsRepositoryImpl(
      remoteDataSource: getIt<EventsRemoteDataSource>(),
      localDataSource: getIt<EventsLocalDataSource>(),
    ),
  );
  getIt.registerLazySingleton<GetEventsUseCase>(
      () => GetEventsUseCase(getIt<EventsRepository>()));
  getIt.registerLazySingleton<GetEventByIdUseCase>(
      () => GetEventByIdUseCase(getIt<EventsRepository>()));
  getIt.registerLazySingleton<CreateEventUseCase>(
      () => CreateEventUseCase(getIt<EventsRepository>()));
  getIt.registerLazySingleton<UpdateEventUseCase>(
      () => UpdateEventUseCase(getIt<EventsRepository>()));

  getIt.registerFactory<EventsBloc>(
    () => EventsBloc(getEventsUseCase: getIt<GetEventsUseCase>()),
  );

  // --------------------------------------------------------------------------
  // Tickets
  // --------------------------------------------------------------------------
  getIt.registerLazySingleton<TicketsRemoteDataSource>(
    () => TicketsRemoteDataSourceImpl(apiClient: getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<TicketsRepository>(
    () => TicketsRepositoryImpl(
        remoteDataSource: getIt<TicketsRemoteDataSource>()),
  );
  getIt.registerLazySingleton<GetMyTicketsUseCase>(
      () => GetMyTicketsUseCase(getIt<TicketsRepository>()));
  getIt.registerLazySingleton<GetTicketByIdUseCase>(
      () => GetTicketByIdUseCase(getIt<TicketsRepository>()));
  getIt.registerLazySingleton<BookTicketUseCase>(
      () => BookTicketUseCase(getIt<TicketsRepository>()));
  getIt.registerLazySingleton<CancelTicketUseCase>(
      () => CancelTicketUseCase(getIt<TicketsRepository>()));
  getIt.registerLazySingleton<JoinWaitlistUseCase>(
      () => JoinWaitlistUseCase(getIt<TicketsRepository>()));

  getIt.registerFactory<TicketsBloc>(
    () => TicketsBloc(
      getMyTicketsUseCase: getIt<GetMyTicketsUseCase>(),
      bookTicketUseCase: getIt<BookTicketUseCase>(),
      cancelTicketUseCase: getIt<CancelTicketUseCase>(),
      joinWaitlistUseCase: getIt<JoinWaitlistUseCase>(),
    ),
  );

  // --------------------------------------------------------------------------
  // CheckIn & Outbox
  // --------------------------------------------------------------------------
  getIt.registerLazySingleton<CheckInLocalDataSource>(
      () => CheckInLocalDataSourceImpl());
  getIt.registerLazySingleton<CheckInRemoteDataSource>(
    () => CheckInRemoteDataSourceImpl(apiClient: getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<CheckInRepository>(
    () => CheckInRepositoryImpl(
      remoteDataSource: getIt<CheckInRemoteDataSource>(),
      localDataSource: getIt<CheckInLocalDataSource>(),
    ),
  );
  getIt.registerLazySingleton<VerifyCheckInUseCase>(
      () => VerifyCheckInUseCase(getIt<CheckInRepository>()));
  getIt.registerLazySingleton<SyncOutboxUseCase>(
      () => SyncOutboxUseCase(getIt<CheckInRepository>()));
  getIt.registerLazySingleton<GetPendingOutboxUseCase>(
      () => GetPendingOutboxUseCase(getIt<CheckInRepository>()));
  getIt.registerLazySingleton<ClearSyncedOutboxUseCase>(
      () => ClearSyncedOutboxUseCase(getIt<CheckInRepository>()));

  getIt.registerFactory<CheckInBloc>(
    () => CheckInBloc(
      verifyCheckInUseCase: getIt<VerifyCheckInUseCase>(),
      syncOutboxUseCase: getIt<SyncOutboxUseCase>(),
      getPendingOutboxUseCase: getIt<GetPendingOutboxUseCase>(),
      clearSyncedOutboxUseCase: getIt<ClearSyncedOutboxUseCase>(),
    ),
  );

  // --------------------------------------------------------------------------
  // Organizer & Admin
  // --------------------------------------------------------------------------
  getIt.registerLazySingleton<OrganizerRemoteDataSource>(
    () => OrganizerRemoteDataSourceImpl(apiClient: getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<OrganizerRepository>(
    () => OrganizerRepositoryImpl(
        remoteDataSource: getIt<OrganizerRemoteDataSource>()),
  );
}
