import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:entity/core/constant/constant.dart';
import 'package:entity/core/utils/extension/sizedbox_extension.dart';
import 'package:entity/core/utils/widgets/cards/card_app.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/admin_controller.dart';
import 'add_location.dart';

class AdminView extends GetView<AdminController> {
  const AdminView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Admin Dashboard',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: () => controller.fetchSongsForSelectedDate(),
          ),
          10.s,
        ],
      ),
      body: Column(
        children: [
          Container(
            child: Row(
              children: [
                Expanded(
                  child: CardApp(
                    onTap: () => Get.to(() => AddLocationView()),
                    width: double.infinity,
                    padding: EdgeInsets.all(16),
                    color: Color(0xFF1E1E1E),
                    isShadow: false,
                    isOutlined: true,
                    outlineColor: Colors.grey.withOpacity(0.2),
                    child: Column(
                      children: [
                        Text(
                          'Add Location',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text('${controller.totalLocations}'),
                      ],
                    ),
                  ),
                ),
                10.s,
                Expanded(
                  child: CardApp(
                    width: double.infinity,
                    padding: EdgeInsets.all(16),
                    color: Color(0xFF1E1E1E),
                    isShadow: false,
                    isOutlined: true,
                    outlineColor: Colors.grey.withOpacity(0.2),
                    child: Column(
                      children: [
                        Text(
                          'Total Users',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text('${controller.totalUsers}'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          10.s,
          _buildCalendarStrip(),
          Obx(
            () => Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    controller.formatDate(
                      controller.selectedDate.value,
                      'MMMM d, yyyy',
                    ),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${controller.detectedSongs.length} Songs',
                    style: TextStyle(color: Colors.white60, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return Center(
                  child: CircularProgressIndicator(color: GColors.primary),
                );
              }

              if (controller.detectedSongs.isEmpty) {
                return _buildEmptyState();
              }

              return _buildSongsList();
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarStrip() {
    return Container(
      height: 100,
      padding: EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildArrowButton(
            icon: Icons.chevron_left,
            onTap: () => controller.previousWeek(),
          ),
          Expanded(
            child: GetBuilder<AdminController>(
              id: 'calendar',
              builder: (context) {
                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 7, // Show exactly one week
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  itemBuilder: (context, index) {
                    final date = controller.currentWeekDays[index];
                    final isSelected =
                        controller.selectedDate.value.year == date.year &&
                        controller.selectedDate.value.month == date.month &&
                        controller.selectedDate.value.day == date.day;
                    final isToday = controller.isToday(date);

                    return InkWell(
                      onTap: () => controller.selectDate(date),
                      child: Container(
                        width: (MediaQuery.of(context).size.width - 100) / 7,
                        margin: EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? GColors.primary.withOpacity(0.2)
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color:
                                isSelected
                                    ? GColors.primary
                                    : Colors.grey.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              controller.formatDate(date, 'E'),
                              style: TextStyle(
                                color:
                                    isSelected
                                        ? GColors.primary
                                        : Colors.white70,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(height: 4),
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    isToday && !isSelected
                                        ? GColors.primary.withOpacity(0.1)
                                        : isSelected
                                        ? GColors.primary
                                        : Colors.transparent,
                              ),
                              child: Center(
                                child: Text(
                                  controller.formatDate(date, 'd'),
                                  style: TextStyle(
                                    color:
                                        isSelected
                                            ? Colors.white
                                            : isToday
                                            ? GColors.primary
                                            : Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Right arrow
          _buildArrowButton(
            icon: Icons.chevron_right,
            onTap: () => controller.nextWeek(),
          ),
        ],
      ),
    );
  }

  Widget _buildArrowButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black12,
        ),
        child: Icon(icon, color: Colors.white70),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.music_off, size: 60, color: Colors.white.withOpacity(0.3)),
          SizedBox(height: 16),
          Text(
            'No songs detected on this date',
            style: TextStyle(color: Colors.white60, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildSongsList() {
    return ListView.builder(
      itemCount: controller.detectedSongs.length,
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      itemBuilder: (context, index) {
        final song = controller.detectedSongs[index];
        final timestamp = song.timestamp;

        return CardApp(
          margin: EdgeInsets.only(bottom: 12),
          padding: EdgeInsets.all(16),
          color: Color(0xFF1E1E1E),
          isShadow: false,
          isOutlined: true,
          outlineColor: Colors.grey.withOpacity(0.2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Music album art placeholder
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: GColors.primary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.music_note, color: GColors.primary, size: 30),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.title ?? 'Unknown Song',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2),
                    Text(
                      song.artist ?? 'Unknown Artist',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    SizedBox(height: 4),
                    Text(
                      song.album ?? 'Unknown Album',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.person, color: GColors.primary, size: 14),
                        SizedBox(width: 4),
                        Text(
                          controller.getUserName(song.userId),
                          style: TextStyle(
                            color: GColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Spacer(),
                        Text(
                          controller.formatTimestamp(timestamp),
                          style: TextStyle(color: Colors.white38, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
