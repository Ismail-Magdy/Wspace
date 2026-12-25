import "package:wspace/features/home/domain/entities/suggested_city.dart";
import "package:wspace/features/home/domain/entities/workspace.dart";
import "package:wspace/features/home/domain/entities/workspace_category.dart";
import "package:wspace/features/home/domain/workspace_filter.dart";

sealed class SearchState {
  const SearchState();
}

class SearchLoading extends SearchState {
  const SearchLoading();
}

class SearchReady extends SearchState {
  SearchReady({
    required this.governorate,
    required this.workspaces,
    required this.recentSearches,
    required this.suggestedCities,
    this.query = "",
    this.city,
    this.category = WorkspaceCategory.all,
  }) : results = WorkspaceFilter.apply(
         workspaces,
         query: query,
         city: city,
         category: category,
       );

  final String governorate;
  final List<Workspace> workspaces;
  final List<String> recentSearches;
  final List<SuggestedCity> suggestedCities;
  final String query;

  /// Set When The User Picked A Suggested City.
  final String? city;
  final WorkspaceCategory category;
  final List<Workspace> results;

  /// No Query And No City: Show Recent Searches And Suggested Cities.
  bool get isBrowsing => query.isEmpty && city == null;

  SearchReady copyWith({
    List<String>? recentSearches,
    String? query,
    String? city,
    bool clearCity = false,
    WorkspaceCategory? category,
  }) {
    return SearchReady(
      governorate: governorate,
      workspaces: workspaces,
      recentSearches: recentSearches ?? this.recentSearches,
      suggestedCities: suggestedCities,
      query: query ?? this.query,
      city: clearCity ? null : (city ?? this.city),
      category: category ?? this.category,
    );
  }
}

class SearchFailure extends SearchState {
  const SearchFailure(this.message, {required this.isOffline});

  final String message;
  final bool isOffline;
}
