import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/constants/app_regex.dart";
import "package:wspace/core/helpers/extensions/context_extension.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/widgets/custom_text_field.dart";
import "package:wspace/features/auth/presentation/cubit/sign_up_cubit.dart";
import "package:wspace/features/auth/presentation/cubit/sign_up_state.dart";
import "package:wspace/features/auth/presentation/widgets/auth_buttons.dart";
import "package:wspace/features/auth/presentation/widgets/auth_error_feedback.dart";
import "package:wspace/features/auth/presentation/widgets/auth_header_layout.dart";
import "package:wspace/features/auth/presentation/widgets/auth_labeled_field.dart";
import "package:wspace/features/auth/presentation/widgets/email_verification_dialog.dart";
import "package:wspace/features/auth/presentation/widgets/or_divider.dart";
import "package:wspace/features/auth/presentation/widgets/terms_checkbox.dart";

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _isTermsAccepted = false;
  bool _showTermsError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    final isFormValid = _formKey.currentState!.validate();
    setState(() => _showTermsError = !_isTermsAccepted);
    if (!isFormValid || !_isTermsAccepted) {
      return;
    }

    context.unfocusKeyboard();
    context.read<SignUpCubit>().signUp(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      password: _passwordController.text,
    );
  }

  String? _validateName(String? value) {
    return (value ?? "").trim().isEmpty ? "برجاء إدخال الاسم" : null;
  }

  String? _validatePassword(String? value) {
    return AppRegex.hasMinLength(value ?? "")
        ? null
        : "كلمة السر يجب أن تكون ${AppConstants.minPasswordLength} أحرف على الأقل";
  }

  String? _validateConfirmPassword(String? value) {
    if ((value ?? "").isEmpty) {
      return "برجاء تأكيد كلمة السر";
    }
    return value == _passwordController.text ? null : "كلمة السر غير متطابقة";
  }

  void _onStateChanged(BuildContext context, SignUpState state) {
    switch (state) {
      case SignUpVerificationSent(:final email):
        showEmailVerificationDialog(
          context,
          title: "تم إرسال رابط التفعيل",
          message:
              "أرسلنا رابط تفعيل الحساب إلى $email. افتح الرابط لتفعيل حسابك قبل تسجيل الدخول، وتحقق من صندوق الوارد أو البريد المهمل (Spam).",
          onSignedOut: () {
            if (mounted) {
              this.context.pushReplacementNamed(
                Routes.loginScreen,
                arguments: email,
              );
            }
          },
        );
      case SignUpGoogleSuccess():
        context.pushNamedAndRemoveUntil(
          Routes.homeScreen,
          predicate: (_) => false,
        );
      case SignUpFailure(:final message):
        showAuthErrorFeedback(context, message);
      case SignUpInitial() || SignUpLoading() || SignUpGoogleLoading():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SignUpCubit, SignUpState>(
      listener: _onStateChanged,
      child: AuthHeaderLayout(
        title: "خلي شغلك يبدأ من المكان الصح.",
        subtitle: "أنشئ حسابك واحجز مساحتك بسهولة، وخليك دايماً على اطلاع بحجوزاتك وعروضك.",
        promptText: "عندك حساب ؟",
        linkText: "تسجيل دخول",
        onLinkTap: () => context.pushReplacementNamed(Routes.loginScreen),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              AuthLabeledField(
                label: "الإسم",
                child: CustomTextFormField(
                  controller: _nameController,
                  hintText: "الاسم",
                  validator: _validateName,
                ),
              ),
              verticalSpace(16),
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
                label: "رقم التليفون",
                child: CustomTextFormField(
                  controller: _phoneController,
                  hintText: "01xxxxxxxxx",
                  fieldType: .phoneNumber,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(
                      AppConstants.phoneNumberLength,
                    ),
                  ],
                ),
              ),
              verticalSpace(16),
              AuthLabeledField(
                label: "كلمة السر",
                helperText:
                    "يجب أن تكون ${AppConstants.minPasswordLength} أحرف على الأقل",
                child: CustomTextFormField(
                  controller: _passwordController,
                  hintText: "••••••••",
                  fieldType: .password,
                  validator: _validatePassword,
                ),
              ),
              verticalSpace(16),
              AuthLabeledField(
                label: "تأكيد كلمة السر",
                helperText: "يجب أن تكون نفس كلمة السر",
                child: CustomTextFormField(
                  controller: _confirmPasswordController,
                  hintText: "••••••••",
                  fieldType: .password,
                  validator: _validateConfirmPassword,
                ),
              ),
              verticalSpace(12),
              TermsCheckbox(
                isAccepted: _isTermsAccepted,
                showError: _showTermsError,
                onChanged: (isAccepted) => setState(() {
                  _isTermsAccepted = isAccepted;
                  _showTermsError = _showTermsError && !isAccepted;
                }),
              ),
              verticalSpace(20),
              BlocBuilder<SignUpCubit, SignUpState>(
                builder: (_, state) => AuthPrimaryButton(
                  text: "إنشاء حساب",
                  isLoading: state is SignUpLoading,
                  onPressed: state is SignUpGoogleLoading ? null : _submit,
                ),
              ),
              verticalSpace(20),
              const OrDivider(),
              verticalSpace(20),
              BlocBuilder<SignUpCubit, SignUpState>(
                builder: (context, state) => GoogleSignInButton(
                  isLoading: state is SignUpGoogleLoading,
                  onPressed: state is SignUpLoading
                      ? null
                      : context.read<SignUpCubit>().signInWithGoogle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
