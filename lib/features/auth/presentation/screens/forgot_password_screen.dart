import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/constants/app_regex.dart";
import "package:wspace/core/helpers/extensions/context_extension.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/custom_app_bar.dart";
import "package:wspace/core/widgets/custom_text_field.dart";
import "package:wspace/features/auth/presentation/cubit/forgot_password_cubit.dart";
import "package:wspace/features/auth/presentation/cubit/forgot_password_state.dart";
import "package:wspace/features/auth/presentation/widgets/auth_buttons.dart";
import "package:wspace/features/auth/presentation/widgets/auth_error_feedback.dart";
import "package:wspace/features/auth/presentation/widgets/auth_labeled_field.dart";
import "package:wspace/features/auth/presentation/widgets/auth_result_dialog.dart";

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail});

  /// Carried Over From The Login Form, So It Is Not Typed Twice.
  final String? initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController = TextEditingController(
    text: widget.initialEmail,
  );
  final TextEditingController _phoneController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    context.unfocusKeyboard();
    context.read<ForgotPasswordCubit>().sendResetLink(_emailController.text);
  }

  String? _validateOptionalPhone(String? value) {
    final phone = (value ?? "").trim();
    if (phone.isEmpty || AppRegex.isPhoneNumberValid(phone)) {
      return null;
    }
    return "برجاء إدخال رقم هاتف صحيح";
  }

  void _onStateChanged(BuildContext context, ForgotPasswordState state) {
    switch (state) {
      case ForgotPasswordSuccess():
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => AuthResultDialog(
            title: "تم إرسال رابط تغيير كلمة المرور",
            message: "لقد أرسلنا رابطاً لإعادة تعيين كلمة السر إلى بريدك الإلكتروني (Email). يرجى التحقق من صندوق الوارد أو البريد المهمل (Spam).",
            onConfirm: () {
              dialogContext.pop();
              context.pop();
            },
          ),
        );
      case ForgotPasswordFailure(:final message):
        showAuthErrorFeedback(context, message);
      case ForgotPasswordInitial() || ForgotPasswordLoading():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ForgotPasswordCubit, ForgotPasswordState>(
      listener: _onStateChanged,
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: const CustomAppBar(text: "", color: AppColors.black),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: .symmetric(horizontal: 20.w),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        verticalSpace(16),
                        Text("نسيت كلمة السر ؟", style: AppFonts.titleLarge),
                        verticalSpace(24),
                        AuthLabeledField(
                          label: "البريد الإلكتروني",
                          child: CustomTextFormField(
                            controller: _emailController,
                            hintText: "ادخل البريد الإلكتروني",
                            fieldType: .email,
                          ),
                        ),
                        verticalSpace(16),
                        AuthLabeledField(
                          label: "رقم الهاتف",
                          child: CustomTextFormField(
                            controller: _phoneController,
                            hintText: "01xxxxxxxxx",
                            fieldType: .phoneNumber,
                            validator: _validateOptionalPhone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(
                                AppConstants.phoneNumberLength,
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        verticalSpace(32),
                        BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
                          builder: (_, state) => AuthPrimaryButton(
                            text: "التالي",
                            isLoading: state is ForgotPasswordLoading,
                            onPressed: _submit,
                          ),
                        ),
                        verticalSpace(24),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
