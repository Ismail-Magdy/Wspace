import "package:mocktail/mocktail.dart";
import "package:wspace/core/helpers/abstracts/network_info.dart";
import "package:wspace/features/home/domain/use_cases/add_recent_search_use_case.dart";
import "package:wspace/features/home/domain/use_cases/clear_recent_searches_use_case.dart";
import "package:wspace/features/home/domain/use_cases/get_active_banners_use_case.dart";
import "package:wspace/features/home/domain/use_cases/get_home_profile_use_case.dart";
import "package:wspace/features/home/domain/use_cases/get_recent_searches_use_case.dart";
import "package:wspace/features/home/domain/use_cases/get_selected_governorate_use_case.dart";
import "package:wspace/features/home/domain/use_cases/get_workspaces_use_case.dart";
import "package:wspace/features/home/domain/use_cases/save_selected_governorate_use_case.dart";

class MockGetWorkspaces extends Mock implements GetWorkspacesUseCase {}

class MockGetBanners extends Mock implements GetActiveBannersUseCase {}

class MockGetProfile extends Mock implements GetHomeProfileUseCase {}

class MockGetGovernorate extends Mock
    implements GetSelectedGovernorateUseCase {}

class MockSaveGovernorate extends Mock
    implements SaveSelectedGovernorateUseCase {}

class MockGetRecent extends Mock implements GetRecentSearchesUseCase {}

class MockAddRecent extends Mock implements AddRecentSearchUseCase {}

class MockClearRecent extends Mock implements ClearRecentSearchesUseCase {}

class MockNetworkInfo extends Mock implements NetworkInfo {}
