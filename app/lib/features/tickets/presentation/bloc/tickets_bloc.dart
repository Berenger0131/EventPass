import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/result.dart';
import '../../domain/usecases/tickets_usecases.dart';
import 'tickets_event.dart';
import 'tickets_state.dart';

class TicketsBloc extends Bloc<TicketsEvent, TicketsState> {
  final GetMyTicketsUseCase _getMyTicketsUseCase;
  final BookTicketUseCase _bookTicketUseCase;
  final CancelTicketUseCase _cancelTicketUseCase;
  final JoinWaitlistUseCase _joinWaitlistUseCase;

  String? _lastStatus;

  TicketsBloc({
    required GetMyTicketsUseCase getMyTicketsUseCase,
    required BookTicketUseCase bookTicketUseCase,
    required CancelTicketUseCase cancelTicketUseCase,
    required JoinWaitlistUseCase joinWaitlistUseCase,
  })  : _getMyTicketsUseCase = getMyTicketsUseCase,
        _bookTicketUseCase = bookTicketUseCase,
        _cancelTicketUseCase = cancelTicketUseCase,
        _joinWaitlistUseCase = joinWaitlistUseCase,
        super(const TicketsInitial()) {
    on<TicketsFetchRequested>(_onFetchRequested);
    on<TicketBookRequested>(_onBookRequested);
    on<TicketCancelRequested>(_onCancelRequested);
    on<TicketJoinWaitlistRequested>(_onJoinWaitlistRequested);
  }

  Future<void> _onFetchRequested(
    TicketsFetchRequested event,
    Emitter<TicketsState> emit,
  ) async {
    if (!event.isRefresh) {
      emit(const TicketsLoading());
    }
    _lastStatus = event.status;

    final result = await _getMyTicketsUseCase(status: event.status);
    switch (result) {
      case Success(:final data):
        emit(TicketsLoaded(tickets: data, filterStatus: event.status));
      case Failure(:final message):
        emit(TicketsError(message));
    }
  }

  Future<void> _onBookRequested(
    TicketBookRequested event,
    Emitter<TicketsState> emit,
  ) async {
    emit(
        const TicketActionInProgress('Réservation de votre place en cours...'));
    final result = await _bookTicketUseCase(event.eventId,
        paymentMethod: event.paymentMethod,
        paymentReference: event.paymentReference);
    switch (result) {
      case Success(:final data):
        emit(TicketActionSuccess(
          message: 'Billet réservé avec succès !',
          ticket: data,
        ));
        add(TicketsFetchRequested(status: _lastStatus, isRefresh: true));
      case Failure(:final message):
        emit(TicketsError(message));
    }
  }

  Future<void> _onCancelRequested(
    TicketCancelRequested event,
    Emitter<TicketsState> emit,
  ) async {
    emit(const TicketActionInProgress('Annulation de votre billet...'));
    final result = await _cancelTicketUseCase(event.ticketId);
    switch (result) {
      case Success():
        emit(const TicketActionSuccess(
            message: 'Votre réservation a été annulée.'));
        add(TicketsFetchRequested(status: _lastStatus, isRefresh: true));
      case Failure(:final message):
        emit(TicketsError(message));
    }
  }

  Future<void> _onJoinWaitlistRequested(
    TicketJoinWaitlistRequested event,
    Emitter<TicketsState> emit,
  ) async {
    emit(const TicketActionInProgress('Inscription sur la file d\'attente...'));
    final result = await _joinWaitlistUseCase(event.eventId);
    switch (result) {
      case Success():
        emit(const TicketActionSuccess(
          message:
              'Vous êtes inscrit sur la file d\'attente ! Vous serez automatiquement promu en cas de désistement.',
        ));
      case Failure(:final message):
        emit(TicketsError(message));
    }
  }
}
