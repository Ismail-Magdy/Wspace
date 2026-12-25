import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:skeletonizer/skeletonizer.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/extensions/string_extension.dart";
import "package:wspace/core/helpers/extensions/date_time_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/empty_state_widget.dart";
import "package:wspace/core/widgets/error_screen.dart";
import "package:wspace/core/widgets/offline_mode_widget.dart";
import "package:wspace/features/workspace_details/domain/entities/room.dart";
import "package:wspace/features/workspace_details/domain/entities/room_filter.dart";
import "package:wspace/features/workspace_details/domain/entities/workspace_details.dart";
import "package:wspace/features/workspace_details/presentation/cubit/workspace_details_cubit.dart";
import "package:wspace/features/workspace_details/presentation/cubit/workspace_details_state.dart";
import "package:wspace/features/workspace_details/presentation/screens/room_details_screen.dart";
import "package:wspace/features/workspace_details/presentation/widgets/detail_labels.dart";
import "package:wspace/features/workspace_details/presentation/widgets/info_chips.dart";
import "package:wspace/features/workspace_details/presentation/widgets/map_preview_card.dart";
import "package:wspace/features/workspace_details/presentation/widgets/photo_header.dart";
import "package:wspace/core/widgets/rating_badge.dart";
import "package:wspace/features/workspace_details/presentation/widgets/room_card.dart";
import "package:wspace/core/widgets/section_heading.dart";
import "package:wspace/features/workspace_details/presentation/widgets/workspace_details_skeleton_data.dart";

class WorkspaceDetailsScreen extends StatelessWidget {
  const WorkspaceDetailsScreen({super.key, required this.workspaceId});

  final String workspaceId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkspaceDetailsCubit, WorkspaceDetailsState>(
      builder: (context, state) {
        void retry() => context.read<WorkspaceDetailsCubit>().load(workspaceId);
        return switch (state) {
          WorkspaceDetailsFailure(isOffline: true) => OfflineModeWidget(
            onRetry: retry,
          ),
          WorkspaceDetailsFailure() => ErrorScreen(onRetry: retry),
          WorkspaceDetailsLoading() => Skeletonizer(
            child: _DetailsContent(
              workspace: WorkspaceDetailsSkeletonData.workspace,
              filter: RoomFilter.all,
              rooms: WorkspaceDetailsSkeletonData.rooms,
            ),
          ),
          WorkspaceDetailsLoaded() => _DetailsContent(
            workspace: state.workspace,
            filter: state.filter,
            rooms: state.visibleRooms,
          ),
        };
      },
    );
  }
}

class _DetailsContent extends StatelessWidget {
  const _DetailsContent({
    required this.workspace,
    required this.filter,
    required this.rooms,
  });

  final WorkspaceDetails workspace;
  final RoomFilter filter;
  final List<Room> rooms;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: PhotoHeader(
              imageUrl: workspace.coverImageUrl,
              favoriteWorkspaceId: workspace.id,
            ),
          ),
          SliverPadding(
            padding: .fromLTRB(20.w, 18.h, 20.w, 0),
            sliver: SliverList.list(
              children: [
                _TitleBlock(workspace: workspace),
                if (workspace.description.isNotEmpty) ...[
                  verticalSpace(20),
                  const SectionHeading("عن المكان"),
                  Text(
                    workspace.description,
                    style: AppFonts.bodyMedium.copyWith(height: 1.7),
                  ),
                ],
                if (workspace.amenities.isNotEmpty) ...[
                  verticalSpace(20),
                  const SectionHeading("المميزات"),
                  InfoChips(
                    items: workspace.amenities
                        .map(DetailLabels.amenity)
                        .toList(),
                  ),
                ],
                verticalSpace(20),
                const SectionHeading("الموقع"),
                MapPreviewCard(
                  title: workspace.name,
                  location: workspace.location,
                  mapsUrl: workspace.googleMapsUrl,
                ),
                verticalSpace(24),
                SectionHeading("مساحات العمل داخل ${workspace.name}"),
                _RoomFilterChips(selected: filter),
                verticalSpace(14),
              ],
            ),
          ),
          if (rooms.isEmpty)
            const SliverToBoxAdapter(
              child: EmptyStateWidget(
                icon: Icons.meeting_room_outlined,
                message: "مفيش غرف من النوع ده حالياً",
              ),
            )
          else
            SliverPadding(
              padding: .fromLTRB(20.w, 0, 20.w, 32.h),
              sliver: SliverList.separated(
                itemCount: rooms.length,
                separatorBuilder: (_, _) => verticalSpace(12),
                itemBuilder: (context, index) => RoomCard(
                  room: rooms[index],
                  onTap: () => context.pushNamed(
                    Routes.roomDetailsScreen,
                    arguments: RoomDetailsArgs(
                      workspace: workspace,
                      room: rooms[index],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.workspace});

  final WorkspaceDetails workspace;

  @override
  Widget build(BuildContext context) {
    final hours = _hoursText(workspace);
    return Column(
      crossAxisAlignment: .start,
      children: [
        Row(
          children: [
            Expanded(child: Text(workspace.name, style: AppFonts.titleLarge)),
            RatingBadge(rating: workspace.rating),
          ],
        ),
        verticalSpace(6),
        _IconLine(icon: Icons.location_on_outlined, text: workspace.location),
        if (hours != null) ...[
          verticalSpace(4),
          _IconLine(icon: Icons.schedule_rounded, text: hours),
        ],
        if (workspace.offDays.isNotEmpty) ...[
          verticalSpace(4),
          _IconLine(
            icon: Icons.event_busy_outlined,
            text: "مغلق يوم ${workspace.offDays.join(" و")}",
          ),
        ],
      ],
    );
  }

  static String? _hoursText(WorkspaceDetails workspace) {
    final open = workspace.openTime.minutesOfDay;
    final close = workspace.closeTime.minutesOfDay;
    if (open == null || close == null) {
      return null;
    }
    String clock(int minutes) => DateTime(0, 1, 1, 0, minutes).toArabicTime;
    return "مفتوح من ${clock(open)} إلى ${clock(close)}";
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: .start,
      children: [
        Icon(icon, size: 16.sp, color: AppColors.grey),
        horizontalSpace(6),
        Expanded(child: Text(text, style: AppFonts.bodySmall)),
      ],
    );
  }
}

class _RoomFilterChips extends StatelessWidget {
  const _RoomFilterChips({required this.selected});

  final RoomFilter selected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36.h,
      child: ListView.separated(
        scrollDirection: .horizontal,
        itemCount: RoomFilter.values.length,
        separatorBuilder: (_, _) => horizontalSpace(8),
        itemBuilder: (context, index) {
          final filter = RoomFilter.values[index];
          final isSelected = filter == selected;
          return ChoiceChip(
            label: Text(filter.label),
            selected: isSelected,
            showCheckmark: false,
            onSelected: (_) =>
                context.read<WorkspaceDetailsCubit>().selectFilter(filter),
            selectedColor: AppColors.primaryColor,
            backgroundColor: AppColors.white,
            side: BorderSide(
              color: isSelected ? AppColors.primaryColor : AppColors.lightGrey,
            ),
            labelStyle: AppFonts.bodySmall.copyWith(
              color: isSelected ? AppColors.white : AppColors.darkGrey,
            ),
            shape: RoundedRectangleBorder(borderRadius: .circular(20.r)),
          );
        },
      ),
    );
  }
}
