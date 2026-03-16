import 'package:entity/addresses/training_address.dart';
import 'package:entity/training_level.dart';
import 'package:entity/user/user.dart';
import 'package:entity/values/training_title.dart';
import 'package:entity/values/training_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:ufavolley/generated/l10n.dart';
import 'package:ufavolley/presentation/bottom_sheets.dart';
import 'package:ufavolley/presentation/extensions/context_extensions.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/trainings_filters_cubit.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/trainings_filters_screen_argument.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/trainings_filters_state.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/widgets/ui_filter_group.dart';
import 'package:ufavolley/presentation/ui_kit/widgets/app_bar/ui_app_bar_back_button.dart';
import 'package:ufavolley/presentation/ui_kit/widgets/app_bar/ui_app_bar_button.dart';
import 'package:ufavolley/presentation/ui_kit/widgets/ui_progress_indicator.dart';
import 'package:ufavolley/presentation/ui_kit/widgets/button/ui_text_button.dart';
import 'package:ufavolley/presentation/ui_kit/widgets/ui_time_range_field.dart';
import 'package:ufavolley/presentation/widgets/ui_scaffold.dart';

class TrainingsFiltersScreen extends StatefulWidget {
  const TrainingsFiltersScreen({
    super.key,
    required this.argument,
  });

  final TrainingsFiltersScreenArgument argument;

  static const routeName = 'trainings_filters_screen';

  @override
  State<TrainingsFiltersScreen> createState() => _TrainingsFiltersScreenState();
}

class _TrainingsFiltersScreenState extends State<TrainingsFiltersScreen> {
  final _trainingsFiltersCubit = GetIt.I.get<TrainingsFiltersCubit>();

  @override
  void initState() {
    super.initState();
    _trainingsFiltersCubit.sync(widget.argument.filter, widget.argument.trainings);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TrainingsFiltersCubit, TrainingsFiltersState>(
      bloc: _trainingsFiltersCubit,
      builder: (context, state) {
        return UiScaffold(
          appBarLeading: const UiAppBarBackButton(),
          appBarTrailing: [
            UiAppBarButton(
              icon: SvgPicture.asset(
                'assets/new/icons/erase.svg',
                color: context.colors.text,
              ),
              onTap: _onEraseTap,
            ),
          ],
          title: S.of(context).filters,
          slivers: [
            if (state is! TrainingsFiltersLoaded)
              const SliverFillRemaining(child: Center(child: UiProgressIndicator())),
            if (state is TrainingsFiltersLoaded) ...[
              if (state.titles.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: UiFilterGroup<TrainingTitle>(
                    title: S.of(context).trainingKind,
                    items: state.titles,
                    titleBuilder: (v) => v.value,
                    onChanged: _trainingsFiltersCubit.setTitleIsSelected,
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
              ],
              if (state.types.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: UiFilterGroup<TrainingType>(
                    title: S.of(context).trainingType,
                    items: state.types,
                    titleBuilder: (v) => v.value,
                    onChanged: _trainingsFiltersCubit.setTypeIsSelected,
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
              ],
              if (state.addresses.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: UiFilterGroup<TrainingAddress>(
                    title: S.of(context).trainingAddress,
                    items: state.addresses,
                    titleBuilder: (v) => v.title,
                    onChanged: _trainingsFiltersCubit.setAddressIsSelected,
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
              ],
              if (state.trainers.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: UiFilterGroup<User>(
                    title: S.of(context).trainer,
                    items: state.trainers,
                    titleBuilder: (v) => v.fi,
                    onChanged: _trainingsFiltersCubit.setTrainerIsSelected,
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
              ],
              if (state.levels.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: UiFilterGroup<TrainingLevel>(
                    title: S.of(context).trainingLevel,
                    items: state.levels,
                    titleBuilder: (v) => v.name,
                    onChanged: _trainingsFiltersCubit.setLevelIsSelected,
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
              ],
              SliverToBoxAdapter(
                child: UiTimeRangeField(
                  min: TrainingsFiltersCubit.minTime,
                  max: TrainingsFiltersCubit.maxTime,
                  start: state.startTime,
                  end: state.endTime,
                  onChanged: _trainingsFiltersCubit.setTimeOfDay,
                ),
              ),
            ],
          ],
          floatingActionButton: state is TrainingsFiltersLoaded
              ? Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20, bottom: 16),
                  child: state.isAnyFilterSelected
                      ? UiTextButton.fromTitle(
                          title: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                S.of(context).save,
                                style: context.textStyles.bodyAccent.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                S.of(context).foundCountTrainings(state.apply(widget.argument.trainings).length),
                                style: context.textStyles.tiny.copyWith(color: Colors.white.withOpacity(0.6)),
                              ),
                            ],
                          ),
                          onPressed: () {
                            _trainingsFiltersCubit.confirm();
                            Navigator.of(context).pop(state);
                          },
                        )
                      : UiTextButton.fromText(
                          text: state.prevStateHasFilters ? 'Скрыть фильтры' : S.of(context).close,
                          onPressed: () {
                            _trainingsFiltersCubit.confirm();
                            Navigator.of(context).pop(state);
                          },
                        ),
                )
              : null,
          padding: const EdgeInsets.only(bottom: 100),
        );
      },
    );
  }

  void _onEraseTap() async {
    final navigator = Navigator.of(context);
    final result = await showUiBottomSheet(
      context: context,
      title: 'Очистить фильтры',
      text: 'Вы действительно хотите очистить список выбранных фильтров?',
      actions: [
        UiTextButton.fromText(
          text: 'Очистить',
          backgroundColor: context.colors.negative500,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        UiTextButton.transparent(
          text: 'Отменить',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
    if (result == true) {
      _trainingsFiltersCubit.clear();
      navigator.pop(_trainingsFiltersCubit.state);
    }
  }
}
