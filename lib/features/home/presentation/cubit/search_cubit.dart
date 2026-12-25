import "dart:async";

import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/features/home/domain/entities/workspace_category.dart";
import "package:wspace/features/home/domain/use_cases/add_recent_search_use_case.dart";
import "package:wspace/features/home/domain/use_cases/clear_recent_searches_use_case.dart";
import "package:wspace/features/home/domain/use_cases/get_recent_searches_use_case.dart";
import "package:wspace/features/home/domain/use_cases/get_selected_governorate_use_case.dart";
import "package:wspace/features/home/domain/use_cases/get_workspaces_use_case.dart";
import "package:wspace/features/home/domain/workspace_filter.dart";
import "package:wspace/features/home/presentation/cubit/search_state.dart";

/// Searches The Workspaces Home Already Cached, So Typing Costs No Reads.
class SearchCubit extends Cubit<SearchState> {
  SearchCubit(
    this._getWorkspaces,
    this._getSelectedGovernorate,
    this._getRecentSearches,
    this._addRecentSearch,
    this._clearRecentSearches,
  ) : super(const SearchLoading());

  final GetWorkspacesUseCase _getWorkspaces;
  final GetSelectedGovernorateUseCase _getSelectedGovernorate;
  final GetRecentSearchesUseCase _getRecentSearches;
  final AddRecentSearchUseCase _addRecentSearch;
  final ClearRecentSearchesUseCase _clearRecentSearches;

  Timer? _debounce;

  Future<void> load() async {
    emit(const SearchLoading());

    final governorate = switch (await _getSelectedGovernorate(
      const NoParams(),
    )) {
      AppSuccess(:final data) => data,
      AppFailure() => AppConstants.defaultGovernorate,
    };
    final (workspaces, recent) = await (
      _getWorkspaces(GetWorkspacesParams(governorate: governorate)),
      _getRecentSearches(const NoParams()),
    ).wait;
    if (isClosed) {
      return;
    }

    switch (workspaces) {
      case AppSuccess(:final data):
        emit(
          SearchReady(
            governorate: governorate,
            workspaces: data,
            recentSearches: switch (recent) {
              AppSuccess(:final data) => data,
              AppFailure() => const [],
            },
            suggestedCities: WorkspaceFilter.suggestCities(
              data,
              limit: AppConstants.maxSuggestedCities,
            ),
          ),
        );
      case AppFailure(:final failure):
        emit(
          SearchFailure(failure.message, isOffline: failure is NetworkFailure),
        );
    }
  }

  /// Live Search While Typing, Debounced.
  void onQueryChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(
      AppConstants.searchDebounceDuration,
      () => _showQuery(text.trim()),
    );
  }

  /// Keyboard Search Button Or A Recent Search Tap: Runs Now And Is Saved.
  Future<void> submitQuery(String text) async {
    _debounce?.cancel();
    final query = text.trim();
    _showQuery(query);
    if (query.isEmpty) {
      return;
    }

    final result = await _addRecentSearch(query);
    final current = state;
    if (isClosed || current is! SearchReady) {
      return;
    }
    if (result case AppSuccess(:final data)) {
      emit(current.copyWith(recentSearches: data));
    }
  }

  void selectCity(String city) {
    _debounce?.cancel();
    final current = state;
    if (current is SearchReady) {
      emit(current.copyWith(query: "", city: city));
    }
  }

  void selectCategory(WorkspaceCategory category) {
    final current = state;
    if (current is SearchReady) {
      emit(current.copyWith(category: category));
    }
  }

  /// The Chip's Clear Button: Back To Recent Searches And Suggestions.
  void clearFilter() {
    _debounce?.cancel();
    final current = state;
    if (current is SearchReady) {
      emit(current.copyWith(query: "", clearCity: true));
    }
  }

  Future<void> clearRecentSearches() async {
    final result = await _clearRecentSearches(const NoParams());
    final current = state;
    if (isClosed || current is! SearchReady) {
      return;
    }
    if (result is AppSuccess) {
      emit(current.copyWith(recentSearches: const []));
    }
  }

  void _showQuery(String query) {
    final current = state;
    if (isClosed || current is! SearchReady || current.query == query) {
      return;
    }
    emit(current.copyWith(query: query, clearCity: true));
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
