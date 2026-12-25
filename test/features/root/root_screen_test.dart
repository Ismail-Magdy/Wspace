import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:wspace/core/routing/app_router.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/features/root/presentation/screens/root_screen.dart";
import "package:wspace/wspace_app.dart";

class _CounterTab extends StatefulWidget {
  const _CounterTab();

  @override
  State<_CounterTab> createState() => _CounterTabState();
}

class _CounterTabState extends State<_CounterTab> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: () => setState(() => _count++),
        child: Text("count $_count"),
      ),
    );
  }
}

void main() {
  Future<void> pumpRoot(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      WspaceApp(
        appRouter: _RootTestRouter(),
        initialRoute: Routes.rootScreen,
        showConnectivityOverlay: false,
        trackFavorites: false,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets("only the active tab shows its label", (tester) async {
    await pumpRoot(tester);

    expect(find.text("الرئيسية"), findsOneWidget);
    expect(find.text("حجوزاتي"), findsNothing);

    await tester.tap(find.bySemanticsLabel("حجوزاتي"));
    await tester.pumpAndSettle();

    expect(find.text("الرئيسية"), findsNothing);
    expect(find.text("حجوزاتي"), findsNWidgets(2));
  });

  testWidgets("switching tabs keeps the home tab state", (tester) async {
    await pumpRoot(tester);
    await tester.tap(find.text("count 0"));
    await tester.pump();

    await tester.tap(find.bySemanticsLabel("المفضلة"));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel("الرئيسية"));
    await tester.pumpAndSettle();

    expect(find.text("count 1"), findsOneWidget);
  });

  testWidgets("back on another tab returns home instead of exiting", (
    tester,
  ) async {
    await pumpRoot(tester);
    await tester.tap(find.bySemanticsLabel("حسابي"));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text("count 0"), findsOneWidget);
    expect(find.text("الخروج من التطبيق"), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text("الخروج من التطبيق"), findsOneWidget);
  });
}

class _RootTestRouter extends AppRouter {
  @override
  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (_) => const RootScreen(
        homeTab: _CounterTab(),
        bookingsTab: Center(child: Text("حجوزاتي")),
        favoritesTab: Center(child: Text("المساحات المفضلة")),
        profileTab: Center(child: Text("حسابي الشخصي")),
      ),
    );
  }
}
