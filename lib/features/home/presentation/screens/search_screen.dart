import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:skeletonizer/skeletonizer.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/widgets/error_screen.dart";
import "package:wspace/core/widgets/offline_mode_widget.dart";
import "package:wspace/features/home/domain/entities/workspace_category.dart";
import "package:wspace/features/home/presentation/cubit/search_cubit.dart";
import "package:wspace/features/home/presentation/cubit/search_state.dart";
import "package:wspace/features/home/presentation/widgets/home_skeleton_data.dart";
import "package:wspace/features/home/presentation/widgets/search_browse_view.dart";
import "package:wspace/features/home/presentation/widgets/search_field_header.dart";
import "package:wspace/features/home/presentation/widgets/search_results_view.dart";

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  SearchCubit get _cubit => context.read<SearchCubit>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _searchFor(String term) {
    _controller.text = term;
    FocusScope.of(context).unfocus();
    _cubit.submitQuery(term);
  }

  void _showCity(String city) {
    _controller.clear();
    FocusScope.of(context).unfocus();
    _cubit.selectCity(city);
  }

  void _clearFilter() {
    _controller.clear();
    _cubit.clearFilter();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            SearchFieldHeader(
              controller: _controller,
              onChanged: _cubit.onQueryChanged,
              onSubmitted: _cubit.submitQuery,
            ),
            Expanded(
              child: BlocBuilder<SearchCubit, SearchState>(
                builder: (context, state) => switch (state) {
                  SearchLoading() => Skeletonizer(
                    child: SearchResultsView(
                      filterLabel: "جاري التحميل",
                      isCityFilter: false,
                      category: WorkspaceCategory.all,
                      results: HomeSkeletonData.workspaces,
                      onClear: () {},
                      onCategorySelected: (_) {},
                    ),
                  ),
                  SearchFailure(isOffline: true) => OfflineModeWidget(
                    onRetry: _cubit.load,
                  ),
                  SearchFailure() => ErrorScreen(onRetry: _cubit.load),
                  SearchReady() when state.isBrowsing => SearchBrowseView(
                    recentSearches: state.recentSearches,
                    suggestedCities: state.suggestedCities,
                    onRecentTap: _searchFor,
                    onClearRecent: _cubit.clearRecentSearches,
                    onCityTap: _showCity,
                  ),
                  SearchReady() => SearchResultsView(
                    filterLabel: state.city ?? state.query,
                    isCityFilter: state.city != null,
                    category: state.category,
                    results: state.results,
                    onClear: _clearFilter,
                    onCategorySelected: _cubit.selectCategory,
                  ),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
