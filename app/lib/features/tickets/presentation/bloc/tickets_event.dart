import 'package:equatable/equatable.dart';

abstract class TicketsEvent extends Equatable {
  const TicketsEvent();

  @override
  List<Object?> get props => [];
}

class TicketsFetchRequested extends TicketsEvent {
  final String? status;
  final bool isRefresh;

  const TicketsFetchRequested({this.status, this.isRefresh = false});

  @override
  List<Object?> get props => [status, isRefresh];
}

class TicketBookRequested extends TicketsEvent {
  final String eventId;
  final String? paymentMethod;
  final String? paymentReference;

  const TicketBookRequested(
    this.eventId, {
    this.paymentMethod,
    this.paymentReference,
  });

  @override
  List<Object?> get props => [eventId, paymentMethod, paymentReference];
}

class TicketCancelRequested extends TicketsEvent {
  final String ticketId;

  const TicketCancelRequested(this.ticketId);

  @override
  List<Object?> get props => [ticketId];
}

class TicketJoinWaitlistRequested extends TicketsEvent {
  final String eventId;

  const TicketJoinWaitlistRequested(this.eventId);

  @override
  List<Object?> get props => [eventId];
}
