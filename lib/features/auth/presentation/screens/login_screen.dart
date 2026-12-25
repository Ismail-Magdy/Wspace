import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/extensions/context_extension.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/custom_text_field.dart";
import "package:wspace/features/auth/presentation/cubit/sign_in_cubit.dart";
import "package:wspace/features/auth/presentation/cubit/sign_in_state.dart";
import "package:wspace/features/auth/presentation/widgets/auth_buttons.dart";
import "package:wspace/features/auth/presentation/widgets/auth_error_feedback.dart";
import "package:wspace/features/auth/presentation/widgets/auth_header_layout.dart";
import "package:wspace/features/auth/presentation/widgets/auth_labeled_field.dart";
import "package:wspace/features/auth/presentation/widgets/email_verification_dialog.dart";
import "package:wspace/features/auth/presentation/widgets/or_divider.dart";

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.initialEmail});

  /// Prefilled After Sign Up, So The New User Only Types The Password.
  final String? initialEmail;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController = TextEditingController(
    text: widget.initialEmail,
  );
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    context.unfocusKeyboard();
    context.read<SignInCubit>().signInWithEmail(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  String? _validatePassword(String? value) {
    return (value ?? "").isEmpty ? "برجاء إدخال كلمة السر" : null;
  }

  void _onStateChanged(BuildContext context, SignInState state) {
    switch (state) {
      case SignInSuccess():
        context.pushNamedAndRemoveUntil(
          Routes.homeScreen,
          predicate: (_) => false,
        );
      case SignInEmailNotVerified():
        showEmailVerificationDialog(
          context,
          title: "حسابك لسه مش مفعّل",
          message: "افتح رابط التفعيل اللي وصلك على بريدك الإلكتروني، وبعدها سجّل دخولك. لو مش لاقيه، دوّر في البريد المهمل (Spam) أو اطلب رابط جديد.",
          onSignedOut: () {},
        );
      case SignInFailure(:final message):
        showAuthErrorFeedback(context, message);
      case SignInInitial() || SignInLoading() || SignInGoogleLoading():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SignInCubit, SignInState>(
      listener: _onStateChanged,
      child: AuthHeaderLayout(
        title: "أهلا برجوعك",
        subtitle: "سجّل دخولك عشان تكمل رحلتك وتحجز مساحتك المفضلة.",
        promptText: "لسه معندكش حساب ؟",
        linkText: "اعمل حساب جديد",
        onLinkTap: () => context.pushReplacementNamed(Routes.signUpScreen),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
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
                label: "كلمة السر",
                child: CustomTextFormField(
                  controller: _passwordController,
                  hintText: "••••••••",
                  fieldType: .password,
                  validator: _validatePassword,
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: InkWell(
                  onTap: () => context.pushNamed(
                    Routes.forgotPasswordScreen,
                    arguments: _emailController.text.trim(),
                  ),
                  child: Padding(
                    padding: .symmetric(vertical: 8.h, horizontal: 4.w),
                    child: Text("نسيت كلمة السر؟", style: AppFonts.bodySmall),
                  ),
                ),
              ),
              verticalSpace(20),
              BlocBuilder<SignInCubit, SignInState>(
                builder: (_, state) => AuthPrimaryButton(
                  text: "تسجيل دخول",
                  isLoading: state is SignInLoading,
                  onPressed: state is SignInGoogleLoading ? null : _submit,
                ),
              ),
              verticalSpace(20),
              const OrDivider(),
              verticalSpace(20),
              BlocBuilder<SignInCubit, SignInState>(
                builder: (context, state) => GoogleSignInButton(
                  isLoading: state is SignInGoogleLoading,
                  onPressed: state is SignInLoading
                      ? null
                      : context.read<SignInCubit>().signInWithGoogle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
