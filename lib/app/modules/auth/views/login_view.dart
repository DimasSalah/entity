import 'package:entity/core/constant/constant.dart';
import 'package:entity/core/utils/extension/sizedbox_extension.dart';
import 'package:entity/core/utils/widgets/buttons/button_primary.dart';
import 'package:entity/core/utils/widgets/cards/card_app.dart';
import 'package:entity/core/utils/widgets/textfields/input_password.dart';
import 'package:entity/core/utils/widgets/textfields/input_primary.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SingleChildScrollView(
        child: Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              30.s,
              CardApp(
                isOutlined: true,
                outlineColor: GColors.primary.withOpacity(0.3),
                color: const Color(0xFF1E1E1E),
                isShadow: true,
                shadows: [
                  BoxShadow(
                    color: GColors.primary.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome Back',
                      style: Poppins.semiBold.copyWith(
                        fontSize: 22,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Sign in to continue',
                      style: Poppins.regular.copyWith(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    25.s,
                    InputPrimary(
                      label: 'Email',
                      labelTextStyle: Poppins.medium.copyWith(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                      hint: 'Enter your email',
                      controller: controller.emailController,
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                        color: GColors.primary,
                      ).paddingOnly(left: 10),
                      textStyle: Poppins.regular.copyWith(color: Colors.white),
                      borderRadius: 8,
                      margin: const EdgeInsets.only(bottom: 16),
                    ),
                    InputPassword(
                      hint: 'Enter your password',
                      controller: controller.passwordController,
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: GColors.primary,
                      ).paddingOnly(left: 10),
                      textStyle: Poppins.regular.copyWith(color: Colors.white),
                      borderRadius: 8,
                      margin: const EdgeInsets.only(bottom: 24),
                    ),
                    Obx(
                      () => ButtonPrimary(
                        text: 'Sign In',
                        isLoading: controller.isLoading.value,
                        fullWidth: true,
                        borderRadius: 8,
                        color: GColors.primary,
                        textStyle: Poppins.semiBold.copyWith(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        onPressed: () => controller.login(),
                      ),
                    ),
                  ],
                ),
              ),
              30.s,
              Center(
                child: TextButton(
                  onPressed: () => controller.isLogin.value = false,
                  child: RichText(
                    text: TextSpan(
                      text: "Don't have an account? ",
                      style: Poppins.regular.copyWith(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                      children: [
                        TextSpan(
                          text: 'Sign Up',
                          style: Poppins.medium.copyWith(
                            color: GColors.primary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 60,
          width: 60,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [GColors.primary, Color(0xFF8C52FF)],
            ),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.music_note, color: Colors.white, size: 30),
        ),
        16.s,
        Text(
          'Music Finder',
          style: Poppins.bold.copyWith(fontSize: 28, color: Colors.white),
        ),
        Text(
          'Discover music like never before',
          style: Poppins.regular.copyWith(fontSize: 16, color: Colors.white70),
        ),
      ],
    );
  }
}
