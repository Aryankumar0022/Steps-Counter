# Platform setup

Run `flutter create --platforms=android,ios --no-pub .` once before applying these platform changes.

## Android

Add these permissions before the `<application>` element in `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.ACTIVITY_RECOGNITION" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
```

For production background tracking, add an Android foreground service with a persistent notification and restart receiver. Persist sensor baselines in native storage before forwarding them to Flutter. This is essential for aggressive OEM task killers and reboot recovery.

## iOS

Add a motion usage description to `ios/Runner/Info.plist`:

```xml
<key>NSMotionUsageDescription</key>
<string>StepTrack uses motion data to count your steps.</string>
```

Enable Background Modes only if your final native integration requires it. Request and test notification permission separately. Do not promise uninterrupted background execution after a user force-quits the app; iOS intentionally prevents that.
