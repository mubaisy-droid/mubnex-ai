import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

class DeviceActionsService {
  static Future<bool> dialNumber(String phoneNumber) async {
    final uri = Uri(scheme: 'tel', path: phoneNumber.replaceAll(' ', ''));
    return await launchUrl(uri);
  }

  static Future<bool> sendSms(String phoneNumber, String body) async {
    final uri = Uri(
      scheme: 'sms',
      path: phoneNumber,
      queryParameters: {'body': body},
    );
    return await launchUrl(uri);
  }

  static Future<void> pickAndShareGalleryVideo(String caption) async {
    final picker = ImagePicker();
    final XFile? video = await picker.pickVideo(source: ImageSource.gallery);
    if (video != null) {
      await Share.shareXFiles([video], text: caption);
    }
  }

  static Future<void> startPersistentNotification(String aiName) async {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'mubnex_bg_service',
        channelName: '$aiName AI Active',
        channelDescription: 'Keeps Mubnex running smoothly until Full Close',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
      ),
    );
    await FlutterForegroundTask.startService(
      notificationTitle: '$aiName AI Running',
      notificationText: 'Tap to open • Use Full Close inside app to stop',
    );
  }

  static Future<void> fullCloseBackgroundService() async {
    await FlutterForegroundTask.stopService();
  }
}
