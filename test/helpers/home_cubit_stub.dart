import "package:bloc_test/bloc_test.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/di/dependency_injection.dart";
import "package:wspace/features/home/domain/entities/workspace_category.dart";
import "package:wspace/features/home/presentation/cubit/home_cubit.dart";
import "package:wspace/features/home/presentation/cubit/home_state.dart";

class MockHomeCubit extends MockCubit<HomeState> implements HomeCubit {}

/// Lets Tests That Reach The Root Route Build The Home Tab Without Firebase.
void registerStubHomeCubit() {
  getIt.registerFactory<HomeCubit>(() {
    final cubit = MockHomeCubit();
    when(() => cubit.state).thenReturn(
      HomeLoaded(
        governorate: "القليوبية",
        profile: null,
        banners: const [],
        workspaces: const [],
        category: WorkspaceCategory.all,
      ),
    );
    when(cubit.load).thenAnswer((_) async {});
    return cubit;
  });
}
