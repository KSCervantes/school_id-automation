# School ID Automation

A Flutter mobile app that collects student details, captures or imports a photo, validates that exactly one face is present, prepares a 2x2 photo crop, and exports the finished ID as both PNG and PDF.

## Implemented flow

- Student data form
- In-app camera capture with alignment guide
- Gallery import fallback
- Google ML Kit face detection and validation
- Automatic square 2x2 photo crop
- ID card preview with QR code
- Export to PNG and PDF in the app documents folder
- Share generated files through the platform share sheet

## Stack

- Flutter
- `camera`
- `google_mlkit_face_detection`
- `image`
- `pdf`
- `qr_flutter`
- `share_plus`

## Mobile requirements

- Android: camera permission is already configured
- iOS: deployment target updated to 15.5 for ML Kit compatibility

## Run

```bash
flutter pub get
flutter run
```

For full camera and ML Kit behavior, run on Android or iOS. Desktop and web builds are not the intended runtime targets for this app.
