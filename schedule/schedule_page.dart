import 'dart:async';

import 'package:entity/training.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:snap_scroll_physics/snap_scroll_physics.dart';
import 'package:ufavolley/presentation/cubit/analytics/analytics_cubit.dart';
import 'package:ufavolley/presentation/cubit/app_settings/app_settings_cubit.dart';
import 'package:ufavolley/presentation/cubit/app_settings/app_settings_state.dart';
import 'package:ufavolley/presentation/cubit/user/user_cubit.dart';
import 'package:ufavolley/presentation/cubit/user/user_state.dart';
import 'package:ufavolley/presentation/features/home/home_cubit.dart';
import 'package:ufavolley/presentation/features/home/home_state.dart';
import 'package:ufavolley/presentation/features/home/pages/home_page.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/trainings_filters_screen.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/trainings_filters_screen_argument.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/trainings_filters_state.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/schedule_cubit.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/schedule_state.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/training/training_screen.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/training/training_screen_argument.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/widgets/training_item/ui_compact_training_item.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/widgets/training_item/ui_training_item.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/widgets/ui_date_time_title.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/widgets/ui_filters_button.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/widgets/ui_schedule_header_delegate.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/widgets/ui_shimmer_schedule_trainings_list.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/widgets/weekdays/weekdays_bar_cubit.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/widgets/weekdays/weekdays_bar_state.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  final _userCubit = GetIt.I.get<UserCubit>();
  final _scheduleCubit = GetIt.I.get<ScheduleCubit>();
  final _weekdaysCubit = GetIt.I.get<WeekdaysBarCubit>();
  final _analyticsCubit = GetIt.I.get<AnalyticsCubit>();
  final _homeCubit = GetIt.I.get<HomeCubit>();
  final _appSettingsCubit = GetIt.I.get<AppSettingsCubit>();

  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scheduleCubit.refresh();
    _weekdaysCubit.scrollStream.listen(_scrollTo);
    _scrollController.addListener(() {
      _weekdaysCubit.scrollPositionChanged(_scrollController.offset);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HomeCubit, HomeState>(
      bloc: _homeCubit,
      listener: _handleHomeState,
      child: BlocBuilder<ScheduleCubit, ScheduleState>(
        bloc: _scheduleCubit,
        buildWhen: _handleBuildWhenScheduleState,
        builder: (context, state) {
          return BlocBuilder<AppSettingsCubit, AppSettingsState>(
              bloc: _appSettingsCubit,
              builder: (context, appSettingsState) {
                return BlocBuilder<WeekdaysBarCubit, WeekdaysBarState>(
                  bloc: _weekdaysCubit,
                  builder: (context, weekdaysBarState) {
                    final currentDate = state is ScheduleLoaded ? weekdaysBarState.currentDate : null;
                    final datesAvailability = state is ScheduleLoaded ? weekdaysBarState.datesAvailability : null;
                    final filter = state is ScheduleLoaded ? state.filter : null;
                    final selectedFiltersCount = filter is TrainingsFiltersLoaded ? filter.selectedFiltersCount : 0;
                    return SafeArea(
                      child: Builder(
                        builder: (context) {
                          final dates = weekdaysBarState.dates.toList();
                          return Stack(
                            children: [
                              RefreshIndicator(
                                onRefresh: _onRefresh,
                                child: CustomScrollView(
                                  controller: _scrollController,
                                  physics: SnapScrollPhysics(
                                    snaps: [Snap.avoidZone(0, 66)],
                                    parent: const AlwaysScrollableScrollPhysics(),
                                  ),
                                  slivers: [
                                    SliverPersistentHeader(
                                      pinned: true,
                                      delegate: UiScheduleHeaderDelegate(
                                        currentDate: currentDate,
                                        dates: dates,
                                        datesAvailability: datesAvailability,
                                        onWeekdayTap: _onWeekdayTap,
                                        onToggleMode: _onToggleScreenMode,
                                        isCompactMode: appSettingsState.isCompactMode,
                                      ),
                                    ),
                                    if (state is ScheduleLoadingFailure)
                                      const SliverToBoxAdapter(child: Center(child: Text('Ошибка загрузки данных'))),
                                    if (state is ScheduleLoading)
                                      UiShimmerScheduleTrainingsList(isCompactMode: appSettingsState.isCompactMode),
                                    if (state is ScheduleLoaded) ...[
                                      const SliverToBoxAdapter(child: SizedBox(height: 12)),
                                      if (state.trainings.isNotEmpty && state.filteredTrainings.isEmpty)
                                        const SliverToBoxAdapter(
                                            child: Center(child: Text('Нет подходящих тренировок')))
                                      else if (state.trainings.isEmpty)
                                        const SliverToBoxAdapter(child: Center(child: Text('Пока еще нет тренировок')))
                                      else
                                        ...List.generate(
                                          dates.length,
                                          (index) {
                                            final date = dates[index];
                                            final weekTrainings = state.filteredTrainings[date];
                                            if (weekTrainings == null) {
                                              return const SliverToBoxAdapter();
                                            }
                                            return SliverList(
                                              delegate: SliverChildBuilderDelegate(
                                                (_, index) {
                                                  if (index == 0)
                                                    return Padding(
                                                      padding: const EdgeInsets.symmetric(horizontal: 20),
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          UiDateTimeTitle(dateTime: date),
                                                          const SizedBox(height: 12),
                                                        ],
                                                      ),
                                                    );
                                                  if (index == 2 * weekTrainings.length) {
                                                    return const SizedBox(height: 20);
                                                  }
                                                  if (index.isOdd) {
                                                    final training = weekTrainings[index ~/ 2];
                                                    return Padding(
                                                      padding: const EdgeInsets.symmetric(horizontal: 20),
                                                      child: BlocBuilder<UserCubit, UserState>(
                                                        bloc: _userCubit,
                                                        builder: (context, state) {
                                                          return appSettingsState.isCompactMode
                                                              ? UiCompactTrainingItem(
                                                                  userId: state is Authorized ? state.user.id : null,
                                                                  training: training,
                                                                  onTap: () => _onTrainingTap(training),
                                                                )
                                                              : UiTrainingItem(
                                                                  userId: state is Authorized ? state.user.id : null,
                                                                  training: training,
                                                                  onTap: () => _onTrainingTap(training),
                                                                );
                                                        },
                                                      ),
                                                    );
                                                  }
                                                  return const SizedBox(height: 8);
                                                },
                                                childCount: 2 * weekTrainings.length + 1,
                                              ),
                                            );
                                          },
                                        ),
                                    ],
                                  ],
                                ),
                              ),
                              AnimatedPositioned(
                                bottom: state is ScheduleLoaded ? 8 : -50,
                                right: 0,
                                left: 0,
                                curve: Curves.easeInOut,
                                duration: const Duration(milliseconds: 300),
                                child: Center(
                                  child: UiFiltersButton(
                                    badge: selectedFiltersCount,
                                    onTap: () => state is ScheduleLoaded ? _onFilterTap(state) : () {},
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    );
                  },
                );
              });
        },
      ),
    );
  }

  void _handleHomeState(_, HomeState state) {
    if (state.pageIndex == 0) {
      _scheduleCubit.resetIfNecessary();
    }
  }

  bool _handleBuildWhenScheduleState(ScheduleState prev, ScheduleState state) {
    final previousFilter = prev is ScheduleLoaded ? prev.filter : null;
    final currentFilter = state is ScheduleLoaded ? state.filter : null;
    if (previousFilter != currentFilter && state is ScheduleLoaded ||
        state is ScheduleLoaded && state.hasTrainingsChanges) {
      _weekdaysCubit.apply(
        state.filteredTrainings,
        isCompactMode: _appSettingsCubit.state.isCompactMode,
      );
    }
    return true;
  }

  Future<void> _onRefresh() {
    final completer = Completer();
    _scheduleCubit.refresh(completer: completer);
    return completer.future;
  }

  void _scrollTo(double position) {
    _scrollController.animateTo(
      position,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onToggleScreenMode() {
    _appSettingsCubit.toggleIsCompactMode();
    final scheduleState = _scheduleCubit.state;
    _weekdaysCubit.refreshScrollPositions(
      scheduleState is ScheduleLoaded ? scheduleState.filteredTrainings : null,
      isCompactMode: _appSettingsCubit.state.isCompactMode,
    );
  }

  void _onWeekdayTap(DateTime date) {
    _analyticsCubit.logClickEvent(HomePage.primary.pageName, DateFormat('EEEE').format(date));
    _weekdaysCubit.selectWeekday(date);
  }

  void _onTrainingTap(Training training) {
    _analyticsCubit.logClickEvent(HomePage.primary.pageName, 'training');
    _openTrainingScreen(training);
  }

  void _onFilterTap(ScheduleLoaded state) {
    _analyticsCubit.logClickEvent(HomePage.primary.pageName, 'filter');
    _openFiltersScreen(state.trainings, state.filter);
  }

  void _openFiltersScreen(
    List<Training> trainings,
    TrainingsFiltersState filter,
  ) async {
    final result = await Navigator.of(context).pushNamed(
      TrainingsFiltersScreen.routeName,
      arguments: TrainingsFiltersScreenArgument(trainings, filter),
    );
    if (result is! TrainingsFiltersLoaded) return;
    _scheduleCubit.applyFilter(result);
  }

  void _openTrainingScreen(Training training) async {
    final argument = TrainingScreenArgument(training);
    await Navigator.of(context).pushNamed(TrainingScreen.routeName, arguments: argument);
    _appSettingsCubit.refreshStatusBar();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
