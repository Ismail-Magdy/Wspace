import "package:flutter_test/flutter_test.dart";
import "package:wspace/features/home/domain/entities/workspace_category.dart";
import "package:wspace/features/home/domain/workspace_filter.dart";

import "home_test_data.dart";

void main() {
  List<String> ids(Iterable<dynamic> list) =>
      list.map((w) => w.id as String).toList();

  test("matches name, city, and address ignoring Arabic letter variants", () {
    expect(ids(WorkspaceFilter.apply(sampleWorkspaces, query: "اكاديميه")), [
      "a",
    ]);
    expect(ids(WorkspaceFilter.apply(sampleWorkspaces, query: "طوخ")), ["c"]);
    expect(ids(WorkspaceFilter.apply(sampleWorkspaces, query: "كورنيش")), [
      "c",
    ]);
    expect(ids(WorkspaceFilter.apply(sampleWorkspaces, query: "study")), ["b"]);
    expect(WorkspaceFilter.apply(sampleWorkspaces, query: "  "), hasLength(3));
  });

  test("filters by room type and leaves untyped workspaces under all", () {
    expect(
      ids(
        WorkspaceFilter.apply(
          sampleWorkspaces,
          category: WorkspaceCategory.meetingRooms,
        ),
      ),
      ["b"],
    );
    expect(
      ids(
        WorkspaceFilter.apply(
          sampleWorkspaces,
          category: WorkspaceCategory.privateOffices,
        ),
      ),
      ["a"],
    );
  });

  test("filters by city combined with category", () {
    expect(ids(WorkspaceFilter.apply(sampleWorkspaces, city: "بنها")), [
      "a",
      "b",
    ]);
    expect(
      WorkspaceFilter.apply(
        sampleWorkspaces,
        city: "طوخ",
        category: WorkspaceCategory.sharedSpaces,
      ),
      isEmpty,
    );
  });

  test("suggests the busiest cities first with a photo", () {
    final cities = WorkspaceFilter.suggestCities(sampleWorkspaces, limit: 4);

    expect(cities.map((c) => c.name), ["بنها", "طوخ"]);
    expect(cities.first.workspaceCount, 2);
    expect(cities.first.imageUrl, "https://img/a.jpg");
    expect(WorkspaceFilter.suggestCities(sampleWorkspaces, limit: 1), [
      cities.first,
    ]);
  });
}
