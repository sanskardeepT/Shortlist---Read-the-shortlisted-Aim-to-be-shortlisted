import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

const _versionJsonUrl =
    'https://github.com/sanskardeepT/Shortlist---Read-the-shortlisted-Aim-to-be-shortlisted/releases/latest/download/version.json';

class UpdateChecker {
  static bool _checked = false;

  static Future<void> checkAtLaunch(BuildContext context) async {
    if (_checked) return;
    _checked = true;

    try {
      final info = await PackageInfo.fromPlatform();
      final currentCode = int.tryParse(info.buildNumber) ?? 1;

      final dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 8)));
      final res = await dio.get<Map<String, dynamic>>(_versionJsonUrl);
      final data = res.data;
      if (data == null) return;

      final remoteCode = (data['versionCode'] as num?)?.toInt() ?? 0;
      final versionName = (data['versionName'] ?? '') as String;
      final apkUrl = (data['apkUrl'] ?? '') as String;
      final notes = (data['notes'] ?? '') as String;

      if (remoteCode <= currentCode || apkUrl.isEmpty) return;
      if (!context.mounted) return;

      final download = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Update available ($versionName)'),
          content: Text(
            '${notes.isNotEmpty ? '$notes\n\n' : ''}Download the new APK and tap Install when prompted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Later'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Download'),
            ),
          ],
        ),
      );

      if (download != true || !context.mounted) return;

      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/shortlist-update.apk';
      await dio.download(apkUrl, filePath);
      await OpenFilex.open(filePath);
    } catch (_) {
      // Offline or no GitHub Release published yet.
    }
  }
}
