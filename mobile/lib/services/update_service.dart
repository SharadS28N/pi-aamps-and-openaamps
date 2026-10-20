import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateInfo {
  final String version;
  final int buildNumber;
  final String releaseNotes;
  final String downloadUrl;
  final bool isMandatory;

  const UpdateInfo({
    required this.version,
    required this.buildNumber,
    required this.releaseNotes,
    required this.downloadUrl,
    this.isMandatory = false,
  });
}

class UpdateService extends ChangeNotifier {
  static final UpdateService instance = UpdateService._internal();
  UpdateService._internal();

  static const String currentVersion = '1.2.7';
  static const int currentBuildNumber = 23;
  static const String canonicalPackage = 'com.aamps.openaamps';

  static const MethodChannel _installerChannel =
      MethodChannel('com.openaamps.open_aamps/app_installer');

  static const String _prefDismissedVersion = 'openaamps_dismissed_update_version';
  static const String _prefAutoCheck = 'openaamps_auto_check_updates';

  bool _autoCheckUpdates = true;
  String? _dismissedVersion;
  UpdateInfo? _latestAvailableUpdate;
  bool _isChecking = false;

  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  String _downloadStatusText = '';

  bool get autoCheckUpdates => _autoCheckUpdates;
  String? get dismissedVersion => _dismissedVersion;
  UpdateInfo? get latestAvailableUpdate => _latestAvailableUpdate;
  bool get isChecking => _isChecking;
  bool get isDownloading => _isDownloading;
  double get downloadProgress => _downloadProgress;
  String get downloadStatusText => _downloadStatusText;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _autoCheckUpdates = prefs.getBool(_prefAutoCheck) ?? true;
    _dismissedVersion = prefs.getString(_prefDismissedVersion);
    notifyListeners();
  }

  Future<void> setAutoCheckUpdates(bool enabled) async {
    _autoCheckUpdates = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefAutoCheck, enabled);
    notifyListeners();
  }

  Future<void> dismissVersion(String version) async {
    _dismissedVersion = version;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefDismissedVersion, version);
    notifyListeners();
  }

  Future<void> clearDismissedVersion() async {
    _dismissedVersion = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefDismissedVersion);
    notifyListeners();
  }

  bool isVersionDismissed(String version) {
    return _dismissedVersion == version;
  }

  Future<bool> canRequestPackageInstalls() async {
    if (!Platform.isAndroid) return true;
    try {
      final res = await _installerChannel.invokeMethod<bool>('canRequestPackageInstalls');
      return res ?? true;
    } catch (_) {
      return true;
    }
  }

  Future<void> openUnknownAppSourcesSettings() async {
    if (!Platform.isAndroid) return;
    try {
      await _installerChannel.invokeMethod('openUnknownAppSourcesSettings');
    } catch (_) {}
  }

  Future<bool> installApk(String filePath) async {
    if (!Platform.isAndroid) return false;
    try {
      final res = await _installerChannel.invokeMethod<bool>('installApk', {'filePath': filePath});
      return res ?? false;
    } catch (e) {
      debugPrint('[UpdateService] installApk error: $e');
      return false;
    }
  }

  /// Checks for available update.
  Future<UpdateInfo?> checkForUpdate({bool userInitiated = false}) async {
    _isChecking = true;
    notifyListeners();

    try {
      final url = Uri.parse(
        'https://api.github.com/repos/SharadS28N/pi-aamps-and-openaamps/releases/latest',
      );

      final resp = await http.get(url, headers: {
        'Accept': 'application/vnd.github.v3+json',
        'User-Agent': 'OpenAamps-App',
      }).timeout(const Duration(seconds: 5));

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        final tagName = (data['tag_name'] as String? ?? '').replaceAll('v', '').trim();
        final body = data['body'] as String? ?? 'Performance optimizations, dynamic player styles, and bug fixes.';

        String apkDownload = 'https://github.com/SharadS28N/pi-aamps-and-openaamps/releases/latest';
        final assets = data['assets'] as List<dynamic>?;
        if (assets != null) {
          for (final asset in assets) {
            final name = asset['name'] as String? ?? '';
            if (name.endsWith('.apk')) {
              apkDownload = asset['browser_download_url'] as String? ?? apkDownload;
              break;
            }
          }
        }

        if (tagName.isNotEmpty && _isNewerVersion(tagName, currentVersion)) {
          final info = UpdateInfo(
            version: tagName,
            buildNumber: currentBuildNumber + 1,
            releaseNotes: body,
            downloadUrl: apkDownload,
          );
          _latestAvailableUpdate = info;

          if (!userInitiated && isVersionDismissed(tagName)) {
            return null;
          }

          return info;
        }
      }
    } catch (e) {
      debugPrint('[UpdateService] Update check handled: $e');
    } finally {
      _isChecking = false;
      notifyListeners();
    }

    return null;
  }

  bool _isNewerVersion(String candidate, String current) {
    try {
      final cParts = candidate.split('.').map((p) => int.tryParse(p) ?? 0).toList();
      final currParts = current.split('.').map((p) => int.tryParse(p) ?? 0).toList();

      for (int i = 0; i < 3; i++) {
        final c = i < cParts.length ? cParts[i] : 0;
        final cur = i < currParts.length ? currParts[i] : 0;
        if (c > cur) return true;
        if (c < cur) return false;
      }
    } catch (_) {}
    return false;
  }

  /// Downloads the APK and triggers the Android package installer directly
  Future<void> downloadAndInstallApk({
    required BuildContext context,
    required UpdateInfo info,
    required StateSetter setModalState,
    required VoidCallback onFinished,
  }) async {
    if (!Platform.isAndroid) {
      final uri = Uri.parse(info.downloadUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      onFinished();
      return;
    }

    _isDownloading = true;
    _downloadProgress = 0.0;
    _downloadStatusText = 'Connecting to download server...';
    setModalState(() {});

    try {
      String apkUrl = info.downloadUrl;
      if (!apkUrl.toLowerCase().endsWith('.apk')) {
        apkUrl = 'https://github.com/SharadS28N/pi-aamps-and-openaamps/releases/download/v${info.version}/OpenAamps-release.apk';
      }

      final client = http.Client();
      final request = http.Request('GET', Uri.parse(apkUrl));
      request.headers['User-Agent'] = 'OpenAamps-App';
      final response = await client.send(request);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final totalBytes = response.contentLength ?? 0;
        int receivedBytes = 0;

        final dir = await getTemporaryDirectory();
        final apkFile = File('${dir.path}/openaamps-v${info.version}.apk');
        if (await apkFile.exists()) {
          await apkFile.delete();
        }

        final sink = apkFile.openWrite();
        await response.stream.listen(
          (chunk) {
            receivedBytes += chunk.length;
            sink.add(chunk);
            if (totalBytes > 0) {
              _downloadProgress = (receivedBytes / totalBytes).clamp(0.0, 1.0);
              final mbReceived = (receivedBytes / (1024 * 1024)).toStringAsFixed(1);
              final mbTotal = (totalBytes / (1024 * 1024)).toStringAsFixed(1);
              _downloadStatusText = '$mbReceived MB of $mbTotal MB (${(_downloadProgress * 100).toInt()}%)';
            } else {
              final mbReceived = (receivedBytes / (1024 * 1024)).toStringAsFixed(1);
              _downloadStatusText = '$mbReceived MB downloaded';
            }
            setModalState(() {});
          },
          cancelOnError: true,
        ).asFuture();

        await sink.flush();
        await sink.close();

        _downloadStatusText = 'Verifying and preparing package installer...';
        setModalState(() {});

        final canInstall = await canRequestPackageInstalls();
        if (!canInstall && context.mounted) {
          final granted = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (ctx) => AlertDialog(
              backgroundColor: const Color(0xFF1E1E22),
              title: const Text('Permission Required', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              content: const Text(
                'To install this update directly from OpenAamps, please enable "Allow from this source" in Android system settings.',
                style: TextStyle(color: Color(0xFFD4D4D8)),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
                  onPressed: () {
                    openUnknownAppSourcesSettings();
                    Navigator.pop(ctx, true);
                  },
                  child: const Text('Open Settings', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );

          if (granted != true) {
            onFinished();
            return;
          }
        }

        final success = await installApk(apkFile.path);
        if (!success) {
          final uri = Uri.parse(info.downloadUrl);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          }
        }
      } else {
        final uri = Uri.parse(info.downloadUrl);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      }
    } catch (e) {
      debugPrint('[UpdateService] Download failed, opening browser: $e');
      final uri = Uri.parse(info.downloadUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } finally {
      _isDownloading = false;
      onFinished();
    }
  }

  /// Presents a gentle, non-intrusive update sheet that directly installs the APK on Android.
  void showUpdatePrompt(BuildContext context, UpdateInfo info) {
    showModalBottomSheet(
      context: context,
      isDismissible: !_isDownloading,
      enableDrag: !_isDownloading,
      backgroundColor: const Color(0xFF161618),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.system_update_rounded, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Update Available (v${info.version})',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Current version: v$currentVersion',
                                style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF202022),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Text(
                        info.releaseNotes,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFFD4D4D8), fontSize: 13, height: 1.4),
                      ),
                    ),
                    const SizedBox(height: 20),

                    if (_isDownloading) ...[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _downloadStatusText.isEmpty ? 'Downloading update...' : _downloadStatusText,
                                style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
                              ),
                              Text(
                                '${(_downloadProgress * 100).toInt()}%',
                                style: const TextStyle(color: Color(0xFF1DB954), fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: _downloadProgress > 0 ? _downloadProgress : null,
                              backgroundColor: Colors.white10,
                              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1DB954)),
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      // Download & Install Button
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(23)),
                          ),
                          onPressed: () {
                            downloadAndInstallApk(
                              context: modalContext,
                              info: info,
                              setModalState: setModalState,
                              onFinished: () {
                                if (modalContext.mounted) {
                                  Navigator.pop(modalContext);
                                }
                              },
                            );
                          },
                          child: const Text('Download & Install Update', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text(
                              'Remind Later',
                              style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 13),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              dismissVersion(info.version);
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Update notification muted for v${info.version}.'),
                                  backgroundColor: const Color(0xFF222222),
                                ),
                              );
                            },
                            child: const Text(
                              "Don't show again for this version",
                              style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
