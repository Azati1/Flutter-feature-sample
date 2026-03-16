import 'package:collection/collection.dart';
import 'package:entity/addresses/training_address.dart';
import 'package:entity/filters/filter.dart';
import 'package:entity/filters/include_filter.dart';
import 'package:entity/filters/time_of_day_value_filter.dart';
import 'package:entity/training.dart';
import 'package:entity/training_level.dart';
import 'package:entity/user/user.dart';
import 'package:entity/values/training_title.dart';
import 'package:entity/values/training_type.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/filter_parameter.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/trainings_filters_cubit.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/trainings_filters_state.dart';

class TrainingsFiltersStateMapper {
  const TrainingsFiltersStateMapper();

  TrainingsFiltersLoaded? fromSavedState(
    List<Filter> filters,
    List<Training> trainings,
    List<TrainingTitle> titles,
    List<TrainingType> types,
    List<TrainingAddress> addresses,
    List<User> trainers,
  ) {
    final titlesFilter = filters.firstWhereOrNull((e) => e.name == 'titles');
    final typesFilter = filters.firstWhereOrNull((e) => e.name == 'types');
    final addressesFilter = filters.firstWhereOrNull((e) => e.name == 'addresses');
    final trainersFilter = filters.firstWhereOrNull((e) => e.name == 'trainers');
    final levelsFilter = filters.firstWhereOrNull((e) => e.name == 'levels');
    final startTimeFilter = filters.firstWhereOrNull((e) => e.name == 'start_time');
    final endTimeFilter = filters.firstWhereOrNull((e) => e.name == 'end_time');

    if (titlesFilter == null &&
        typesFilter == null &&
        addressesFilter == null &&
        trainersFilter == null &&
        levelsFilter == null &&
        startTimeFilter == null &&
        endTimeFilter == null) return null;

    final titlesFilters = titles.mapToFilterParameters().syncFilteredLists2(
          titlesFilter is IncludeFilter ? titlesFilter.values : null,
          (a, b) => a.id == b,
        );
    final typesFilters = types.mapToFilterParameters().syncFilteredLists2(
          typesFilter is IncludeFilter ? typesFilter.values : null,
          (a, b) => a.id == b,
        );
    final addressesFilters = addresses.mapToFilterParameters().syncFilteredLists2(
          addressesFilter is IncludeFilter ? addressesFilter.values : null,
          (a, b) => a.id == b,
        );
    final trainersFilters = trainers.mapToFilterParameters().syncFilteredLists2(
          trainersFilter is IncludeFilter ? trainersFilter.values : null,
          (a, b) => a.id == b,
        );
    final levels = [
      TrainingLevel.lite,
      TrainingLevel.litePlus,
      TrainingLevel.litePro,
      TrainingLevel.medium,
      TrainingLevel.hard,
    ].mapToFilterParameters().syncFilteredLists2(
          levelsFilter is IncludeFilter ? levelsFilter.values : null,
          (a, b) => a.id == b,
        );

    return TrainingsFiltersLoaded(
      titles: titlesFilters
          .map((e) => e.copyWith(isAvailable: trainings.any((training) => training.title.id == e.parameter.id)))
          .toList(),
      types: typesFilters
          .map((e) => e.copyWith(isAvailable: trainings.any((training) => training.type.id == e.parameter.id)))
          .toList(),
      addresses: addressesFilters
          .map((e) => e.copyWith(isAvailable: trainings.any((training) => training.address.id == e.parameter.id)))
          .toList(),
      trainers: trainersFilters
          .map(
            (e) => e.copyWith(
              isAvailable: trainings.any(
                (training) => training.trainers.any((trainer) => trainer.id == e.parameter.id),
              ),
            ),
          )
          .toList(),
      levels: levels
          .map(
            (e) => e.copyWith(
              isAvailable: trainings.any(
                (training) => training.levels.any((level) => level.id == e.parameter.id),
              ),
            ),
          )
          .toList(),
      startTime: startTimeFilter is TimeOfDayValueFilter ? startTimeFilter.value : TrainingsFiltersCubit.minTime,
      endTime: endTimeFilter is TimeOfDayValueFilter ? endTimeFilter.value : TrainingsFiltersCubit.maxTime,
      isLastSyncStateHasAnyFilters: false,
      prevStateHasFilters: false,
    );
  }

