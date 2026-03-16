import 'package:equatable/equatable.dart';

class FilterParameter<T> extends Equatable {
  const FilterParameter({
    required this.parameter,
    required this.isSelected,
    required this.isAvailable,
  });

  final T parameter;
  final bool isSelected;
  final bool isAvailable;

  FilterParameter<T> copyWith({
    T? parameter,
    bool? isSelected,
    bool? isAvailable,
  }) {
    return FilterParameter<T>(
      parameter: parameter ?? this.parameter,
      isSelected: isSelected ?? this.isSelected,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  @override
  List<Object?> get props => [
        parameter,
        isSelected,
        isAvailable,
      ];
}
