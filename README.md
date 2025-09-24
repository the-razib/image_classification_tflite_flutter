# Food Classification App

A Flutter mobile application that uses TensorFlow Lite to classify food images from camera or gallery.

## Features

### Core Functionality
- **Real-time Camera Classification**: Take photos directly with the camera for immediate food classification
- **Gallery Image Selection**: Choose existing images from the device gallery
- **Offline-First Classification**: Performs classification even without internet connection using on-device TensorFlow Lite model
- **Classification History**: Save and manage all your food classification results
- **Detailed Results**: View confidence scores, nutritional information, and classification metadata

### Technical Features
- **Clean Architecture**: Domain-driven design with clear separation of concerns
- **GetX State Management**: Reactive UI updates and efficient dependency injection
- **Local Storage**: Hive database for offline data persistence
- **Connectivity Aware**: Automatic online/offline mode detection
- **Camera Controls**: Flash toggle, camera switch, and manual capture
- **Error Handling**: Comprehensive error management with user-friendly messages

## Architecture

The app follows Clean Architecture principles with GetX framework:

```
lib/
├── app/
│   ├── core/                 # Core utilities and services
│   │   ├── constants/        # App constants and configurations
│   │   ├── errors/          # Error handling and failure types
│   │   ├── network/         # Network connectivity service
│   │   └── storage/         # Hive local storage service
│   ├── data/                # Data layer
│   │   ├── models/          # Data models and Hive entities
│   │   └── repositories/    # Repository implementations
│   ├── domain/              # Domain layer
│   │   ├── entities/        # Domain entities
│   │   ├── repositories/    # Repository interfaces
│   │   └── usecases/        # Business logic use cases
│   ├── modules/             # Feature modules
│   │   ├── camera/          # Camera functionality
│   │   ├── classification/  # Classification results
│   │   └── history/         # Classification history
│   ├── routes/              # App navigation
│   └── services/            # Core services (Camera, TFLite)
└── main.dart                # App entry point
```

## Getting Started

### Prerequisites
- Flutter SDK (3.8.1+)
- Android Studio / VS Code
- Android SDK (API level 21+) or iOS (11.0+)

### Installation

1. **Install dependencies**
   ```bash
   flutter pub get
   ```

2. **Generate code (Hive adapters)**
   ```bash
   flutter packages pub run build_runner build
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Model Setup

The app includes a pre-trained TensorFlow Lite model for food classification:
- Model file: `lib/assets/models/food_101_model.tflite`
- Labels file: `lib/assets/models/food_101_labels.txt`

The model supports classification of 101 different food categories with high accuracy.

## Usage

### Taking Photos
1. Open the app to access the camera screen
2. Point the camera at food items
3. Tap the capture button to take a photo
4. View the classification results with confidence scores

### Gallery Selection
1. Tap the gallery icon on the camera screen
2. Select an image from your device gallery
3. View the classification results

### Classification History
1. Access history from the app navigation
2. View all past classifications with timestamps
3. Search through history using the search bar
4. Sort by date, confidence, or food name
5. Delete individual entries or clear all history

### Offline Mode
- The app works completely offline using the on-device TensorFlow Lite model
- All data is stored locally using Hive database
- No internet connection required for core functionality

## Testing

Run the test suite:
```bash
flutter test
```

## Building

### Debug Build
```bash
flutter build apk --debug
```

### Release Build
```bash
flutter build apk --release
```

## Dependencies

### Core Dependencies
- **flutter**: UI framework
- **get**: State management and dependency injection
- **camera**: Camera functionality
- **tflite_flutter**: TensorFlow Lite integration
- **hive**: Local NoSQL database
- **connectivity_plus**: Network connectivity monitoring

## License

This project is licensed under the MIT License.
