import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:wspace/core/routing/app_router.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/wspace_app.dart";

void main() {
  Future<void> pumpAuthEntry(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      WspaceApp(appRouter: AppRouter(), initialRoute: Routes.authEntryScreen),
    );
    await tester.pumpAndSettle();
  }

  testWidgets("create account opens sign up", (tester) async {
    await pumpAuthEntry(tester);

    await tester.tap(find.text("إنشاء حساب جديد"));
    await tester.pumpAndSettle();

    expect(find.text("إنشاء حساب جديد"), findsOneWidget);
    expect(find.text("أهلا بيك في Wspace"), findsNothing);
  });

  testWidgets("sign in opens login", (tester) async {
    await pumpAuthEntry(tester);

    await tester.tap(find.text("تسجيل دخول"));
    await tester.pumpAndSettle();

    expect(find.text("تسجيل الدخول"), findsOneWidget);
  });
}
