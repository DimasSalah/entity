import 'package:entity/core/constant/constant.dart';
import 'package:entity/core/utils/extension/sizedbox_extension.dart';
import 'package:entity/core/utils/widgets/buttons/button_primary.dart';
import 'package:entity/core/utils/widgets/cards/card_app.dart';
import 'package:entity/core/utils/widgets/textfields/input_password.dart';
import 'package:entity/core/utils/widgets/textfields/input_primary.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';

class RegisterView extends GetView<AuthController> {
  const RegisterView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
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
                      'Create Account',
                      style: Poppins.semiBold.copyWith(
                        fontSize: 22,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Join our music community',
                      style: Poppins.regular.copyWith(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    25.s,
                    InputPrimary(
                      label: 'Full Name',
                      labelTextStyle: Poppins.medium.copyWith(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                      hint: 'Enter your full name',
                      controller: controller.nameController,
                      prefixIcon: const Icon(
                        Icons.person_outline,
                        color: GColors.primary,
                      ).paddingOnly(left: 10),
                      textStyle: Poppins.regular.copyWith(color: Colors.white),
                      borderRadius: 8,
                      margin: const EdgeInsets.only(bottom: 16),
                    ),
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
                      hint: 'Create password',
                      controller: controller.passwordController,
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: GColors.primary,
                      ).paddingOnly(left: 10),
                      textStyle: Poppins.regular.copyWith(color: Colors.white),
                      borderRadius: 8,
                      margin: const EdgeInsets.only(bottom: 16),
                    ),
                    InputPassword(
                      hint: 'Confirm password',
                      controller: controller.confirmPasswordController,
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: GColors.primary,
                      ).paddingOnly(left: 10),
                      textStyle: Poppins.regular.copyWith(color: Colors.white),
                      borderRadius: 8,
                      margin: const EdgeInsets.only(bottom: 24),
                    ),
                    Row(
                      children: [
                        Obx(
                          () => Checkbox(
                            value: controller.isAgreeTerms.value,
                            onChanged: controller.toggleTermsAgreement,
                            fillColor: MaterialStateProperty.resolveWith(
                              (states) => GColors.primary,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'I agree to the Terms & Conditions and Privacy Policy',
                            style: Poppins.regular.copyWith(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ],
                    ),
                    16.s,
                    Obx(
                      () => ButtonPrimary(
                        text: 'Create Account',
                        isLoading: controller.isLoading.value,
                        fullWidth: true,
                        borderRadius: 8,
                        color: GColors.primary,
                        textStyle: Poppins.semiBold.copyWith(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        onPressed: () => controller.register(),
                      ),
                    ),
                    16.s,
                  ],
                ),
              ),
              30.s,
              Center(
                child: TextButton(
                  onPressed: () => controller.isLogin.value = true,
                  child: RichText(
                    text: TextSpan(
                      text: "Already have an account? ",
                      style: Poppins.regular.copyWith(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                      children: [
                        TextSpan(
                          text: 'Sign In',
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
              30.s,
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
        Text(
          'Join Music Finder',
          style: Poppins.bold.copyWith(fontSize: 28, color: Colors.white),
        ),
        Text(
          'Create your account to start discovering',
          style: Poppins.regular.copyWith(fontSize: 16, color: Colors.white70),
        ),
        20.s,
        Row(
          children: [
            _buildMusicIcon(Icons.music_note, GColors.primary),
            16.s,
            _buildMusicIcon(Icons.headphones, const Color(0xFF8C52FF)),
            16.s,
            _buildMusicIcon(Icons.queue_music, const Color(0xFFFF5252)),
          ],
        ),
      ],
    );
  }

  Widget _buildMusicIcon(IconData icon, Color color) {
    return Container(
      height: 40,
      width: 40,
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.5), width: 1),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
