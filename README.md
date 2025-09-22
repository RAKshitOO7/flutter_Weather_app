# Flutter Weather App

A simple weather forecasting app built using **Dart** and **Flutter**.  
It fetches real-time weather data such as temperature, precipitation chances, and forecast details using a weather API.  

---
## Screenshots

![WhatsApp Image 2025-09-22 at 21 46 50](https://github.com/user-attachments/assets/8d39d77f-6651-4452-ae84-42ec52b03397)

![WhatsApp Image 2025-09-22 at 21 46 50 (1)](https://github.com/user-attachments/assets/e5766a16-7a10-42ca-a5d8-32aff71cdb9c)


---

##  Features
- Current weather conditions (temperature, cloudy, sunny, rainy, etc.)
- Next day forecast with precipitation chances
- Location-based weather (with fallback to default city)
- Built using **Flutter (Dart)** and API integration
- Cross-platform support (Android, iOS, Web, Desktop)

---

##  Prerequisites

Before running the app, make sure you have the following installed:

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (latest stable)
- Android Studio **or** Visual Studio Code (with Flutter & Dart plugins)
- **Android SDK Platform 33** (Android 13)
- **Android NDK** (needed for certain builds)
- **Build Tools & Command-line tools** (ensure added in PATH)
- Device/emulator with Android 5.0+ or Chrome (for Flutter Web)

###  Add Tools to PATH
1. Locate your installed `cmdline-tools`, `platform-tools`, `build-tools`, and `ndk` in the Android SDK folder.
2. Add their paths to your system environment variables (`PATH`).

---

##  Getting Started

Follow these steps to run the app locally:

```bash
# Clone the repository
git clone https://github.com/<your-username>/flutter_Weather_app.git

# Navigate to project folder
cd flutter_Weather_app

# Install dependencies
flutter pub get

# Run on connected device or emulator
flutter run
```
---

##  Environment Variables

This project uses **.env** to securely load API keys.

1. Create a file at `assets/.env`
2. Add your API key in the following format:

```env
API_KEY=your_api_key_here
```
Important: Add .env to your .gitignore to keep your API key private.
---

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
