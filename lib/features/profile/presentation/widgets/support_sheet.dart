import "package:flutter/cupertino.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:url_launcher/url_launcher.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/features/profile/domain/entities/app_settings.dart";
import "package:wspace/features/profile/presentation/cubit/app_settings_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/app_settings_state.dart";
import "package:wspace/features/profile/presentation/widgets/profile_section_card.dart";

/// المساعدة والدعم: Call Or Message The Support Contacts Set In The Admin
/// App. Uses The [AppSettingsCubit] Of The Screen That Opens It.
Future<void> showSupportSheet(BuildContext context) {
  final cubit = context.read<AppSettingsCubit>();
  if (cubit.state is AppSettingsFailure) {
    cubit.load();
  }
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.white,
    shape: RoundedRectangleBorder(
      borderRadius: .vertical(top: Radius.circular(24.r)),
    ),
    builder: (_) =>
        BlocProvider.value(value: cubit, child: const _SupportSheet()),
  );
}

class _SupportSheet extends StatelessWidget {
  const _SupportSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: .fromLTRB(20.w, 10.h, 20.w, 20.h),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.lightGrey,
                  borderRadius: .circular(4.r),
                ),
              ),
            ),
            verticalSpace(16),
            Text("المساعدة والدعم", style: AppFonts.titleLarge),
            verticalSpace(4),
            Text(
              "اختار الطريقة اللي تناسبك وهنرد عليك في أسرع وقت",
              style: AppFonts.bodySmall,
            ),
            verticalSpace(16),
            BlocBuilder<AppSettingsCubit, AppSettingsState>(
              builder: (context, state) => switch (state) {
                AppSettingsLoading() => Padding(
                  padding: .symmetric(vertical: 24.h),
                  child: const CupertinoActivityIndicator(),
                ),
                AppSettingsLoaded(:final settings)
                    when settings.hasSupportContact =>
                  _Contacts(settings: settings),
                AppSettingsLoaded() || AppSettingsFailure() => Padding(
                  padding: .symmetric(vertical: 16.h),
                  child: Text(
                    "مفيش بيانات تواصل متاحة دلوقتي، جرّب تاني بعدين",
                    textAlign: .center,
                    style: AppFonts.bodyMedium,
                  ),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Contacts extends StatelessWidget {
  const _Contacts({required this.settings});

  final AppSettings settings;

  static const String _egyptCode = "2";

  /// wa.me Takes The Number With Its Country Code And No Plus Sign.
  static String _whatsAppNumber(String number) {
    final digits = number.replaceAll(RegExp(r"[^0-9]"), "");
    return digits.startsWith("0") ? "$_egyptCode$digits" : digits;
  }

  Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text("معرفناش نفتح التطبيق المطلوب")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final phone = settings.supportPhone;
    final whatsApp = settings.supportWhatsApp;
    return ProfileSectionCard(
      children: [
        if (phone.isNotEmpty)
          ProfileTile(
            icon: Icons.call_outlined,
            title: "اتصل بينا",
            subtitle: phone,
            subtitleDirection: .ltr,
            trailing: const TileArrow(),
            onTap: () => _open(context, Uri(scheme: "tel", path: phone)),
          ),
        if (whatsApp.isNotEmpty)
          ProfileTile(
            icon: Icons.chat_outlined,
            title: "واتساب",
            subtitle: whatsApp,
            subtitleDirection: .ltr,
            trailing: const TileArrow(),
            onTap: () => _open(
              context,
              Uri.https("wa.me", "/${_whatsAppNumber(whatsApp)}"),
            ),
          ),
      ],
    );
  }
}