  TrainingsFiltersLoaded fromState(
    TrainingsFiltersState? filter,
    List<Training> trainings,
    List<TrainingTitle> titles,
    List<TrainingType> types,
    List<TrainingAddress> addresses,
    List<User> trainers,
  ) {
    final prevLoadedState = filter is TrainingsFiltersLoaded ? filter : null;

    final prevTitles = prevLoadedState?.titles.toList();
    final prevTypes = prevLoadedState?.types.toList();
    final prevAddresses = prevLoadedState?.addresses.toList();
    final prevTrainers = prevLoadedState?.trainers.toList();
    final prevLevels = prevLoadedState?.levels.toList();

    final titlesFilters = titles.mapToFilterParameters().syncFilteredLists(
          prevTitles,
          (a, b) => a.id == b.id,
        );
    final typesFilters = types.mapToFilterParameters().syncFilteredLists(
          prevTypes,
          (a, b) => a.id == b.id,
        );
    final addressesFilters = addresses.mapToFilterParameters().syncFilteredLists(
          prevAddresses,
          (a, b) => a.id == b.id,
        );
    final trainersFilters = trainers.mapToFilterParameters().syncFilteredLists(
          prevTrainers,
          (a, b) => a.id == b.id,
        );
    final levels = [
      TrainingLevel.lite,
      TrainingLevel.litePlus,
      TrainingLevel.litePro,
      TrainingLevel.medium,
      TrainingLevel.hard,
    ].mapToFilterParameters().syncFilteredLists(
          prevLevels,
          (a, b) => a.id == b.id,
        );

    return TrainingsFiltersLoaded(
      titles: titlesFilters
          .map((e) => e.copyWith(isAvailable: trainings.any((training) => training.title.id == e.parameter.id)))
          .toList(),
      types: typesFilters
          .map((e) => e.copyWith(isAvailable: trainings.any((training) => training.type.id == e.parameter.id)))
          .toList(),
      addresses: addressesFilters
          .map((e) => e.copyWith(isAvailable: trainings.any((training) => training.address.id == e.parameter.id)))
          .toList(),
      trainers: trainersFilters
          .map(
            (e) => e.copyWith(
              isAvailable: trainings.any(
                (training) => training.trainers.any((trainer) => trainer.id == e.parameter.id),
              ),
            ),
          )
          .toList(),
      levels: levels
          .map(
            (e) => e.copyWith(
              isAvailable: trainings.any(
                (training) => training.levels.any((level) => level.id == e.parameter.id),
              ),
            ),
          )
          .toList(),
      startTime: prevLoadedState?.startTime ?? TrainingsFiltersCubit.minTime,
      endTime: prevLoadedState?.endTime ?? TrainingsFiltersCubit.maxTime,
      isLastSyncStateHasAnyFilters: prevLoadedState?.isAnyFilterSelected ?? false,
      prevStateHasFilters: false,
    );
  }

  List<Filter> toFilters(TrainingsFiltersLoaded state) {
    final selectedTitlesIds = state.titles.where((e) => e.isSelected).map((e) => e.parameter.id).toList();
    final selectedTypesIds = state.types.where((e) => e.isSelected).map((e) => e.parameter.id).toList();
    final selectedAddressesIds = state.addresses.where((e) => e.isSelected).map((e) => e.parameter.id).toList();
    final selectedTrainersIds = state.trainers.where((e) => e.isSelected).map((e) => e.parameter.id).toList();
    final selectedLevelsIds = state.levels.where((e) => e.isSelected).map((e) => e.parameter.id).toList();
    return [
      IncludeFilter(name: 'titles', values: selectedTitlesIds),
      IncludeFilter(name: 'types', values: selectedTypesIds),
      IncludeFilter(name: 'addresses', values: selectedAddressesIds),
      IncludeFilter(name: 'trainers', values: selectedTrainersIds),
      IncludeFilter(name: 'levels', values: selectedLevelsIds),
      TimeOfDayValueFilter(name: 'start_time', value: state.startTime),
      TimeOfDayValueFilter(name: 'end_time', value: state.endTime),
    ];
  }
}

extension _ListExtension<T> on List<T> {
  List<FilterParameter<T>> mapToFilterParameters() {
    return map(
      (e) => FilterParameter<T>(
        parameter: e,
        isSelected: false,
        isAvailable: false,
      ),
    ).toList();
  }
}

extension _FilterParameterListExtension<T> on List<FilterParameter<T>> {
  List<FilterParameter<T>> syncFilteredLists(
    List<FilterParameter<T>>? list,
    bool Function(T, T) isTheSameParameter,
  ) {
    if (list == null) return this;
    final result = <FilterParameter<T>>[];
    for (final item in this) {
      bool found = false;
      for (final listItem in list) {
        if (isTheSameParameter(item.parameter, listItem.parameter)) {
          found = true;
          result.add(item.copyWith(isSelected: listItem.isSelected));
          break;
        }
      }
      if (!found) result.add(item);
    }
    return result;
  }

  List<FilterParameter<T>> syncFilteredLists2(
    List<String>? ids,
    bool Function(T value, String id) isTheSameParameter,
  ) {
    if (ids == null) return this;
    final result = <FilterParameter<T>>[];
    for (final item in this) {
      bool found = false;
      for (final id in ids) {
        if (isTheSameParameter(item.parameter, id)) {
          found = true;
          result.add(item.copyWith(isSelected: true));
          break;
        }
      }
      if (!found) result.add(item);
    }
    return result;
  }
}
