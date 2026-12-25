import "package:wspace/features/home/domain/entities/suggested_city.dart";
import "package:wspace/features/home/domain/entities/workspace.dart";
import "package:wspace/features/home/domain/entities/workspace_category.dart";

/// Search, Category, And City Filters Over The Cached Workspaces Of One
/// Governorate. Runs On The Device, So Typing Never Costs A Firestore Read.
abstract class WorkspaceFilter {
  static final RegExp _diacritics = RegExp("[\u064B-\u065F\u0670\u0640]");

  static List<Workspace> apply(
    List<Workspace> workspaces, {
    String query = "",
    String? city,
    WorkspaceCategory category = WorkspaceCategory.all,
  }) {
    final normalizedQuery = normalize(query);
    final normalizedCity = city == null ? null : normalize(city);

    return workspaces.where((workspace) {
      final roomType = category.roomType;
      if (roomType != null && !workspace.roomTypes.contains(roomType)) {
        return false;
      }
      if (normalizedCity != null &&
          normalize(workspace.city) != normalizedCity) {
        return false;
      }
      if (normalizedQuery.isEmpty) {
        return true;
      }
      return [
        workspace.name,
        workspace.city,
        workspace.address,
      ].any((field) => normalize(field).contains(normalizedQuery));
    }).toList();
  }

  /// Cities With The Most Workspaces First, Each With A Workspace Photo.
  static List<SuggestedCity> suggestCities(
    List<Workspace> workspaces, {
    required int limit,
  }) {
    final byCity = <String, List<Workspace>>{};
    for (final workspace in workspaces) {
      final city = workspace.city.trim();
      if (city.isNotEmpty) {
        byCity.putIfAbsent(city, () => []).add(workspace);
      }
    }

    final cities = byCity.entries.map((entry) {
      final withPhoto = entry.value.where((w) => w.imageUrl.isNotEmpty);
      return SuggestedCity(
        name: entry.key,
        imageUrl: withPhoto.isEmpty ? "" : withPhoto.first.imageUrl,
        workspaceCount: entry.value.length,
      );
    }).toList()..sort((a, b) => b.workspaceCount.compareTo(a.workspaceCount));

    return cities.take(limit).toList();
  }

  /// Folds Arabic Letter Variants And Strips Diacritics So "أكاديمية" And
  /// "اكاديميه" Match.
  static String normalize(String text) {
    return text
        .trim()
        .toLowerCase()
        .replaceAll(_diacritics, "")
        .replaceAll(RegExp("[أإآٱ]"), "ا")
        .replaceAll("ة", "ه")
        .replaceAll("ى", "ي")
        .replaceAll(RegExp(r"\s+"), " ");
  }
}
