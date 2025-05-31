import 'dart:io';

import 'package:avatar_glow/avatar_glow.dart';
import 'package:entity/app/routes/app_pages.dart';
import 'package:entity/core/utils/extension/sizedbox_extension.dart';
import 'package:entity/core/utils/widgets/buttons/button_primary.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constant/constant.dart';
import '../../../../core/utils/widgets/cards/card_app.dart';
import '../../../../core/utils/widgets/textfields/input_primary.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  final TextEditingController intervalController = TextEditingController();

  HomeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Initialize interval controller with current value
    intervalController.text = controller.intervalInMinutes.toString();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Music Finder',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.admin_panel_settings, color: Colors.white),
            onPressed: () {
              Get.toNamed(Routes.ADMIN);
            },
          ),
          10.s,
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white),
            onPressed: () => controller.Logout(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Detection options
          _buildDetectionOptions(),

          // Main content
          Expanded(
            child: Container(
              width: MediaQuery.of(context).size.width,
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Obx(
                    () => AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      margin: EdgeInsets.only(bottom: 60),
                      child:
                          controller.success.value
                              ? _buildMusicInfo()
                              : _buildInstructions(),
                    ),
                  ),
                  Obx(
                    () => AvatarGlow(
                      animate: controller.isRecognizing.value,
                      glowColor: GColors.primary,
                      glowRadiusFactor: 0.7,
                      duration: Duration(milliseconds: 2000),
                      repeat: true,
                      child: GestureDetector(
                        onTap:
                            () =>
                                controller.isRecognizing.value
                                    ? controller.stopRecognizing()
                                    : controller.startRecognizing(),
                        child: Material(
                          shape: CircleBorder(),
                          elevation: 8,
                          child: Container(
                            padding: EdgeInsets.all(40),
                            height: 180,
                            width: 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [GColors.primary, Color(0xFF8C52FF)],
                              ),
                            ),
                            child: Icon(
                              controller.isRecognizing.value
                                  ? Icons.mic
                                  : Icons.music_note_outlined,
                              color: Colors.white,
                              size: 60,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 30),
                  Obx(
                    () => Text(
                      controller.isRecognizing.value
                          ? 'Listening...'
                          : controller.isIntervalDetectionActive.value
                          ? 'Auto-detecting every ${controller.intervalInMinutes.value} min'
                          : 'Tap to identify music',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Obx(
                    () =>
                        controller.isIntervalDetectionActive.value
                            ? ButtonPrimary(
                              text: 'Stop Auto Detection',
                              onPressed:
                                  () => controller.stopIntervalDetection(),
                            )
                            : SizedBox(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetectionOptions() {
    return Obx(
      () => AnimatedContainer(
        width: double.infinity,
        duration: Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: Color(0xFF1E1E1E),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(15),
            bottomRight: Radius.circular(15),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detection Mode',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            Obx(
              () => Text(
                controller.detectionMode.value == 'interval'
                    ? 'Auto-detect music with interval minutes'
                    : 'One-time detection',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                _buildModeOption(
                  title: 'One-Time',
                  icon: Icons.touch_app_outlined,
                  isSelected: controller.detectionMode.value == 'one-time',
                  onTap: () => controller.setDetectionMode('one-time'),
                ),
                SizedBox(width: 10),
                _buildModeOption(
                  title: 'Interval',
                  icon: Icons.timer_outlined,
                  isSelected: controller.detectionMode.value == 'interval',
                  onTap: () => controller.setDetectionMode('interval'),
                ),
              ],
            ),
            if (controller.detectionMode.value == 'interval') ...[
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: InputPrimary(
                      controller: intervalController,
                      keyboardType: TextInputType.number,
                      hint: 'Minutes',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 0,
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: ButtonPrimary(
                      text:
                          controller.isIntervalDetectionActive.value
                              ? 'Update Interval'
                              : 'Start Auto Detection',
                      onPressed: () {
                        int interval =
                            int.tryParse(intervalController.text) ?? 5;
                        if (interval < 1) interval = 1;
                        controller.updateIntervalTime(interval);
                        controller.startIntervalDetection(interval);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildModeOption({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? GColors.primary.withOpacity(0.2)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color:
                  isSelected ? GColors.primary : Colors.grey.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? GColors.primary : Colors.white70,
                size: 18,
              ),
              SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: isSelected ? GColors.primary : Colors.white70,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      decoration: BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(Icons.music_note, color: Colors.white54, size: 40),
          SizedBox(height: 16),
          Text(
            'Play a song to identify',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Hold your device close to the music source',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildMusicInfo() {
    final music = controller.recognizedMusic.value;
    if (music == null) return SizedBox();

    return CardApp(
      isOutlined: true,
      isShadow: true,
      padding: EdgeInsets.all(24),
      child: Column(
        children: [
          Text(
            'Found',
            style: TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          SizedBox(height: 10),
          Text(
            music.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'by ${music.artists.first.name}',
            style: TextStyle(color: Colors.white70, fontSize: 18),
          ),
          SizedBox(height: 16),
          if (music.album.name.isNotEmpty)
            Text(
              'Album: ${music.album.name}',
              style: TextStyle(color: Colors.white54, fontSize: 16),
            ),
        ],
      ),
    );
  }
}
