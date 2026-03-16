import 'package:entity/training.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/trainings_filters_state.dart';

abstract class ScheduleState extends Equatable {
  const ScheduleState({required this.cityId});

  final String cityId;

  ScheduleState copyWith({
    String? cityId,
  });

  @override
  List<Object?> get props => [
        cityId,
      ];
}

class ScheduleLoading extends ScheduleState {
  const ScheduleLoading({required super.cityId});

  @override
  ScheduleLoading copyWith({String? cityId}) {
    return ScheduleLoading(cityId: cityId ?? this.cityId);
  }
}

class ScheduleLoaded extends ScheduleState {
  const ScheduleLoaded({
    required this.trainings,
    required this.filter,
    required this.hasTrainingsChanges,
    required super.cityId,
  });

  final List<Training> trainings;
  final TrainingsFiltersState filter;
  final bool hasTrainingsChanges;

  @override
  ScheduleLoaded copyWith({
    List<Training>? trainings,
    TrainingsFiltersState? filter,
    bool? hasTrainingsChanges,
    String? cityId,
  }) {
    return ScheduleLoaded(
      trainings: trainings ?? this.trainings,
      filter: filter ?? this.filter,
      hasTrainingsChanges: hasTrainingsChanges ?? this.hasTrainingsChanges,
      cityId: cityId ?? this.cityId,
    );
  }

  Map<DateTime, List<Training>> get filteredTrainings {
    final filter = this.filter;

    if (filter is! TrainingsFiltersLoaded) return _groupByDates(this.trainings);
    if (!filter.isAnyFilterSelected) return _groupByDates(this.trainings);

    final trainingsOnDates = _groupByDates(filter.apply(this.trainings));

    final trainings = <DateTime, List<Training>>{};
    for (final entry in trainingsOnDates.entries) {
      trainings[entry.key] = entry.value.toList();
    }

    trainings.removeWhere((key, value) => value.isEmpty);
    return trainings;
  }

  Map<DateTime, List<Training>> _groupByDates(List<Training> trainings) {
    if (trainings.isEmpty) return {};

    final trainingsOnDates = <DateTime, List<Training>>{};

    for (final training in trainings) {
      final date = DateUtils.dateOnly(training.dateTime);
      if (trainingsOnDates[date] == null) {
        trainingsOnDates[date] = <Training>[];
      }
      trainingsOnDates[date]?.add(training);
    }

    final firstDateTime = trainingsOnDates.entries.first.key;
    trainingsOnDates.removeWhere((key, value) => key.isAfter(firstDateTime.add(const Duration(days: 6))));

    return trainingsOnDates;
  }

  @override
  List<Object?> get props => [
        trainings,
        filter,
        hasTrainingsChanges,
      ];
}

class ScheduleLoadingFailure extends ScheduleState {
  const ScheduleLoadingFailure({required super.cityId});

  @override
  ScheduleLoadingFailure copyWith({String? cityId}) {
    return ScheduleLoadingFailure(cityId: cityId ?? this.cityId);
  }
}
