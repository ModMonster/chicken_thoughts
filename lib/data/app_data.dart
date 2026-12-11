import 'package:chicken_thoughts_notifications/main.dart';

class AppData {
  int latestVersion;
  int minVersion;
  String? chickendexBannerImage;
  String? chickendexBannerOnTap;
  bool offline;

  AppData({
    required this.latestVersion,
    required this.minVersion,
    this.chickendexBannerImage,
    this.chickendexBannerOnTap,
    this.offline = false
  });

  AppData.offline() :
    latestVersion = versionCode,
    minVersion = versionCode,
    offline = true;
}