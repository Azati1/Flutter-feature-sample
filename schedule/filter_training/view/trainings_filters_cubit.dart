import 'package:data/data.dart';
import 'package:entity/addresses/training_address.dart';
import 'package:entity/training.dart';
import 'package:entity/training_level.dart';
import 'package:entity/user/user.dart';
import 'package:entity/values/training_title.dart';
import 'package:entity/values/training_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/trainings_filters_state.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/trainings_filters_state_mapper.dart';

class TrainingsFiltersCubit extends Cubit<TrainingsFiltersState> {
  TrainingsFiltersCubit(
    this._trainingTitlesSource,
    this._trainingTypesSource,
    this._trainingAddressesSource,
    this._trainersSource,
    this._trainingsFiltersSource,
    this._achievementsSource,
    this._trainingsFiltersStateMapper,
  ) : super(const TrainingsFiltersLoading());

  static const minTime = TimeOfDay(hour: 7, minute: 0);
  static const maxTime = TimeOfDay(hour: 21, minute: 0);

  final TrainingTitlesSource _trainingTitlesSource;
  final TrainingTypesSource _trainingTypesSource;
  final TrainingAddressesSource _trainingAddressesSource;
  final TrainersSource _trainersSource;
  final TrainingsFiltersSource _trainingsFiltersSource;
  final AchievementsSource _achievementsSource;
  final TrainingsFiltersStateMapper _trainingsFiltersStateMapper;

  void sync(TrainingsFiltersState filter, List<Training> trainings) async {
    final titles = await _trainingTitlesSource.getTitles();
    final types = await _trainingTypesSource.getTypes();
    final addresses = await _trainingAddressesSource.getAddresses();
    final trainers = await _trainersSource.getTrainers();

    emit(
      _trainingsFiltersStateMapper.fromState(
        filter,
        trainings,
        titles,
        types,
        addresses,
        trainers,
      ),
    );
  }

  void setTitleIsSelected(TrainingTitle title, bool isSelected) {
    final prevState = state;
    if (prevState is! TrainingsFiltersLoaded) return;
    final titles = prevState.titles.toList();
    final index = titles.indexWhere((e) => e.parameter.id == title.id);
    if (index == -1) return;
    titles[index] = titles[index].copyWith(isSelected: isSelected);
    final newState = prevState.copyWith(titles: titles);
    emit(newState);
    _checkAndEmitIsPrevStateHasFilters(prevState, newState);
  }

  void setTypeIsSelected(TrainingType type, bool isSelected) {
    final prevState = state;
    if (prevState is! TrainingsFiltersLoaded) return;
    final types = prevState.types.toList();
    final index = types.indexWhere((e) => e.parameter.id == type.id);
    if (index == -1) return;
    types[index] = types[index].copyWith(isSelected: isSelected);
    final newState = prevState.copyWith(types: types);
    emit(newState);
    _checkAndEmitIsPrevStateHasFilters(prevState, newState);
  }

  void setAddressIsSelected(TrainingAddress address, bool isSelected) {
    final prevState = state;
    if (prevState is! TrainingsFiltersLoaded) return;
    final addresses = prevState.addresses.toList();
    final index = addresses.indexWhere((e) => e.parameter.id == address.id);
    if (index == -1) return;
    addresses[index] = addresses[index].copyWith(isSelected: isSelected);
    final newState = prevState.copyWith(addresses: addresses);
    emit(newState);
    _checkAndEmitIsPrevStateHasFilters(prevState, newState);
  }

  void setTrainerIsSelected(User trainer, bool isSelected) {
    final prevState = state;
    if (prevState is! TrainingsFiltersLoaded) return;
    final trainers = prevState.trainers.toList();
    final index = trainers.indexWhere((e) => e.parameter.id == trainer.id);
    if (index == -1) return;
    trainers[index] = trainers[index].copyWith(isSelected: isSelected);
    final newState = prevState.copyWith(trainers: trainers);
    emit(newState);
    _checkAndEmitIsPrevStateHasFilters(prevState, newState);
  }

  void setLevelIsSelected(TrainingLevel level, bool isSelected) {
    final prevState = state;
    if (prevState is! TrainingsFiltersLoaded) return;
    final levels = prevState.levels.toList();
    final index = levels.indexWhere((e) => e.parameter.id == level.id);
    if (index == -1) return;
    levels[index] = levels[index].copyWith(isSelected: isSelected);
    final newState = prevState.copyWith(levels: levels);
    emit(newState);
    _checkAndEmitIsPrevStateHasFilters(prevState, newState);
  }

  void setTimeOfDay(RangeValues values) {
    final prevState = state;
    if (prevState is! TrainingsFiltersLoaded) return;
    final newState = prevState.copyWith(
      startTime: TimeOfDay(hour: values.start ~/ 60, minute: values.start.toInt() % 60),
      endTime: TimeOfDay(hour: values.end ~/ 60, minute: values.end.toInt() % 60),
    );
    emit(newState);
    _checkAndEmitIsPrevStateHasFilters(prevState, newState);
  }

  void _checkAndEmitIsPrevStateHasFilters(
    TrainingsFiltersLoaded prevState,
    TrainingsFiltersLoaded state,
  ) {
    emit(
      state.copyWith(
        prevStateHasFilters:
            prevState.isAnyFilterSelected && !state.isAnyFilterSelected && state.isLastSyncStateHasAnyFilters,
      ),
    );
  }

  void clear() {
    final prevState = state;
    if (prevState is! TrainingsFiltersLoaded) return;
    _trainingsFiltersSource.clean();
    emit(prevState.clear());
  }

  void confirm() {
    final prevState = state;
    if (prevState is! TrainingsFiltersLoaded) return;
    final filters = _trainingsFiltersStateMapper.toFilters(prevState);
    filters.forEach((e) => _trainingsFiltersSource.addFilter(e));
    _achievementsSource.giveAchievement(achievementId: 'eMds1cr4hFrhRs6Qkb6A');
  }
}
