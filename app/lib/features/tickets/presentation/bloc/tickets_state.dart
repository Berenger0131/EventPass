import 'package:equatable/equatable.dart';
import '../../domain/entities/ticket_entity.dart';

abstract class TicketsState extends Equatable {
  const TicketsState();

  @override
  List<Object?> get props => [];
}

class TicketsInitial extends TicketsState {
  const TicketsInitial();
}

class TicketsLoading extends TicketsState {
  const TicketsLoading();
}

class TicketsLoaded extends TicketsState {
  final List<TicketEntity> tickets;
  final String? filterStatus;

  const TicketsLoaded({required this.tickets, this.filterStatus});

  bool get isEmpty => tickets.isEmpty;

  @override
  List<Object?> get props => [tickets, filterStatus];
}

class TicketActionInProgress extends TicketsState {
  final String message;
  const TicketActionInProgress(this.message);

  @override
  List<Object?> get props => [message];
}

class TicketActionSuccess extends TicketsState {
  final String message;
  final TicketEntity? ticket;

  const TicketActionSuccess({required this.message, this.ticket});

  @override
  List<Object?> get props => [message, ticket];
}

class TicketsError extends TicketsState {
  final String message;

  const TicketsError(this.message);

  @override
  List<Object?> get props => [message];
}
