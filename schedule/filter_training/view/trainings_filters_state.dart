import 'package:entity/addresses/training_address.dart';
import 'package:entity/training.dart';
import 'package:entity/training_level.dart';
import 'package:entity/user/user.dart';
import 'package:entity/values/training_title.dart';
import 'package:entity/values/training_type.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:ufavolley/presentation/extensions/time_of_day_extensions.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/filter_parameter.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/trainings_filters_cubit.dart';

abstract class TrainingsFiltersState extends Equatable {
  const TrainingsFiltersState();

  @override
  List<Object?> get props => [];
}

class TrainingsFiltersLoading extends TrainingsFiltersState {
  const TrainingsFiltersLoading();
}

class TrainingsFiltersLoaded extends TrainingsFiltersState {
  const TrainingsFiltersLoaded({
    required this.addresses,
    required this.types,
    required this.titles,
    required this.trainers,
    required this.levels,
    required this.startTime,
    required this.endTime,
    required this.isLastSyncStateHasAnyFilters,
    required this.prevStateHasFilters,
  });

  final List<FilterParameter<TrainingAddress>> addresses;
  final List<FilterParameter<TrainingType>> types;
  final List<FilterParameter<TrainingTitle>> titles;
  final List<FilterParameter<User>> trainers;
  final List<FilterParameter<TrainingLevel>> levels;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final bool isLastSyncStateHasAnyFilters;
  final bool prevStateHasFilters;

  TrainingsFiltersLoaded copyWith({
    List<FilterParameter<TrainingAddress>>? addresses,
    List<FilterParameter<TrainingType>>? types,
    List<FilterParameter<TrainingTitle>>? titles,
    List<FilterParameter<User>>? trainers,
    List<FilterParameter<TrainingLevel>>? levels,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    bool? isLastSyncStateHasAnyFilters,
    bool? prevStateHasFilters,
  }) {
    return TrainingsFiltersLoaded(
      addresses: addresses ?? this.addresses,
      types: types ?? this.types,
      titles: titles ?? this.titles,
      trainers: trainers ?? this.trainers,
      levels: levels ?? this.levels,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isLastSyncStateHasAnyFilters: isLastSyncStateHasAnyFilters ?? this.isLastSyncStateHasAnyFilters,
      prevStateHasFilters: prevStateHasFilters ?? this.prevStateHasFilters,
    );
  }

  int get selectedFiltersCount =>
      addresses.where((e) => e.isSelected).length +
      types.where((e) => e.isSelected).length +
      titles.where((e) => e.isSelected).length +
      trainers.where((e) => e.isSelected).length +
      levels.where((e) => e.isSelected).length +
      (startTime != TrainingsFiltersCubit.minTime ? 1 : 0) +
      (endTime != TrainingsFiltersCubit.maxTime ? 1 : 0);

  bool get isAnyFilterSelected =>
      isAnyTypeSelected ||
      isAnyTitleSelected ||
      isAnyAddressSelected ||
      isAnyTrainerSelected ||
      isAnyLevelSelected ||
      isAnyTimeSelected;

  bool get isAnyTypeSelected => types.any((v) => v.isSelected);

  bool get isAnyTitleSelected => titles.any((v) => v.isSelected);

  bool get isAnyAddressSelected => addresses.any((v) => v.isSelected);

  bool get isAnyTrainerSelected => trainers.any((v) => v.isSelected);

  bool get isAnyLevelSelected => levels.any((v) => v.isSelected);

  bool get isAnyTimeSelected => startTime != TrainingsFiltersCubit.minTime || endTime != TrainingsFiltersCubit.maxTime;

  List<Training> apply(List<Training> trainings) {
    final filtered = trainings.toList();
    if (!isAnyFilterSelected) return filtered;
    if (isAnyTypeSelected) {
      final deselectedTypes = types.where((v) => !v.isSelected).map((e) => e.parameter).toList();
      filtered.removeWhere((training) => deselectedTypes.any((type) => training.type.id == type.id));
    }
    if (isAnyTitleSelected) {
      final deselectedTitles = titles.where((v) => !v.isSelected).map((e) => e.parameter).toList();
      filtered.removeWhere((training) => deselectedTitles.any((title) => training.title.id == title.id));
    }
    if (isAnyAddressSelected) {
      final deselectedAddresses = addresses.where((v) => !v.isSelected).map((e) => e.parameter).toList();
      filtered.removeWhere((training) => deselectedAddresses.any((address) => training.address.id == address.id));
    }
    if (isAnyTrainerSelected) {
      final selectedTrainers = trainers.where((v) => v.isSelected).map((e) => e.parameter).toList();
      filtered.removeWhere(
        (training) => selectedTrainers.every(
          (trainer) => !training.trainers.any((e) => e.id == trainer.id),
        ),
      );
    }
    if (isAnyLevelSelected) {
      final selectedLevels = levels.where((v) => v.isSelected).map((e) => e.parameter).toList();
      filtered.removeWhere(
        (training) => selectedLevels.every(
          (level) => !training.levels.any((e) => e.id == level.id),
        ),
      );
    }
    if (isAnyTimeSelected) {
      filtered.removeWhere(
        (training) {
          final timeOfDay = TimeOfDay.fromDateTime(training.dateTime);
          return timeOfDay.minutes < startTime.minutes;
        },
      );
    }
    return filtered;
  }

  TrainingsFiltersLoaded clear() {
    return TrainingsFiltersLoaded(
      addresses: addresses.map((e) => e.copyWith(isSelected: false)).toList(),
      types: types.map((e) => e.copyWith(isSelected: false)).toList(),
      titles: titles.map((e) => e.copyWith(isSelected: false)).toList(),
      trainers: trainers.map((e) => e.copyWith(isSelected: false)).toList(),
      levels: levels.map((e) => e.copyWith(isSelected: false)).toList(),
      startTime: TrainingsFiltersCubit.minTime,
      endTime: TrainingsFiltersCubit.maxTime,
      isLastSyncStateHasAnyFilters: false,
      prevStateHasFilters: false,
    );
  }

  @override
  List<Object?> get props => super.props
    ..addAll([
      addresses,
      types,
      titles,
      trainers,
      levels,
      startTime,
      endTime,
      isLastSyncStateHasAnyFilters,
      prevStateHasFilters,
    ]);
}

class TrainingsFiltersLoadingFailure extends TrainingsFiltersState {
  const TrainingsFiltersLoadingFailure();
}
