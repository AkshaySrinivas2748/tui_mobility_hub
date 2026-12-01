import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/destination_city.dart';
import '../../domain/usecases/get_destination_cities.dart';

enum DestinationsStatus { initial, loading, loaded, empty, error }

class DestinationsState {
  const DestinationsState({
    this.status = DestinationsStatus.initial,
    this.cities = const [],
    this.selectedCity,
    this.errorMessage,
  });

  final DestinationsStatus status;
  final List<DestinationCity> cities;
  final DestinationCity? selectedCity;
  final String? errorMessage;

  DestinationsState copyWith({
    DestinationsStatus? status,
    List<DestinationCity>? cities,
    DestinationCity? selectedCity,
    bool clearSelectedCity = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DestinationsState(
      status: status ?? this.status,
      cities: cities ?? this.cities,
      selectedCity: clearSelectedCity
          ? null
          : (selectedCity ?? this.selectedCity),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class DestinationsCubit extends Cubit<DestinationsState> {
  DestinationsCubit(this._getDestinationCities)
    : super(const DestinationsState());

  final GetDestinationCities _getDestinationCities;

  Future<void> loadCities() async {
    emit(state.copyWith(status: DestinationsStatus.loading, clearError: true));
    final result = await _getDestinationCities();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: DestinationsStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (cities) {
        if (cities.isEmpty) {
          emit(
            state.copyWith(status: DestinationsStatus.empty, cities: const []),
          );
          return;
        }

        final stillValidSelection =
            state.selectedCity != null &&
            cities.any((c) => c.name == state.selectedCity!.name);

        emit(
          state.copyWith(
            status: DestinationsStatus.loaded,
            cities: cities,
            selectedCity: stillValidSelection ? state.selectedCity : null,
            clearSelectedCity: !stillValidSelection,
          ),
        );
      },
    );
  }

  void selectDestination(DestinationCity? city) {
    if (city == null) {
      emit(state.copyWith(clearSelectedCity: true));
      return;
    }
    emit(state.copyWith(selectedCity: city));
  }

  void clearSelection() {
    emit(state.copyWith(clearSelectedCity: true));
  }
}
