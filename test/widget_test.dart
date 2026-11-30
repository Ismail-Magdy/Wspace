import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:wspace/core/routing/app_router.dart";
import "package:wspace/wspace_app.dart";

void main() {
  testWidgets("WspaceApp renders base setup placeholder in RTL", (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      WspaceApp(appRouter: AppRouter(), initialRoute: ""),
    );
    await tester.pumpAndSettle();

    expect(find.text("تم تهيئة البنية الأساسية للتطبيق بنجاح"), findsOneWidget);
    final textElement = tester.element(
      find.text("تم تهيئة البنية الأساسية للتطبيق بنجاح"),
    );
    expect(Directionality.of(textElement), TextDirection.rtl);
  });
}
