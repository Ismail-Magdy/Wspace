import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:skeletonizer/skeletonizer.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/theming/font_weight_helper.dart";
import "package:wspace/core/widgets/custom_button.dart";
import "package:wspace/core/widgets/custom_text_field.dart";
import "package:wspace/core/widgets/error_screen.dart";
import "package:wspace/core/widgets/governorate_picker_sheet.dart";
import "package:wspace/core/widgets/offline_mode_widget.dart";
import "package:wspace/features/profile/domain/entities/profile_update.dart";
import "package:wspace/features/profile/domain/entities/user_profile.dart";
import "package:wspace/features/profile/domain/use_cases/update_profile_use_case.dart";
import "package:wspace/features/profile/presentation/cubit/edit_profile_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/edit_profile_state.dart";
import "package:wspace/features/profile/presentation/widgets/profile_skeleton_data.dart";
import "package:wspace/features/profile/presentation/widgets/profile_top_bar.dart";

/// تعديل البيانات الأساسية. Pops With True Once Saved, So A Booking That
/// Sent The User Here Can Continue.
class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EditProfileCubit, EditProfileState>(
      listenWhen: (previous, current) =>
          current is EditProfileSaved ||
          (current is EditProfileReady &&
              current.error != null &&
              (previous is! EditProfileReady ||
                  previous.errorId != current.errorId)),
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        switch (state) {
          case EditProfileSaved():
            messenger.showSnackBar(
              const SnackBar(content: Text("تم حفظ التغييرات")),
            );
            context.pop(true);
          case EditProfileReady(:final error?):
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(error),
                  backgroundColor: AppColors.errorRed,
                ),
              );
          default:
            break;
        }
      },
      buildWhen: (previous, current) => current is! EditProfileSaved,
      builder: (context, state) {
        void retry() => context.read<EditProfileCubit>().load();
        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          body: Column(
            children: [
              const ProfileTopBar(title: "تعديل البيانات الأساسية"),
              Expanded(
                child: switch (state) {
                  EditProfileLoading() ||
                  EditProfileSaved() => const Skeletonizer(
                    child: _EditForm(
                      profile: ProfileSkeletonData.profile,
                      isSaving: false,
                    ),
                  ),
                  EditProfileFailure(isOffline: true) => OfflineModeWidget(
                    onRetry: retry,
                  ),
                  EditProfileFailure() => ErrorScreen(onRetry: retry),
                  EditProfileReady() => _EditForm(
                    profile: state.profile,
                    isSaving: state.isSaving,
                  ),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EditForm extends StatefulWidget {
  const _EditForm({required this.profile, required this.isSaving});

  final UserProfile profile;
  final bool isSaving;

  @override
  State<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends State<_EditForm> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.profile.name);
  late final _phoneController = TextEditingController(
    text: widget.profile.phone,
  );
  late String _governorate = widget.profile.governorate;
  bool _showGovernorateError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickGovernorate() async {
    final picked = await showGovernoratePicker(context, selected: _governorate);
    if (picked != null && mounted) {
      setState(() {
        _governorate = picked;
        _showGovernorateError = false;
      });
    }
  }

  void _save() {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final governorateError = UpdateProfileUseCase.validateGovernorate(
      _governorate,
    );
    setState(() => _showGovernorateError = governorateError != null);
    if (!isFormValid || governorateError != null) {
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<EditProfileCubit>().save(
      ProfileUpdate(
        name: _nameController.text,
        phone: _phoneController.text,
        governorate: _governorate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: .fromLTRB(20.w, 18.h, 20.w, 16.h),
              children: [
                if (!widget.profile.isCompleteForBooking) ...[
                  const _CompleteNote(),
                  verticalSpace(16),
                ],
                const _Label("الاسم"),
                CustomTextFormField(
                  controller: _nameController,
                  hintText: "اكتب اسمك",
                  maxLength: AppConstants.maxNameLength,
                  textInputAction: .next,
                  validator: UpdateProfileUseCase.validateName,
                ),
                verticalSpace(14),
                const _Label("البريد الإلكتروني"),
                _ReadOnlyBox(text: widget.profile.email),
                verticalSpace(14),
                const _Label("رقم التليفون"),
                CustomTextFormField(
                  controller: _phoneController,
                  hintText: "01xxxxxxxxx",
                  keyboardType: TextInputType.phone,
                  maxLength: AppConstants.phoneNumberLength,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: .done,
                  validator: UpdateProfileUseCase.validatePhone,
                ),
                verticalSpace(14),
                const _Label("المحافظة"),
                _GovernorateField(
                  value: _governorate,
                  hasError: _showGovernorateError,
                  onTap: _pickGovernorate,
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            minimum: .fromLTRB(20.w, 8.h, 20.w, 12.h),
            child: CustomButton(
              text: "حفظ التغييرات",
              gradient: AppColors.primaryGradient,
              height: 48.h,
              borderRadius: 12.r,
              isLoading: widget.isSaving,
              onPressed: widget.isSaving ? null : _save,
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .only(bottom: 6.h),
      child: Text(
        text,
        style: AppFonts.bodyMedium.copyWith(
          color: AppColors.black,
          fontWeight: FontWeightHelper.semiBold,
        ),
      ),
    );
  }
}

class _CompleteNote extends StatelessWidget {
  const _CompleteNote();

  static const double _fillAlpha = 0.08;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .all(12.r),
      decoration: BoxDecoration(
        color: AppColors.secondaryColor.withValues(alpha: _fillAlpha),
        borderRadius: .circular(12.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 20.sp,
            color: AppColors.secondaryColor,
          ),
          horizontalSpace(8),
          Expanded(
            child: Text(
              "كمّل اسمك ورقم موبايلك ومحافظتك عشان تقدر تحجز",
              style: AppFonts.bodySmall.copyWith(color: AppColors.darkGrey),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadOnlyBox extends StatelessWidget {
  const _ReadOnlyBox({required this.text});

  final String text;

  static const double _fillAlpha = 0.5;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      readOnly: true,
      label: "البريد الإلكتروني",
      value: text,
      excludeSemantics: true,
      child: Container(
        width: double.infinity,
        padding: .symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.lightGrey.withValues(alpha: _fillAlpha),
          borderRadius: .circular(AppConstants.defaultRadius.r),
        ),
        child: Text(
          text,
          textDirection: .ltr,
          textAlign: .end,
          style: AppFonts.bodyMedium.copyWith(color: AppColors.grey),
        ),
      ),
    );
  }
}

class _GovernorateField extends StatelessWidget {
  const _GovernorateField({
    required this.value,
    required this.hasError,
    required this.onTap,
  });

  final String value;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppConstants.defaultRadius.r);
    return Column(
      crossAxisAlignment: .start,
      children: [
        Material(
          color: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: hasError ? AppColors.errorRed : AppColors.lightGrey,
            ),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: .symmetric(horizontal: 16.w, vertical: 14.h),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 20.sp,
                    color: AppColors.grey,
                  ),
                  horizontalSpace(8),
                  Expanded(
                    child: Text(
                      value.isEmpty ? "اختار المحافظة" : value,
                      style: AppFonts.bodyMedium.copyWith(
                        color: value.isEmpty ? AppColors.grey : AppColors.black,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 22.sp,
                    color: AppColors.grey,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: EdgeInsetsDirectional.only(top: 6.h, start: 12.w),
            child: Text(
              "اختار محافظتك",
              style: AppFonts.bodySmall.copyWith(color: AppColors.errorRed),
            ),
          ),
      ],
    );
  }
}
