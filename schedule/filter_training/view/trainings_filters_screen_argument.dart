import 'package:entity/training.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/trainings_filters_state.dart';

class TrainingsFiltersScreenArgument {
  const TrainingsFiltersScreenArgument(
    this.trainings,
    this.filter,
  );

  final List<Training> trainings;
  final TrainingsFiltersState filter;
}
