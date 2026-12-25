import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/room_types.dart";
import "package:wspace/core/helpers/extensions/double_extension.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/route_arguments.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/custom_button.dart";
import "package:wspace/core/widgets/network_photo.dart";
import "package:wspace/features/workspace_details/domain/entities/room.dart";
import "package:wspace/features/workspace_details/domain/entities/workspace_details.dart";
import "package:wspace/features/workspace_details/presentation/screens/photo_viewer_screen.dart";
import "package:wspace/features/workspace_details/presentation/widgets/detail_labels.dart";
import "package:wspace/features/workspace_details/presentation/widgets/info_chips.dart";
import "package:wspace/features/workspace_details/presentation/widgets/map_preview_card.dart";
import "package:wspace/features/workspace_details/presentation/widgets/photo_header.dart";
import "package:wspace/core/widgets/rating_badge.dart";
import "package:wspace/features/workspace_details/presentation/widgets/room_price_text.dart";
import "package:wspace/core/widgets/section_heading.dart";

class RoomDetailsArgs {
  const RoomDetailsArgs({required this.workspace, required this.room});

  final WorkspaceDetails workspace;
  final Room room;
}

class RoomDetailsScreen extends StatelessWidget {
  const RoomDetailsScreen({super.key, required this.args});

  final RoomDetailsArgs args;

  void _openPhotos(BuildContext context, int index) {
    context.pushNamed(
      Routes.photoViewerScreen,
      arguments: PhotoViewerArgs(
        urls: args.room.imageUrls,
        initialIndex: index,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final room = args.room;
    final workspace = args.workspace;
    final photos = room.imageUrls;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: PhotoHeader(
              imageUrl: room.coverImageUrl.isEmpty
                  ? workspace.coverImageUrl
                  : room.coverImageUrl,
              onTap: photos.isEmpty ? null : () => _openPhotos(context, 0),
            ),
          ),
          SliverPadding(
            padding: .fromLTRB(20.w, 18.h, 20.w, 24.h),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(room.name, style: AppFonts.titleLarge),
                    ),
                    RatingBadge(rating: workspace.rating),
                  ],
                ),
                verticalSpace(4),
                Text(
                  "${workspace.name} • ${RoomTypes.label(room.type)}",
                  style: AppFonts.bodySmall,
                ),
                verticalSpace(10),
                RoomPriceText(room: room, isLarge: true),
                verticalSpace(4),
                Text(
                  RoomTypes.isBookedBySeat(room.type)
                      ? "الحجز بالكرسي • ${room.capacity} كرسي"
                      : "الحجز للغرفة كلها • حتى ${room.capacity} أفراد",
                  style: AppFonts.bodySmall,
                ),
                if (room.features.isNotEmpty) ...[
                  verticalSpace(20),
                  const SectionHeading("مميزات الغرفة"),
                  InfoChips(
                    items: room.features.map(DetailLabels.roomFeature).toList(),
                  ),
                ],
                ..._packages(room),
                if (photos.isNotEmpty) ...[
                  verticalSpace(20),
                  const SectionHeading("الصور"),
                  _PhotoGrid(
                    urls: photos,
                    onTap: (index) => _openPhotos(context, index),
                  ),
                ],
                verticalSpace(20),
                const SectionHeading("الموقع"),
                MapPreviewCard(
                  title: workspace.name,
                  location: workspace.location,
                  mapsUrl: workspace.googleMapsUrl,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: .fromLTRB(20.w, 8.h, 20.w, 12.h),
        child: CustomButton(
          text: "احجز الآن",
          gradient: AppColors.primaryGradient,
          height: 48.h,
          borderRadius: 12.r,
          onPressed: () => context.pushNamed(
            Routes.bookingScheduleScreen,
            arguments: BookingScheduleArgs(
              workspaceId: workspace.id,
              roomId: room.id,
            ),
          ),
        ),
      ),
    );
  }

  static List<Widget> _packages(Room room) {
    final packages = [
      ("يوم كامل", room.dailyPrice),
      ("أسبوع", room.weeklyPrice),
      ("شهر", room.monthlyPrice),
    ].where((package) => package.$2 != null).toList();
    if (packages.isEmpty) {
      return const [];
    }
    return [
      verticalSpace(20),
      const SectionHeading("باقات الأسعار"),
      Wrap(
        spacing: 8.w,
        runSpacing: 8.h,
        children: [
          for (final (label, price) in packages)
            Container(
              padding: .symmetric(horizontal: 14.w, vertical: 8.h),
              decoration: BoxDecoration(
                borderRadius: .circular(12.r),
                border: Border.all(color: AppColors.lightGrey),
              ),
              child: Text(
                "$label: ${price!.toPriceText}",
                style: AppFonts.bodySmall.copyWith(color: AppColors.black),
              ),
            ),
        ],
      ),
      verticalSpace(4),
      Text("الباقات بتتحجز من المكان مباشرة", style: AppFonts.bodySmall),
    ];
  }
}

class _PhotoGrid extends StatelessWidget {
  const _PhotoGrid({required this.urls, required this.onTap});

  final List<String> urls;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: urls.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10.h,
        crossAxisSpacing: 10.w,
        childAspectRatio: 1.3,
      ),
      itemBuilder: (_, index) => Semantics(
        button: true,
        label: "صورة ${index + 1}",
        child: GestureDetector(
          onTap: () => onTap(index),
          child: ClipRRect(
            borderRadius: .circular(12.r),
            child: NetworkPhoto(url: urls[index]),
          ),
        ),
      ),
    );
  }
}
