import "dart:async";

import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:flutter_test/flutter_test.dart";
import "package:internet_connection_checker_plus/internet_connection_checker_plus.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/network_info.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/features/connectivity/data/repositories/connectivity_repository_impl.dart";
import "package:wspace/features/connectivity/domain/use_cases/watch_connection_use_case.dart";
import "package:wspace/features/connectivity/presentation/cubit/connectivity_cubit.dart";
import "package:wspace/features/connectivity/presentation/cubit/connectivity_state.dart";
import "package:wspace/features/connectivity/presentation/widgets/connectivity_overlay.dart";

class _MockWatchConnection extends Mock implements WatchConnectionUseCase {}

class _MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  setUpAll(() => registerFallbackValue(const NoParams()));

  late StreamController<AppResult<bool>> connection;
  late _MockWatchConnection watchConnection;

  setUp(() {
    connection = StreamController<AppResult<bool>>.broadcast();
    watchConnection = _MockWatchConnection();
    when(() => watchConnection(any())).thenAnswer((_) => connection.stream);
  });

  tearDown(() => connection.close());

  test("the repository maps internet status to online flags", () async {
    final network = _MockNetworkInfo();
    when(() => network.onStatusChange).thenAnswer(
      (_) => Stream.fromIterable([
        InternetStatus.disconnected,
        InternetStatus.connected,
      ]),
    );
    final results = await ConnectivityRepositoryImpl(network)
        .watchConnection()
        .toList();
    expect(results.map((result) => (result as AppSuccess<bool>).data), [
      false,
      true,
    ]);
  });

  testWidgets("goes offline, says it is back, then hides", (tester) async {
    final cubit = ConnectivityCubit(watchConnection)..start();
    addTearDown(cubit.close);
    final states = <ConnectivityState>[];
    final subscription = cubit.stream.listen(states.add);
    addTearDown(subscription.cancel);

    connection.add(const AppSuccess(true));
    await tester.pump();
    expect(states, isEmpty, reason: "Online At Start Shows Nothing");

    connection.add(const AppSuccess(false));
    await tester.pump();
    connection.add(const AppSuccess(true));
    await tester.pump();
    expect(states, [
      const ConnectivityOffline(),
      const ConnectivityBackOnline(),
    ]);

    await tester.pump(AppConstants.backOnlineDisplayDuration);
    expect(states.last, const ConnectivityOnline());
  });

  testWidgets("the overlay covers the app while offline", (tester) async {
    final cubit = ConnectivityCubit(watchConnection)..start();
    addTearDown(cubit.close);
    var taps = 0;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: ConnectivityOverlay(
              child: Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => taps++,
                    child: const Text("احجز"),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    connection.add(const AppSuccess(false));
    await tester.pumpAndSettle();
    expect(find.text("الاتصال بالإنترنت انقطع"), findsOneWidget);
    await tester.tap(find.text("احجز"), warnIfMissed: false);
    expect(taps, 0, reason: "Actions Are Blocked While Offline");

    connection.add(const AppSuccess(true));
    await tester.pumpAndSettle();
    expect(find.text("رجعنا أونلاين!"), findsOneWidget);

    await tester.pump(AppConstants.backOnlineDisplayDuration);
    await tester.pumpAndSettle();
    expect(find.text("رجعنا أونلاين!"), findsNothing);
    await tester.tap(find.text("احجز"));
    expect(taps, 1);
  });
}
