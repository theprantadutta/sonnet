part of 'home_bloc.dart';

/// Base class for home events.
abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load home data.
class HomeLoadRequested extends HomeEvent {
  const HomeLoadRequested();
}

/// Event to refresh home data.
class HomeRefreshRequested extends HomeEvent {
  const HomeRefreshRequested();
}
