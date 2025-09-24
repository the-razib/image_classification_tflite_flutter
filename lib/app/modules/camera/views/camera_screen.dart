import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/camera_controller.dart';

class CameraScreen extends GetView<CameraViewController> {
  const CameraScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Food Classification'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: controller.navigateToHistory,
          ),
          Obx(
            () => Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: controller.isConnected ? Colors.green : Colors.red,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                controller.isConnected ? 'Online' : 'Offline',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return _buildErrorView();
        }

        if (!controller.isCameraReady.value ||
            controller.cameraController == null) {
          return _buildCameraNotReadyView();
        }

        return _buildCameraView();
      }),
      floatingActionButton: _buildFloatingActionButtons(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Camera Error',
              style: Get.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              controller.errorMessage.value,
              style: Get.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: controller.retryInitialization,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraNotReadyView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Initializing camera...'),
        ],
      ),
    );
  }

  Widget _buildCameraView() {
    return Stack(
      children: [
        // Camera preview
        CameraPreview(controller.cameraController!),

        // Camera overlay
        _buildCameraOverlay(),

        // Top controls
        Positioned(top: 16, right: 16, child: _buildTopControls()),
      ],
    );
  }

  Widget _buildCameraOverlay() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
      ),
      child: CustomPaint(painter: CameraOverlayPainter(), child: Container()),
    );
  }

  Widget _buildTopControls() {
    return Column(
      children: [
        // Flash toggle
        Obx(
          () => IconButton(
            onPressed: controller.toggleFlash,
            icon: Icon(
              controller.isFlashOn.value ? Icons.flash_on : Icons.flash_off,
              color: Colors.white,
              size: 32,
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Switch camera
        IconButton(
          onPressed: controller.switchCamera,
          icon: const Icon(
            Icons.flip_camera_ios,
            color: Colors.white,
            size: 32,
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Gallery button
          FloatingActionButton(
            heroTag: 'gallery',
            backgroundColor: Colors.white.withOpacity(0.9),
            onPressed: controller.pickFromGallery,
            child: const Icon(Icons.photo_library, color: Colors.black),
          ),

          // Capture button
          Obx(
            () => FloatingActionButton.large(
              heroTag: 'capture',
              backgroundColor: controller.isLoading.value
                  ? Colors.grey
                  : Colors.white,
              onPressed: controller.isLoading.value
                  ? null
                  : controller.captureImage,
              child: controller.isLoading.value
                  ? const CircularProgressIndicator()
                  : const Icon(Icons.camera_alt, color: Colors.black, size: 32),
            ),
          ),

          // History button (placeholder for balance)
          FloatingActionButton(
            heroTag: 'history',
            backgroundColor: Colors.white.withOpacity(0.9),
            onPressed: controller.navigateToHistory,
            child: const Icon(Icons.history, color: Colors.black),
          ),
        ],
      ),
    );
  }
}

// Custom painter for camera overlay
class CameraOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // Draw corner brackets
    final cornerLength = 40.0;
    final margin = 60.0;

    // Top-left corner
    canvas.drawLine(
      Offset(margin, margin),
      Offset(margin + cornerLength, margin),
      paint,
    );
    canvas.drawLine(
      Offset(margin, margin),
      Offset(margin, margin + cornerLength),
      paint,
    );

    // Top-right corner
    canvas.drawLine(
      Offset(size.width - margin, margin),
      Offset(size.width - margin - cornerLength, margin),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - margin, margin),
      Offset(size.width - margin, margin + cornerLength),
      paint,
    );

    // Bottom-left corner
    canvas.drawLine(
      Offset(margin, size.height - margin),
      Offset(margin + cornerLength, size.height - margin),
      paint,
    );
    canvas.drawLine(
      Offset(margin, size.height - margin),
      Offset(margin, size.height - margin - cornerLength),
      paint,
    );

    // Bottom-right corner
    canvas.drawLine(
      Offset(size.width - margin, size.height - margin),
      Offset(size.width - margin - cornerLength, size.height - margin),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - margin, size.height - margin),
      Offset(size.width - margin, size.height - margin - cornerLength),
      paint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
