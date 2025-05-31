// lib/app/modules/admin/views/add_location.dart
import 'package:entity/app/data/models/location_model.dart';
import 'package:entity/core/constant/constant.dart';
import 'package:entity/core/utils/extension/sizedbox_extension.dart';
import 'package:entity/core/utils/widgets/buttons/button_primary.dart';
import 'package:entity/core/utils/widgets/textfields/input_primary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../controllers/admin_controller.dart';

class AddLocationView extends GetView<AdminController> {
  const AddLocationView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Manage Music Locations',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(Icons.my_location, color: Colors.white),
            onPressed: () => controller.getCurrentLocationAndCenterMap(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: GColors.primary,
        child: Icon(Icons.add_location_alt, color: Colors.white),
        onPressed: () => _showAddLocationBottomSheet(context),
      ),
      body: Column(
        children: [
          // Top section: List of locations
          Expanded(
            flex: 2,
            child: Obx(
              () =>
                  controller.isLoading.value
                      ? Center(
                        child: CircularProgressIndicator(
                          color: GColors.primary,
                        ),
                      )
                      : controller.locations.isEmpty
                      ? Center(
                        child: Text(
                          'No locations found',
                          style: TextStyle(color: Colors.white70),
                        ),
                      )
                      : ListView.builder(
                        padding: EdgeInsets.all(16),
                        itemCount: controller.locations.length,
                        itemBuilder: (context, index) {
                          final location = controller.locations[index];
                          return _buildLocationItem(location);
                        },
                      ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddLocationBottomSheet(BuildContext context) {
    // Clear form first
    controller.clearForm();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildBottomSheet(context),
    );
  }

  Widget _buildBottomSheet(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Color(0xFF1A1A1A),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: EdgeInsets.only(top: 8, left: 16, right: 16),
          child: Column(
            children: [
              // Handle
              Container(
                width: 40,
                height: 5,
                margin: EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[600],
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Add New Location',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 16),
              // Form and Map
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left side: Form fields
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InputPrimary(
                          label: 'Location Name',
                          hint: 'Enter name for this location',
                          controller: controller.nameController,
                          prefixIcon: Icon(Icons.place, color: GColors.primary),
                        ),
                        SizedBox(height: 16),
                        InputPrimary(
                          label: 'Address',
                          hint: 'Select location on map',
                          controller: controller.addressController,
                          prefixIcon: Icon(Icons.map, color: GColors.primary),
                          readOnly: true,
                        ),
                        SizedBox(height: 16),
                        InputPrimary(
                          label: 'Radius (meters)',
                          hint: 'Enter radius in meters',
                          controller: controller.radiusController,
                          prefixIcon: Icon(
                            Icons.radio_button_checked,
                            color: GColors.primary,
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),

                    // Right side: Map
                    Expanded(
                      child: Container(
                        margin: EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: GColors.primary.withOpacity(0.5),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            GetBuilder<AdminController>(
                              id: 'map',
                              builder: (context) {
                                return FlutterMap(
                                  mapController: controller.mapController,
                                  options: MapOptions(
                                    initialCenter:
                                        controller.currentLocation.value ??
                                        LatLng(0, 0),
                                    interactionOptions:
                                        const InteractionOptions(
                                          flags:
                                              InteractiveFlag.drag |
                                              InteractiveFlag.pinchMove |
                                              InteractiveFlag.pinchZoom |
                                              InteractiveFlag.scrollWheelZoom,
                                        ),
                                    initialZoom: 15,
                                    minZoom: 5,
                                    maxZoom: 18,
                                    onTap: (tapPosition, point) {
                                      controller.updateSelectedLocation(point);
                                    },
                                  ),
                                  children: [
                                    TileLayer(
                                      urlTemplate:
                                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                      userAgentPackageName: 'com.entity.app',
                                    ),
                                    controller.currentLocation.value != null
                                        ? MarkerLayer(
                                          markers: [
                                            Marker(
                                              point:
                                                  controller
                                                      .currentLocation
                                                      .value!,
                                              width: 30,
                                              height: 30,
                                              child: Icon(
                                                Icons.my_location,
                                                color: Colors.blue,
                                                size: 30,
                                              ),
                                            ),
                                          ],
                                        )
                                        : const SizedBox.shrink(),
                                    controller.selectedLocation.value != null
                                        ? MarkerLayer(
                                          markers: [
                                            Marker(
                                              point:
                                                  controller
                                                      .selectedLocation
                                                      .value!,
                                              width: 40,
                                              height: 40,
                                              child: Icon(
                                                Icons.location_on,
                                                color: GColors.primary,
                                                size: 40,
                                              ),
                                            ),
                                          ],
                                        )
                                        : const SizedBox.shrink(),
                                    // Show circle for the radius
                                    controller.selectedLocation.value != null
                                        ? CircleLayer(
                                          circles: [
                                            CircleMarker(
                                              point:
                                                  controller
                                                      .selectedLocation
                                                      .value!,
                                              radius:
                                                  double.tryParse(
                                                    controller
                                                        .radiusController
                                                        .text,
                                                  ) ??
                                                  100,
                                              color: GColors.primary
                                                  .withOpacity(0.2),
                                              borderColor: GColors.primary
                                                  .withOpacity(0.7),
                                              borderStrokeWidth: 2,
                                            ),
                                          ],
                                        )
                                        : const SizedBox.shrink(),
                                    // Show all saved locations
                                    MarkerLayer(
                                      markers:
                                          controller.locations.map((location) {
                                            return Marker(
                                              point: LatLng(
                                                location.latitude,
                                                location.longitude,
                                              ),
                                              width: 30,
                                              height: 30,
                                              child: Icon(
                                                Icons.place,
                                                color: Colors.amber,
                                                size: 30,
                                              ),
                                            );
                                          }).toList(),
                                    ),
                                  ],
                                );
                              },
                            ),
                            Positioned(
                              right: 10,
                              top: 10,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.5),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  children: [
                                    IconButton(
                                      onPressed: () => controller.zoomInMap(),
                                      icon: Icon(
                                        Icons.add,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                    ),
                                    Container(
                                      height: 1,
                                      width: 20,
                                      color: Colors.white30,
                                    ),
                                    IconButton(
                                      onPressed: () => controller.zoomOutMap(),
                                      icon: Icon(
                                        Icons.remove,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              right: 10,
                              bottom: 10,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.5),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: IconButton(
                                  onPressed: () {
                                    // Panggil getCurrentLocationAndCenterMap dan tunjukkan toast
                                    controller.getCurrentLocationAndCenterMap();
                                    Get.snackbar(
                                      'Lokasi',
                                      'Menemukan lokasi Anda...',
                                      backgroundColor: GColors.primary
                                          .withOpacity(0.7),
                                      colorText: Colors.white,
                                      duration: Duration(seconds: 1),
                                      snackPosition: SnackPosition.BOTTOM,
                                    );
                                  },
                                  icon: Icon(
                                    Icons.my_location,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Obx(
                      () =>
                          controller.isSaving.value
                              ? CircularProgressIndicator(
                                color: GColors.primary,
                              )
                              : ButtonPrimary(
                                fullWidth: true,
                                isLoading: controller.isSaving.value,
                                text: 'Save',
                                onPressed: () {
                                  controller.saveLocation().then((_) {
                                    if (!controller.isSaving.value) {
                                      Navigator.pop(context);
                                    }
                                  });
                                },
                              ),
                    ),
                    10.s,
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLocationItem(LocationModel location) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      color: Color(0xFF1E1E1E),
      child: ListTile(
        onTap: () => controller.selectLocation(location),
        title: Text(
          location.name,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          location.address,
          style: TextStyle(color: Colors.white70),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${location.radius.toInt()}m',
              style: TextStyle(color: Colors.white70),
            ),
            SizedBox(width: 12),
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () => controller.deleteLocation(location.id),
            ),
          ],
        ),
      ),
    );
  }
}
