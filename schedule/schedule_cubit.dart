import 'dart:async';

import 'package:data/data.dart';
import 'package:entity/addresses/training_address.dart';
import 'package:entity/training.dart';
import 'package:entity/user/user.dart';
import 'package:entity/values/training_title.dart';
import 'package:entity/values/training_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:error_handler/error_handler.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/trainings_filters_state.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/trainings_filters_state_mapper.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/schedule_state.dart';

class ScheduleCubit extends Cubit<ScheduleState> {
  ScheduleCubit(
    this._userSource,
    this._trainingsSource,
    this._trainingsFiltersSource,
    this._trainingTitlesSource,
    this._trainingTypesSource,
    this._trainingAddressesSource,
    this._trainingCourtsSource,
    this._trainersSource,
    this._trainingsFiltersStateMapper,
    this._internetConnectionSource,
    this._errorHandler,
  ) : super(ScheduleLoading(cityId: _userSource.getCityId())) {
    _trainingsChangesSubscription = _trainingsSource.onChanged.listen(_onTrainingChanged);
    _trainingsInsertionsSubscription = _trainingsSource.onInserted.listen(_onTrainingInserted);
    _trainingsDeletionsSubscription = _trainingsSource.onDeleted.listen(_onTrainingDeleted);
  }

  StreamSubscription<Training>? _trainingsChangesSubscription;
  StreamSubscription<Training>? _trainingsInsertionsSubscription;
  StreamSubscription<Training>? _trainingsDeletionsSubscription;

  final UserSource _userSource;
  final TrainingsSource _trainingsSource;
  final TrainingTitlesSource _trainingTitlesSource;
  final TrainingTypesSource _trainingTypesSource;
  final TrainingAddressesSource _trainingAddressesSource;
  final TrainingCourtsSource _trainingCourtsSource;
  final TrainersSource _trainersSource;
  final TrainingsFiltersSource _trainingsFiltersSource;
  final TrainingsFiltersStateMapper _trainingsFiltersStateMapper;
  final InternetConnectionSource _internetConnectionSource;
  final ErrorHandler _errorHandler;

  void refresh({Completer? completer}) async {
    try {
      final cachedTrainings = await _trainingsSource.getTrainingsForUser();
      if (state is! ScheduleLoaded) {
        if (cachedTrainings.isNotEmpty) {
          final savedFilterState = await _getInitialFiltersState(cachedTrainings);
          cachedTrainings.sort((a, b) => a.dateTime.compareTo(b.dateTime));
          emit(
            ScheduleLoaded(
              trainings: cachedTrainings,
              filter: savedFilterState ?? const TrainingsFiltersLoading(),
              hasTrainingsChanges: true,
              cityId: state.cityId,
            ),
          );
        }
      }
      final isConnected = await _internetConnectionSource.isConnected();
      final trainings = await _trainingsSource.getTrainingsForUser(invalidate: isConnected);
      final currentState = state;
      final savedFilterState =
          currentState is ScheduleLoaded ? currentState.filter : await _getInitialFiltersState(trainings);
      trainings.sort((a, b) => a.dateTime.compareTo(b.dateTime));
      emit(
        ScheduleLoaded(
          trainings: trainings,
          filter: savedFilterState ?? const TrainingsFiltersLoading(),
          hasTrainingsChanges: true,
          cityId: state.cityId,
        ),
      );
    } catch (e, st) {
      if (state is! ScheduleLoaded) {
        emit(ScheduleLoadingFailure(cityId: state.cityId));
      }
      _errorHandler.handle(e, st);
    } finally {
      completer?.complete();
    }
  }

  void applyFilter(TrainingsFiltersState filter) {
    final prevState = state;
    if (prevState is! ScheduleLoaded) return;
    emit(prevState.copyWith(filter: filter));
  }

  void resetIfNecessary() async {
    final prevState = state;
    if (prevState is ScheduleLoading) return;
    final cityId = _userSource.getCityId();
    if (prevState is ScheduleLoadingFailure) {
      emit(ScheduleLoading(cityId: cityId));
      refresh();
      return;
    }
    if (prevState is! ScheduleLoaded) return;
    try {
      final cityId = _userSource.getCityId();
      if (prevState.cityId != cityId) {
        emit(ScheduleLoading(cityId: cityId));
        refresh();
      }
    } catch (e, st) {
      _errorHandler.handle(e, st);
    }
  }

  Future<TrainingsFiltersLoaded?> _getInitialFiltersState(List<Training> trainings) async {
    final isConnected = await _internetConnectionSource.isConnected();
    _refreshCourts(isConnected: isConnected);
    final data = await Future.wait(
      [
        _trainingTitlesSource.getTitles(invalidate: isConnected),
        _trainingTypesSource.getTypes(invalidate: isConnected),
        _trainingAddressesSource.getAddresses(invalidate: isConnected),
        _trainersSource.getTrainers(invalidate: isConnected),
      ],
    );
    final titles = data[0] as List<TrainingTitle>;
    final types = data[1] as List<TrainingType>;
    final addresses = data[2] as List<TrainingAddress>;
    final trainers = data[3] as List<User>;
    return state is! ScheduleLoaded
        ? _trainingsFiltersStateMapper.fromSavedState(
            _trainingsFiltersSource.getFilters(),
            trainings,
            titles,
            types,
            addresses,
            trainers,
          )
        : null;
  }

  /// To refresh courts for manage training screen
  /// Bad code, but fast fix
  Future<void> _refreshCourts({required bool isConnected}) async {
    final user = await _userSource.getUser();
    if (user.isAdmin || user.isMainAdmin) {
      _trainingCourtsSource.getCourts(invalidate: isConnected);
    }
  }

  void _onTrainingChanged(Training training) {
    final prevState = state;
    if (prevState is! ScheduleLoaded) return;
    final trainings = prevState.trainings.toList();
    final indexOfTraining = trainings.indexWhere((e) => e.id == training.id);
    if (indexOfTraining == -1) return;
    trainings[indexOfTraining] = training;
    _emitNewTrainings(prevState, trainings);
  }

  void _onTrainingInserted(Training training) {
    final prevState = state;
    if (prevState is! ScheduleLoaded) return;
    final trainings = prevState.trainings.toList();
    if (trainings.any((e) => e.id == training.id)) return;
    final nowDate = DateUtils.dateOnly(DateTime.now());
    if (training.dateTime.isBefore(nowDate) || training.dateTime.isAfter(nowDate)) return;
    bool inserted = false;
    for (int i = 0; i < trainings.length; i++) {
      if (trainings[i].dateTime.isAfter(training.dateTime)) {
        trainings.insert(i, training);
        inserted = true;
        break;
      }
    }
    if (!inserted) trainings.add(training);
    _emitNewTrainings(prevState, trainings);
  }

  void _onTrainingDeleted(Training training) {
    final prevState = state;
    if (prevState is! ScheduleLoaded) return;
    final trainings = prevState.trainings.toList();
    trainings.removeWhere((e) => e.id == training.id);
    _emitNewTrainings(prevState, trainings);
  }

  void _emitNewTrainings(ScheduleLoaded state, List<Training> trainings) {
    final newState = state.copyWith(
      trainings: trainings,
      hasTrainingsChanges: true,
    );
    emit(newState);
    emit(newState.copyWith(hasTrainingsChanges: false));
  }

  @override
  Future<void> close() {
    _trainingsSource.invalidate();
    _trainingsChangesSubscription?.cancel();
    _trainingsInsertionsSubscription?.cancel();
    _trainingsDeletionsSubscription?.cancel();
    return super.close();
  }
}
