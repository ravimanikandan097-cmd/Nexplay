import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  runApp(const NexPlayApp());
}

class AppSettings {
  String themeMode; // 'system', 'light', 'dark'
  bool highContrastDark;
  int seedColorValue;
  String viewMode; // 'tree', 'folders', 'videos'
  bool isGridLayout;
  String sortBy; // 'title', 'duration', 'date', 'size', 'location'
  bool sortAscending;

  // Quick Settings Fields
  bool fieldDuration;
  bool fieldFolderDuration;
  bool fieldExtension;
  bool fieldPath;
  bool fieldPlayedProgress;
  bool fieldResolution;
  bool fieldSize;
  bool fieldThumbnail;

  // Player & Audio Settings
  double defaultSpeed;
  int defaultResizeIndex;
  String defaultOrientation; // 'auto', 'landscape', 'portrait'
  bool autoPlayNext;
  bool resumePlayback;
  bool allowVolumeBoost;

  // Gesture Settings
  bool brightnessGesture;
  bool volumeGesture;
  bool seekGesture;
  bool speedUpOnLongPress;
  bool pinchToZoom;

  // Subtitle Settings
  double subtitleSize;
  int subtitleColorValue;
  double subtitleBottomPadding;

  AppSettings({
    this.themeMode = 'system',
    this.highContrastDark = false,
    this.seedColorValue = 0xFF006A63,
    this.viewMode = 'folders',
    this.isGridLayout = false,
    this.sortBy = 'title',
    this.sortAscending = true,
    this.fieldDuration = true,
    this.fieldFolderDuration = true,
    this.fieldExtension = false,
    this.fieldPath = true,
    this.fieldPlayedProgress = true,
    this.fieldResolution = false,
    this.fieldSize = false,
    this.fieldThumbnail = true,
    this.defaultSpeed = 1.0,
    this.defaultResizeIndex = 0,
    this.defaultOrientation = 'auto',
    this.autoPlayNext = true,
    this.resumePlayback = true,
    this.allowVolumeBoost = true,
    this.brightnessGesture = true,
    this.volumeGesture = true,
    this.seekGesture = true,
    this.speedUpOnLongPress = true,
    this.pinchToZoom = true,
    this.subtitleSize = 24.0,
    this.subtitleColorValue = 0xFFFFFFFF,
    this.subtitleBottomPadding = 28.0,
  });

  AppSettings copy() => AppSettings.fromJson(toJson());

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode,
        'highContrastDark': highContrastDark,
        'seedColorValue': seedColorValue,
        'viewMode': viewMode,
        'isGridLayout': isGridLayout,
        'sortBy': sortBy,
        'sortAscending': sortAscending,
        'fieldDuration': fieldDuration,
        'fieldFolderDuration': fieldFolderDuration,
        'fieldExtension': fieldExtension,
        'fieldPath': fieldPath,
        'fieldPlayedProgress': fieldPlayedProgress,
        'fieldResolution': fieldResolution,
        'fieldSize': fieldSize,
        'fieldThumbnail': fieldThumbnail,
        'defaultSpeed': defaultSpeed,
        'defaultResizeIndex': defaultResizeIndex,
        'defaultOrientation': defaultOrientation,
        'autoPlayNext': autoPlayNext,
        'resumePlayback': resumePlayback,
        'allowVolumeBoost': allowVolumeBoost,
        'brightnessGesture': brightnessGesture,
        'volumeGesture': volumeGesture,
        'seekGesture': seekGesture,
        'speedUpOnLongPress': speedUpOnLongPress,
        'pinchToZoom': pinchToZoom,
        'subtitleSize': subtitleSize,
        'subtitleColorValue': subtitleColorValue,
        'subtitleBottomPadding': subtitleBottomPadding,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        themeMode: json['themeMode'] as String? ?? 'system',
        highContrastDark: json['highContrastDark'] as bool? ?? false,
        seedColorValue:
            (json['seedColorValue'] as num?)?.toInt() ?? 0xFF006A63,
        viewMode: json['viewMode'] as String? ?? 'folders',
        isGridLayout: json['isGridLayout'] as bool? ?? false,
        sortBy: json['sortBy'] as String? ?? 'title',
        sortAscending: json['sortAscending'] as bool? ?? true,
        fieldDuration: json['fieldDuration'] as bool? ?? true,
        fieldFolderDuration: json['fieldFolderDuration'] as bool? ?? true,
        fieldExtension: json['fieldExtension'] as bool? ?? false,
        fieldPath: json['fieldPath'] as bool? ?? true,
        fieldPlayedProgress: json['fieldPlayedProgress'] as bool? ?? true,
        fieldResolution: json['fieldResolution'] as bool? ?? false,
        fieldSize: json['fieldSize'] as bool? ?? false,
        fieldThumbnail: json['fieldThumbnail'] as bool? ?? true,
        defaultSpeed: (json['defaultSpeed'] as num?)?.toDouble() ?? 1.0,
        defaultResizeIndex:
            (json['defaultResizeIndex'] as num?)?.toInt() ?? 0,
        defaultOrientation: json['defaultOrientation'] as String? ?? 'auto',
        autoPlayNext: json['autoPlayNext'] as bool? ?? true,
        resumePlayback: json['resumePlayback'] as bool? ?? true,
        allowVolumeBoost: json['allowVolumeBoost'] as bool? ?? true,
        brightnessGesture: json['brightnessGesture'] as bool? ?? true,
        volumeGesture: json['volumeGesture'] as bool? ?? true,
        seekGesture: json['seekGesture'] as bool? ?? true,
        speedUpOnLongPress: json['speedUpOnLongPress'] as bool? ?? true,
        pinchToZoom: json['pinchToZoom'] as bool? ?? true,
        subtitleSize: (json['subtitleSize'] as num?)?.toDouble() ?? 24.0,
        subtitleColorValue:
            (json['subtitleColorValue'] as num?)?.toInt() ?? 0xFFFFFFFF,
        subtitleBottomPadding:
            (json['subtitleBottomPadding'] as num?)?.toDouble() ?? 28.0,
      );
}

class VideoItem {
  final String title;
  final String source;
  final bool isNetwork;
  final int addedAt;
  final int lastPositionMs;
  final int durationMs;
  final int sizeBytes;
  final String resolution;

  VideoItem({
    required this.title,
    required this.source,
    this.isNetwork = false,
    int? addedAt,
    this.lastPositionMs = 0,
    this.durationMs = 0,
    this.sizeBytes = 0,
    this.resolution = '',
  }) : addedAt = addedAt ?? DateTime.now().millisecondsSinceEpoch;

  String get displayTitle {
    final dot = title.lastIndexOf('.');
    if (!isNetwork && dot > 0) {
      return title.substring(0, dot);
    }
    return title;
  }

  String get extensionBadge {
    if (isNetwork) return 'URL';
    final dot = title.lastIndexOf('.');
    if (dot != -1 && dot < title.length - 1) {
      return title.substring(dot + 1).toUpperCase();
    }
    return 'MP4';
  }

  String get folderName {
    if (isNetwork) return 'Network Streams';
    final normalized = source.replaceAll('\\', '/');
    final parts = normalized.split('/');
    if (parts.length >= 2 && parts[parts.length - 2].isNotEmpty) {
      return parts[parts.length - 2];
    }
    return 'Internal Storage';
  }

  String get parentPath {
    if (isNetwork) return 'Network / Stream URL';
    final normalized = source.replaceAll('\\', '/');
    final idx = normalized.lastIndexOf('/');
    if (idx > 0) {
      final folderFull = normalized.substring(0, idx);
      final parentIdx = folderFull.lastIndexOf('/');
      if (parentIdx > 0) {
        return folderFull.substring(0, parentIdx);
      }
      return folderFull;
    }
    return '/storage/emulated/0';
  }

  String get fullFolderPath {
    if (isNetwork) return 'Network / Stream URL';
    final normalized = source.replaceAll('\\', '/');
    final idx = normalized.lastIndexOf('/');
    if (idx > 0) return normalized.substring(0, idx);
    return '/storage/emulated/0';
  }

  VideoItem copyWith({
    int? lastPositionMs,
    int? durationMs,
    int? sizeBytes,
    String? resolution,
  }) {
    return VideoItem(
      title: title,
      source: source,
      isNetwork: isNetwork,
      addedAt: addedAt,
      lastPositionMs: lastPositionMs ?? this.lastPositionMs,
      durationMs: durationMs ?? this.durationMs,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      resolution: resolution ?? this.resolution,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'source': source,
        'isNetwork': isNetwork,
        'addedAt': addedAt,
        'lastPositionMs': lastPositionMs,
        'durationMs': durationMs,
        'sizeBytes': sizeBytes,
        'resolution': resolution,
      };

  factory VideoItem.fromJson(Map<String, dynamic> json) => VideoItem(
        title: json['title'] as String? ?? 'Untitled Video',
        source: json['source'] as String? ?? '',
        isNetwork: json['isNetwork'] as bool? ?? false,
        addedAt: (json['addedAt'] as num?)?.toInt() ?? 0,
        lastPositionMs: (json['lastPositionMs'] as num?)?.toInt() ?? 0,
        durationMs: (json['durationMs'] as num?)?.toInt() ?? 0,
        sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
        resolution: json['resolution'] as String? ?? '',
      );
}

class NetworkConnection {
  final String protocol; // 'SMB', 'FTP', 'WEBDAV'
  final String name;
  final String host;
  final String port;
  final String path;
  final String username;
  final String password;

  NetworkConnection({
    required this.protocol,
    required this.name,
    required this.host,
    required this.port,
    required this.path,
    required this.username,
    required this.password,
  });

  String get builtUrl {
    final scheme = protocol.toLowerCase();
    final cleanHost = host.trim();
    final cleanPort = port.trim().isNotEmpty ? ':${port.trim()}' : '';
    final cleanPath = path.trim().startsWith('/')
        ? path.trim()
        : (path.trim().isNotEmpty ? '/${path.trim()}' : '');
    final auth = username.trim().isNotEmpty
        ? '${Uri.encodeComponent(username.trim())}:${Uri.encodeComponent(password)}@'
        : '';
    return '$scheme://$auth$cleanHost$cleanPort$cleanPath';
  }

  Map<String, dynamic> toJson() => {
        'protocol': protocol,
        'name': name,
        'host': host,
        'port': port,
        'path': path,
        'username': username,
        'password': password,
      };

  factory NetworkConnection.fromJson(Map<String, dynamic> json) =>
      NetworkConnection(
        protocol: json['protocol'] as String? ?? 'SMB',
        name: json['name'] as String? ?? 'Server',
        host: json['host'] as String? ?? '',
        port: json['port'] as String? ?? '445',
        path: json['path'] as String? ?? '',
        username: json['username'] as String? ?? '',
        password: json['password'] as String? ?? '',
      );
}

class NexPlayApp extends StatefulWidget {
  const NexPlayApp({super.key});

  @override
  State<NexPlayApp> createState() => _NexPlayAppState();
}

class _NexPlayAppState extends State<NexPlayApp> {
  AppSettings _settings = AppSettings();
  List<VideoItem> _library = [];
  List<NetworkConnection> _connections = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final settingsRaw = prefs.getString('nexplay_m3_settings');
    final libraryRaw = prefs.getString('nexplay_m3_library');
    final connRaw = prefs.getString('nexplay_m3_connections');

    setState(() {
      if (settingsRaw != null) {
        try {
          _settings = AppSettings.fromJson(
            jsonDecode(settingsRaw) as Map<String, dynamic>,
          );
        } catch (_) {}
      }
      if (libraryRaw != null) {
        try {
          final decoded = jsonDecode(libraryRaw) as List<dynamic>;
          _library = decoded
              .map((e) => VideoItem.fromJson(e as Map<String, dynamic>))
              .where((v) => v.source.isNotEmpty)
              .toList();
        } catch (_) {}
      }
      if (connRaw != null) {
        try {
          final decoded = jsonDecode(connRaw) as List<dynamic>;
          _connections = decoded
              .map((e) => NetworkConnection.fromJson(e as Map<String, dynamic>))
              .toList();
        } catch (_) {}
      }
      _loaded = true;
    });
  }

  Future<void> _saveSettings(AppSettings updated) async {
    setState(() => _settings = updated);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('nexplay_m3_settings', jsonEncode(updated.toJson()));
  }

  Future<void> _saveLibrary(List<VideoItem> updated) async {
    setState(() => _library = updated);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'nexplay_m3_library',
      jsonEncode(updated.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _saveConnections(List<NetworkConnection> updated) async {
    setState(() => _connections = updated);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'nexplay_m3_connections',
      jsonEncode(updated.map((e) => e.toJson()).toList()),
    );
  }

  ThemeMode get _themeMode {
    switch (_settings.themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  @override
  Widget build(BuildContext context) {
    final seed = Color(_settings.seedColorValue);

    final lightScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
    );

    final baseDarkScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    );

    final darkScheme = _settings.highContrastDark
        ? baseDarkScheme.copyWith(
            surface: Colors.black,
            surfaceContainerLowest: Colors.black,
            surfaceContainerLow: const Color(0xFF0A0A0A),
            surfaceContainer: const Color(0xFF121212),
          )
        : baseDarkScheme;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NexPlay',
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: lightScheme,
        scaffoldBackgroundColor: lightScheme.surfaceContainerLowest,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: darkScheme,
        scaffoldBackgroundColor:
            _settings.highContrastDark ? Colors.black : darkScheme.surface,
      ),
      home: _loaded
          ? NexPlayShell(
              settings: _settings,
              library: _library,
              connections: _connections,
              onSettingsChanged: _saveSettings,
              onLibraryChanged: _saveLibrary,
              onConnectionsChanged: _saveConnections,
            )
          : const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
    );
  }
}

class NexPlayShell extends StatefulWidget {
  final AppSettings settings;
  final List<VideoItem> library;
  final List<NetworkConnection> connections;
  final ValueChanged<AppSettings> onSettingsChanged;
  final ValueChanged<List<VideoItem>> onLibraryChanged;
  final ValueChanged<List<NetworkConnection>> onConnectionsChanged;

  const NexPlayShell({
    super.key,
    required this.settings,
    required this.library,
    required this.connections,
    required this.onSettingsChanged,
    required this.onLibraryChanged,
    required this.onConnectionsChanged,
  });

  @override
  State<NexPlayShell> createState() => _NexPlayShellState();
}

class _NexPlayShellState extends State<NexPlayShell> {
  int _bottomTab = 0; // 0: Home, 1: Network
  bool _isSearching = false;
  String _searchQuery = '';
  String? _openedFolder;
  bool _hasFolderPermission = false;
  bool _hasNotificationPermission = false;
  bool _permanentlyDenied = false;
  bool _isScanning = false;

  static const _videoExts = [
    '.mp4',
    '.mkv',
    '.avi',
    '.mov',
    '.webm',
    '.flv',
    '.wmv',
    '.m4v',
    '.3gp',
    '.ts',
    '.mts',
    '.m2ts',
    '.vob',
    '.mpg',
    '.mpeg',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _requestAllPermissionsAndScan();
    });
  }

  Future<void> _requestNotificationOnly() async {
    if (!Platform.isAndroid) return;
    final status = await Permission.notification.request();
    if (!mounted) return;
    setState(() => _hasNotificationPermission = status.isGranted);
    if (status.isPermanentlyDenied) {
      await openAppSettings();
    }
  }

  Future<void> _requestAllPermissionsAndScan({bool askAllFiles = false}) async {
    if (!Platform.isAndroid) {
      setState(() {
        _hasFolderPermission = true;
        _hasNotificationPermission = true;
      });
      return;
    }

    final notifStatus = await Permission.notification.request();
    final videoStatus = await Permission.videos.request();
    final storageStatus = await Permission.storage.request();

    bool folderGranted = videoStatus.isGranted || storageStatus.isGranted;

    if (!folderGranted && askAllFiles) {
      final manageStatus = await Permission.manageExternalStorage.request();
      folderGranted = manageStatus.isGranted;
    }

    final permDenied =
        videoStatus.isPermanentlyDenied && storageStatus.isPermanentlyDenied;

    if (!mounted) return;
    setState(() {
      _hasNotificationPermission = notifStatus.isGranted;
      _hasFolderPermission = folderGranted;
      _permanentlyDenied = permDenied;
    });

    if (folderGranted) {
      await _scanDeviceFolders();
    }
  }

  Future<void> _scanDirectorySafe(Directory dir, List<File> found) async {
    try {
      final entities = dir.listSync(followLinks: false);
      for (final entity in entities) {
        final path = entity.path;
        final name = path.split('/').last;
        if (name.startsWith('.')) continue;
        if (entity is Directory) {
          if (name == 'Android' && dir.path == '/storage/emulated/0') continue;
          await _scanDirectorySafe(entity, found);
        } else if (entity is File) {
          final lower = name.toLowerCase();
          if (_videoExts.any((ext) => lower.endsWith(ext))) {
            found.add(entity);
          }
        }
      }
    } catch (_) {}
  }

  Future<void> _scanDeviceFolders() async {
    if (_isScanning) return;
    setState(() => _isScanning = true);

    try {
      final rootDir = Directory('/storage/emulated/0');
      if (!rootDir.existsSync()) {
        setState(() => _isScanning = false);
        return;
      }

      final foundFiles = <File>[];
      await _scanDirectorySafe(rootDir, foundFiles);

      final existingMap = {
        for (final item in widget.library) item.source: item,
      };

      final merged = <VideoItem>[];

      for (final item in widget.library) {
        if (item.isNetwork) {
          merged.add(item);
        }
      }

      for (final file in foundFiles) {
        final path = file.path;
        final existing = existingMap[path];
        if (existing != null) {
          merged.add(existing);
        } else {
          int bytes = 0;
          int modifiedMs = DateTime.now().millisecondsSinceEpoch;
          try {
            final stat = file.statSync();
            bytes = stat.size;
            modifiedMs = stat.modified.millisecondsSinceEpoch;
          } catch (_) {}
          merged.add(
            VideoItem(
              title: path.split('/').last,
              source: path,
              addedAt: modifiedMs,
              sizeBytes: bytes,
            ),
          );
        }
      }

      widget.onLibraryChanged(merged);
    } finally {
      if (mounted) {
        setState(() => _isScanning = false);
      }
    }
  }

  Future<void> _pickLocalVideos() async {
    final files = await FilePicker.pickFiles(type: FileType.video);
    if (files.isEmpty) return;

    final updated = List<VideoItem>.from(widget.library);
    int targetIndex = 0;

    for (final file in files) {
      final path = file.path;
      if (path == null) continue;
      int bytes = 0;
      try {
        final f = File(path);
        if (f.existsSync()) bytes = f.lengthSync();
      } catch (_) {}

      final existingIdx = updated.indexWhere((v) => v.source == path);
      if (existingIdx != -1) {
        targetIndex = existingIdx;
      } else {
        updated.insert(
          0,
          VideoItem(
            title: file.name,
            source: path,
            sizeBytes: bytes,
          ),
        );
        targetIndex = 0;
      }
    }

    widget.onLibraryChanged(updated);
    if (updated.isNotEmpty) {
      _openPlayer(updated, targetIndex);
    }
  }

  Future<void> _playNetworkUrl(String rawUrl, {String? customTitle}) async {
    final url = rawUrl.trim();
    if (url.isEmpty) return;

    final segments = Uri.tryParse(url)?.pathSegments ?? [];
    final title = (customTitle != null && customTitle.trim().isNotEmpty)
        ? customTitle.trim()
        : (segments.isNotEmpty && segments.last.isNotEmpty)
            ? segments.last
            : 'Network Stream';

    final updated = List<VideoItem>.from(widget.library);
    final existingIdx = updated.indexWhere((v) => v.source == url);
    int targetIndex = 0;
    if (existingIdx != -1) {
      targetIndex = existingIdx;
    } else {
      updated.insert(
        0,
        VideoItem(title: title, source: url, isNetwork: true),
      );
      targetIndex = 0;
    }
    widget.onLibraryChanged(updated);
    _openPlayer(updated, targetIndex);
  }

  void _openPlayer(List<VideoItem> queue, int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NexPlayerScreen(
          videos: queue,
          initialIndex: index,
          settings: widget.settings,
          onSettingsUpdated: widget.onSettingsChanged,
          onMetadataUpdated: (source, posMs, durMs, res) {
            final updated = widget.library.map((item) {
              if (item.source == source) {
                return item.copyWith(
                  lastPositionMs: posMs,
                  durationMs: durMs > 0 ? durMs : item.durationMs,
                  resolution: res.isNotEmpty ? res : item.resolution,
                );
              }
              return item;
            }).toList();
            widget.onLibraryChanged(updated);
          },
        ),
      ),
    );
  }

  void _openQuickSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => QuickSettingsSheet(
        settings: widget.settings,
        onApply: (updated) {
          widget.onSettingsChanged(updated);
          if (updated.viewMode != 'folders') {
            setState(() => _openedFolder = null);
          }
        },
      ),
    );
  }

  void _openSettingsScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          settings: widget.settings,
          connections: widget.connections,
          hasFolderPermission: _hasFolderPermission,
          hasNotificationPermission: _hasNotificationPermission,
          onSettingsChanged: widget.onSettingsChanged,
          onConnectionsChanged: widget.onConnectionsChanged,
          onRequestNotificationPermission: _requestNotificationOnly,
          onRescanFolders: () => _requestAllPermissionsAndScan(askAllFiles: true),
          onClearHistory: () {
            final cleared = widget.library
                .map((v) => v.copyWith(lastPositionMs: 0))
                .toList();
            widget.onLibraryChanged(cleared);
          },
          onClearLibrary: () {
            widget.onLibraryChanged([]);
            setState(() => _openedFolder = null);
          },
        ),
      ),
    );
  }

  void _openAddConnectionScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddConnectionScreen(
          onSave: (conn) {
            final updated = List<NetworkConnection>.from(widget.connections)
              ..insert(0, conn);
            widget.onConnectionsChanged(updated);
          },
        ),
      ),
    );
  }

  Future<void> _showDirectUrlDialog() async {
    final ctrl = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Stream Video URL'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'https://example.com/video.mp4',
            labelText: 'Stream Link (MP4 / MKV / HLS / DASH / RTSP)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('Play'),
          ),
        ],
      ),
    );
    if (url != null && url.trim().isNotEmpty) {
      _playNetworkUrl(url);
    }
  }

  List<VideoItem> _sortedAndFilteredVideos({String? folder}) {
    var list = widget.library.where((v) {
      if (folder != null && v.folderName != folder) return false;
      if (_searchQuery.isNotEmpty &&
          !v.title.toLowerCase().contains(_searchQuery.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    int cmp;
    list.sort((a, b) {
      switch (widget.settings.sortBy) {
        case 'duration':
          cmp = a.durationMs.compareTo(b.durationMs);
          break;
        case 'date':
          cmp = a.addedAt.compareTo(b.addedAt);
          break;
        case 'size':
          cmp = a.sizeBytes.compareTo(b.sizeBytes);
          break;
        case 'location':
          cmp = a.fullFolderPath
              .toLowerCase()
              .compareTo(b.fullFolderPath.toLowerCase());
          break;
        case 'title':
        default:
          cmp = a.displayTitle
              .toLowerCase()
              .compareTo(b.displayTitle.toLowerCase());
      }
      return widget.settings.sortAscending ? cmp : -cmp;
    });
    return list;
  }

  String _formatDuration(int ms) {
    if (ms <= 0) return '00:00';
    final d = Duration(milliseconds: ms);
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  String _formatSize(int bytes) {
    if (bytes <= 0) return '';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  Widget _buildPermissionPrompt(ColorScheme cs) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cs.primaryContainer.withValues(alpha: 0.4),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.folder_open_rounded,
                size: 56,
                color: cs.primary,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Permissions Required',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Allow NexPlay to access your video folders and notifications.',
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () async {
                if (_permanentlyDenied) {
                  await openAppSettings();
                } else {
                  await _requestAllPermissionsAndScan(askAllFiles: true);
                }
              },
              icon: const Icon(Icons.lock_open_rounded),
              label: Text(
                _permanentlyDenied
                    ? 'Open App Settings'
                    : 'Allow Permissions',
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _pickLocalVideos,
              icon: const Icon(Icons.video_file_outlined),
              label: const Text('Pick Video Manually'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaChips(VideoItem item, ColorScheme cs) {
    final s = widget.settings;
    final chips = <String>[];
    if (s.fieldExtension) chips.add(item.extensionBadge);
    if (s.fieldResolution && item.resolution.isNotEmpty) {
      chips.add(item.resolution);
    }
    if (s.fieldSize && item.sizeBytes > 0) {
      chips.add(_formatSize(item.sizeBytes));
    }
    if (chips.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: chips
            .map(
              (text) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: cs.secondaryContainer.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: cs.onSecondaryContainer,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildVideoThumbnail(VideoItem item, ColorScheme cs,
      {bool isGrid = false}) {
    final s = widget.settings;
    final progress = (item.durationMs > 0 && item.lastPositionMs > 0)
        ? (item.lastPositionMs / item.durationMs).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      width: isGrid ? double.infinity : 118,
      height: isGrid ? null : 68,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: Icon(
              item.isNetwork
                  ? Icons.wifi_tethering_rounded
                  : Icons.movie_rounded,
              color: cs.primary.withValues(alpha: 0.8),
              size: isGrid ? 38 : 30,
            ),
          ),
          if (s.fieldDuration && item.durationMs > 0)
            Positioned(
              right: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  _formatDuration(item.durationMs),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          if (s.fieldPlayedProgress && progress > 0.02 && progress < 0.96)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 3.5,
                backgroundColor: Colors.black38,
                valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildVideosView(List<VideoItem> videos, ColorScheme cs) {
    final s = widget.settings;

    if (!_hasFolderPermission && videos.isEmpty) {
      return _buildPermissionPrompt(cs);
    }

    if (_isScanning && videos.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 14),
            Text('Scanning device folders for videos...'),
          ],
        ),
      );
    }

    if (videos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.video_library_outlined,
                size: 72,
                color: cs.primary.withValues(alpha: 0.45),
              ),
              const SizedBox(height: 16),
              Text(
                _searchQuery.isNotEmpty
                    ? 'No matching videos found'
                    : 'No videos found in folders',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.tonalIcon(
                onPressed: () =>
                    _requestAllPermissionsAndScan(askAllFiles: true),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Scan Folders Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (s.isGridLayout) {
      return RefreshIndicator(
        onRefresh: _scanDeviceFolders,
        child: GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 16,
            childAspectRatio: 1.15,
          ),
          itemCount: videos.length,
          itemBuilder: (context, index) {
            final item = videos[index];
            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _openPlayer(videos, index),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (s.fieldThumbnail)
                    Expanded(
                      child: _buildVideoThumbnail(item, cs, isGrid: true),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    item.displayTitle,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _scanDeviceFolders,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 96),
        itemCount: videos.length,
        itemBuilder: (context, index) {
          final item = videos[index];
          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => _openPlayer(videos, index),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (s.fieldThumbnail) ...[
                    _buildVideoThumbnail(item, cs),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.displayTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        if (s.fieldPath) ...[
                          const SizedBox(height: 3),
                          Text(
                            item.fullFolderPath,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: cs.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                        _buildMetaChips(item, cs),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFoldersOrTreeView(ColorScheme cs) {
    final s = widget.settings;

    if (_openedFolder != null) {
      final folderVideos = _sortedAndFilteredVideos(folder: _openedFolder);
      return _buildVideosView(folderVideos, cs);
    }

    final allVideos = _sortedAndFilteredVideos();
    if (allVideos.isEmpty) {
      return _buildVideosView(allVideos, cs);
    }

    final Map<String, List<VideoItem>> grouped = {};
    for (final v in allVideos) {
      grouped.putIfAbsent(v.folderName, () => []).add(v);
    }
    final folderNames = grouped.keys.toList();
    if (s.sortBy == 'title') {
      folderNames.sort((a, b) {
        final cmp = a.toLowerCase().compareTo(b.toLowerCase());
        return s.sortAscending ? cmp : -cmp;
      });
    }

    if (s.viewMode == 'tree') {
      return RefreshIndicator(
        onRefresh: _scanDeviceFolders,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 96),
          itemCount: folderNames.length,
          itemBuilder: (context, index) {
            final folder = folderNames[index];
            final items = grouped[folder]!;
            return Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                initiallyExpanded: true,
                leading: Icon(Icons.folder_rounded, color: cs.primary, size: 30),
                title: Text(
                  folder,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                ),
                subtitle: Text(
                  '${items.length} ${items.length == 1 ? 'Video' : 'Videos'}',
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
                children: items.asMap().entries.map((entry) {
                  final vid = entry.value;
                  return ListTile(
                    contentPadding: const EdgeInsets.only(left: 36, right: 12),
                    leading: Icon(Icons.play_arrow_rounded, color: cs.primary),
                    title: Text(
                      vid.displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: s.fieldDuration && vid.durationMs > 0
                        ? Text(
                            _formatDuration(vid.durationMs),
                            style: const TextStyle(fontSize: 11),
                          )
                        : null,
                    onTap: () => _openPlayer(items, entry.key),
                  );
                }).toList(),
              ),
            );
          },
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _scanDeviceFolders,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 96),
        itemCount: folderNames.length,
        itemBuilder: (context, index) {
          final folder = folderNames[index];
          final items = grouped[folder]!;
          final totalMs = items.fold<int>(0, (sum, v) => sum + v.durationMs);

          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _openedFolder = folder),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
              child: Row(
                children: [
                  SizedBox(
                    width: 82,
                    height: 62,
                    child: Stack(
                      children: [
                        Center(
                          child: Icon(
                            folder == 'Network Streams'
                                ? Icons.cloud_rounded
                                : Icons.folder_rounded,
                            size: 64,
                            color: cs.surfaceContainerHighest,
                          ),
                        ),
                        if (s.fieldFolderDuration && totalMs > 0)
                          Positioned(
                            right: 6,
                            bottom: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.72),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                _formatDuration(totalMs),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          folder,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        if (s.fieldPath) ...[
                          const SizedBox(height: 2),
                          Text(
                            items.first.parentPath,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: cs.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: cs.secondaryContainer.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${items.length} ${items.length == 1 ? 'Video' : 'Videos'}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: cs.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNetworkTab(ColorScheme cs) {
    final streams = widget.library.where((v) => v.isNetwork).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _openAddConnectionScreen,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add connection'),
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton.icon(
              onPressed: _showDirectUrlDialog,
              icon: const Icon(Icons.link_rounded),
              label: const Text('Stream URL'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (widget.connections.isNotEmpty) ...[
          Text(
            'Saved Servers (SMB / FTP / WebDAV)',
            style: TextStyle(
              color: cs.primary,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          ...widget.connections.asMap().entries.map((entry) {
            final idx = entry.key;
            final conn = entry.value;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: cs.secondaryContainer,
                  child: Icon(Icons.dns_rounded, color: cs.onSecondaryContainer),
                ),
                title: Text(
                  conn.name.isNotEmpty ? conn.name : conn.host,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${conn.protocol} • ${conn.host}:${conn.port}${conn.path}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {
                    final updated =
                        List<NetworkConnection>.from(widget.connections)
                          ..removeAt(idx);
                    widget.onConnectionsChanged(updated);
                  },
                ),
                onTap: () => _playNetworkUrl(
                  conn.builtUrl,
                  customTitle: conn.name.isNotEmpty ? conn.name : conn.host,
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
        ],
        if (streams.isNotEmpty) ...[
          Text(
            'Recent Network Streams',
            style: TextStyle(
              color: cs.primary,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          ...streams.asMap().entries.map((entry) {
            final vid = entry.value;
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: cs.secondaryContainer,
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: cs.onSecondaryContainer,
                ),
              ),
              title: Text(
                vid.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                vid.source,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => _openPlayer(streams, entry.key),
            );
          }),
        ],
        if (widget.connections.isEmpty && streams.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 64),
            child: Column(
              children: [
                Icon(
                  Icons.lan_outlined,
                  size: 68,
                  color: cs.primary.withValues(alpha: 0.45),
                ),
                const SizedBox(height: 14),
                const Text(
                  'No network connections yet',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(
                  'Add an SMB, FTP, or WebDAV server or paste a direct video URL.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final allVideos = _sortedAndFilteredVideos();

    return Scaffold(
      appBar: AppBar(
        leading: _openedFolder != null && _bottomTab == 0
            ? Padding(
                padding: const EdgeInsets.all(8.0),
                child: IconButton.filledTonal(
                  icon: const Icon(Icons.arrow_back_rounded, size: 20),
                  onPressed: () => setState(() => _openedFolder = null),
                ),
              )
            : (_isSearching
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () {
                      setState(() {
                        _isSearching = false;
                        _searchQuery = '';
                      });
                    },
                  )
                : null),
        title: _isSearching
            ? TextField(
                autofocus: true,
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: InputDecoration(
                  hintText: 'Search videos...',
                  border: InputBorder.none,
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _searchQuery = ''),
                        )
                      : null,
                ),
              )
            : Text(
                _bottomTab == 1 ? 'Network' : (_openedFolder ?? 'NexPlay'),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 22,
                ),
              ),
        actions: [
          if (_bottomTab == 0 && !_isSearching) ...[
            IconButton(
              icon: _isScanning
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh_rounded),
              tooltip: 'Scan Folders',
              onPressed: () =>
                  _requestAllPermissionsAndScan(askAllFiles: true),
            ),
            IconButton(
              icon: const Icon(Icons.search_rounded),
              tooltip: 'Search',
              onPressed: () => setState(() => _isSearching = true),
            ),
            IconButton(
              icon: const Icon(Icons.dashboard_customize_outlined),
              tooltip: 'Quick Settings',
              onPressed: _openQuickSettings,
            ),
          ],
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: _openSettingsScreen,
          ),
        ],
      ),
      body: Container(
        margin: const EdgeInsets.only(top: 4),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        clipBehavior: Clip.antiAlias,
        child: _bottomTab == 1
            ? _buildNetworkTab(cs)
            : (_isSearching
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 4),
                        child: Text(
                          'Videos (${allVideos.length})',
                          style: TextStyle(
                            color: cs.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Expanded(child: _buildVideosView(allVideos, cs)),
                    ],
                  )
                : (widget.settings.viewMode == 'videos'
                    ? _buildVideosView(allVideos, cs)
                    : _buildFoldersOrTreeView(cs))),
      ),
      floatingActionButton: _bottomTab == 0
          ? FloatingActionButton(
              backgroundColor: cs.primaryContainer,
              foregroundColor: cs.onPrimaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              onPressed: _pickLocalVideos,
              tooltip: 'Open Video File',
              child: const Icon(Icons.play_arrow_rounded, size: 30),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _bottomTab,
        onDestinationSelected: (idx) {
          setState(() {
            _bottomTab = idx;
            _isSearching = false;
            _searchQuery = '';
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_tree_outlined),
            selectedIcon: Icon(Icons.account_tree_rounded),
            label: 'Network',
          ),
        ],
      ),
    );
  }
}

class QuickSettingsSheet extends StatefulWidget {
  final AppSettings settings;
  final ValueChanged<AppSettings> onApply;

  const QuickSettingsSheet({
    super.key,
    required this.settings,
    required this.onApply,
  });

  @override
  State<QuickSettingsSheet> createState() => _QuickSettingsSheetState();
}

class _QuickSettingsSheetState extends State<QuickSettingsSheet> {
  late AppSettings temp;

  @override
  void initState() {
    super.initState();
    temp = widget.settings.copy();
  }

  Widget _sortOption({
    required String id,
    required String label,
    required IconData icon,
    required ColorScheme cs,
  }) {
    final selected = temp.sortBy == id;
    return GestureDetector(
      onTap: () => setState(() => temp.sortBy = id),
      child: Column(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? cs.primary : cs.surfaceContainerHighest,
            ),
            child: Icon(
              icon,
              color: selected ? cs.onPrimary : cs.onSurfaceVariant,
              size: 20,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              color: selected ? cs.primary : cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Quick Settings',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
            const Divider(height: 24),
            const Text(
              'Media view mode',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'tree', label: Text('Tree')),
                  ButtonSegment(value: 'folders', label: Text('Folders')),
                  ButtonSegment(value: 'videos', label: Text('Videos')),
                ],
                selected: {temp.viewMode},
                onSelectionChanged: (v) =>
                    setState(() => temp.viewMode = v.first),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Media Layout',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('List')),
                  ButtonSegment(value: true, label: Text('Grid')),
                ],
                selected: {temp.isGridLayout},
                onSelectionChanged: (v) =>
                    setState(() => temp.isGridLayout = v.first),
              ),
            ),
            const Divider(height: 28),
            const Text(
              'Sort',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _sortOption(
                  id: 'title',
                  label: 'Title',
                  icon: Icons.title_rounded,
                  cs: cs,
                ),
                _sortOption(
                  id: 'duration',
                  label: 'Duration',
                  icon: Icons.straighten_rounded,
                  cs: cs,
                ),
                _sortOption(
                  id: 'date',
                  label: 'Date',
                  icon: Icons.calendar_today_rounded,
                  cs: cs,
                ),
                _sortOption(
                  id: 'size',
                  label: 'Size',
                  icon: Icons.compare_arrows_rounded,
                  cs: cs,
                ),
                _sortOption(
                  id: 'location',
                  label: 'Location',
                  icon: Icons.location_on_outlined,
                  cs: cs,
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: true,
                    icon: Icon(Icons.arrow_upward_rounded, size: 16),
                    label: Text('A-Z'),
                  ),
                  ButtonSegment(
                    value: false,
                    icon: Icon(Icons.arrow_downward_rounded, size: 16),
                    label: Text('Z-A'),
                  ),
                ],
                selected: {temp.sortAscending},
                onSelectionChanged: (v) =>
                    setState(() => temp.sortAscending = v.first),
              ),
            ),
            const Divider(height: 28),
            const Text(
              'Fields',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                FilterChip(
                  label: const Text('Duration'),
                  selected: temp.fieldDuration,
                  onSelected: (v) => setState(() => temp.fieldDuration = v),
                ),
                FilterChip(
                  label: const Text('Folder duration'),
                  selected: temp.fieldFolderDuration,
                  onSelected: (v) =>
                      setState(() => temp.fieldFolderDuration = v),
                ),
                FilterChip(
                  label: const Text('Extension'),
                  selected: temp.fieldExtension,
                  onSelected: (v) => setState(() => temp.fieldExtension = v),
                ),
                FilterChip(
                  label: const Text('Path'),
                  selected: temp.fieldPath,
                  onSelected: (v) => setState(() => temp.fieldPath = v),
                ),
                FilterChip(
                  label: const Text('Played progress'),
                  selected: temp.fieldPlayedProgress,
                  onSelected: (v) =>
                      setState(() => temp.fieldPlayedProgress = v),
                ),
                FilterChip(
                  label: const Text('Resolution'),
                  selected: temp.fieldResolution,
                  onSelected: (v) => setState(() => temp.fieldResolution = v),
                ),
                FilterChip(
                  label: const Text('Size'),
                  selected: temp.fieldSize,
                  onSelected: (v) => setState(() => temp.fieldSize = v),
                ),
                FilterChip(
                  label: const Text('Thumbnail'),
                  selected: temp.fieldThumbnail,
                  onSelected: (v) => setState(() => temp.fieldThumbnail = v),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: () {
                    widget.onApply(temp);
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Done',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class AddConnectionScreen extends StatefulWidget {
  final ValueChanged<NetworkConnection> onSave;

  const AddConnectionScreen({super.key, required this.onSave});

  @override
  State<AddConnectionScreen> createState() => _AddConnectionScreenState();
}

class _AddConnectionScreenState extends State<AddConnectionScreen> {
  String _protocol = 'SMB';
  final _nameCtrl = TextEditingController();
  final _hostCtrl = TextEditingController();
  final _portCtrl = TextEditingController(text: '445');
  final _pathCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  void _onProtocolChanged(String p) {
    setState(() {
      _protocol = p;
      if (p == 'SMB') _portCtrl.text = '445';
      if (p == 'FTP') _portCtrl.text = '21';
      if (p == 'WEBDAV') _portCtrl.text = '80';
    });
  }

  @override
  Widget build(BuildContext context) {
    final canSave = _hostCtrl.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: IconButton.filledTonal(
            icon: const Icon(Icons.close_rounded, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const Text('Add connection'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Protocol',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 10),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'SMB', label: Text('SMB')),
              ButtonSegment(value: 'FTP', label: Text('FTP')),
              ButtonSegment(value: 'WEBDAV', label: Text('WEBDAV')),
            ],
            selected: {_protocol},
            onSelectionChanged: (v) => _onProtocolChanged(v.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _hostCtrl,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Host',
              hintText: '192.168.1.100 or server.local',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _portCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText:
                  'Port (default ${_protocol == 'SMB' ? '445' : _protocol == 'FTP' ? '21' : '80'})',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _pathCtrl,
            decoration: const InputDecoration(
              labelText: 'Path / Share name',
              hintText: '/Movies/video.mp4',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _userCtrl,
            decoration: const InputDecoration(
              labelText: 'Username',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _passCtrl,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 22),
          FilledButton(
            onPressed: canSave
                ? () {
                    widget.onSave(
                      NetworkConnection(
                        protocol: _protocol,
                        name: _nameCtrl.text.trim(),
                        host: _hostCtrl.text.trim(),
                        port: _portCtrl.text.trim(),
                        path: _pathCtrl.text.trim(),
                        username: _userCtrl.text.trim(),
                        password: _passCtrl.text,
                      ),
                    );
                    Navigator.pop(context);
                  }
                : null,
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text('Test & Save'),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionChoice<T> {
  final T value;
  final String label;
  final Color? dotColor;
  const _OptionChoice({
    required this.value,
    required this.label,
    this.dotColor,
  });
}

class SettingsScreen extends StatefulWidget {
  final AppSettings settings;
  final List<NetworkConnection> connections;
  final bool hasFolderPermission;
  final bool hasNotificationPermission;
  final ValueChanged<AppSettings> onSettingsChanged;
  final ValueChanged<List<NetworkConnection>> onConnectionsChanged;
  final Future<void> Function() onRequestNotificationPermission;
  final Future<void> Function() onRescanFolders;
  final VoidCallback onClearHistory;
  final VoidCallback onClearLibrary;

  const SettingsScreen({
    super.key,
    required this.settings,
    required this.connections,
    required this.hasFolderPermission,
    required this.hasNotificationPermission,
    required this.onSettingsChanged,
    required this.onConnectionsChanged,
    required this.onRequestNotificationPermission,
    required this.onRescanFolders,
    required this.onClearHistory,
    required this.onClearLibrary,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppSettings s;
  late bool _notifAllowed;
  late bool _folderAllowed;

  @override
  void initState() {
    super.initState();
    s = widget.settings;
    _notifAllowed = widget.hasNotificationPermission;
    _folderAllowed = widget.hasFolderPermission;
  }

  void _update() {
    setState(() {});
    widget.onSettingsChanged(s);
  }

  Future<void> _pickOption<T>({
    required String title,
    required T currentValue,
    required List<_OptionChoice<T>> options,
    required ValueChanged<T> onSelected,
  }) async {
    final cs = Theme.of(context).colorScheme;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        contentPadding: const EdgeInsets.only(top: 12, bottom: 8),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: options.map((opt) {
              final selected = opt.value == currentValue;
              return ListTile(
                leading: Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? cs.primary : cs.onSurfaceVariant,
                ),
                title: Text(
                  opt.label,
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                trailing: opt.dotColor != null
                    ? CircleAvatar(
                        radius: 10,
                        backgroundColor: opt.dotColor,
                      )
                    : null,
                onTap: () {
                  onSelected(opt.value);
                  _update();
                  Navigator.pop(ctx);
                },
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _showExportDialog() async {
    bool includeConnections = true;
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final payload = <String, dynamic>{
            'app': 'NexPlay',
            'version': '3.6.0',
            'settings': s.toJson(),
            if (includeConnections)
              'connections': widget.connections.map((c) => c.toJson()).toList(),
          };
          final encoded = const JsonEncoder.withIndent('  ').convert(payload);

          return AlertDialog(
            title: const Text('Export Settings'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Include saved network connections'),
                    value: includeConnections,
                    onChanged: (v) =>
                        setModalState(() => includeConnections = v ?? true),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxHeight: 160),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SingleChildScrollView(
                      child: SelectableText(
                        encoded,
                        style: const TextStyle(
                          fontSize: 11,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
              FilledButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: encoded));
                  if (mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Settings backup copied to clipboard'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Copy Backup'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showImportDialog() async {
    final ctrl = TextEditingController();
    bool importConnections = true;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Import Settings'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Import saved network connections'),
                  value: importConnections,
                  onChanged: (v) =>
                      setModalState(() => importConnections = v ?? true),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: ctrl,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'Paste exported JSON settings here...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () async {
                      final data = await Clipboard.getData('text/plain');
                      if (data?.text != null) {
                        ctrl.text = data!.text!;
                      }
                    },
                    icon: const Icon(Icons.paste_rounded, size: 18),
                    label: const Text('Paste from Clipboard'),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                try {
                  final map =
                      jsonDecode(ctrl.text.trim()) as Map<String, dynamic>;
                  if (map['settings'] is Map<String, dynamic>) {
                    s = AppSettings.fromJson(
                      map['settings'] as Map<String, dynamic>,
                    );
                    _update();
                  }
                  if (importConnections && map['connections'] is List) {
                    final parsedConns = (map['connections'] as List)
                        .map((e) => NetworkConnection.fromJson(
                            e as Map<String, dynamic>))
                        .toList();
                    widget.onConnectionsChanged(parsedConns);
                  }
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Settings imported successfully'),
                    ),
                  );
                } catch (_) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Invalid backup JSON format'),
                    ),
                  );
                }
              },
              child: const Text('Restore'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _groupCard(ColorScheme cs, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const resizeNames = ['Fit', 'Crop (Zoom)', 'Stretch', '100% Original'];
    const orientationNames = {
      'auto': 'Auto Sensor',
      'landscape': 'Landscape',
      'portrait': 'Portrait',
    };
    const themeLabels = {
      'system': 'System Default',
      'light': 'Light',
      'dark': 'Dark',
    };
    const accentLabels = {
      0xFF006A63: 'Material Teal (Default)',
      0xFF0061A4: 'Ocean Blue',
      0xFF6750A4: 'Material Purple',
      0xFF2E7D32: 'Forest Green',
      0xFFBA1A1A: 'Crimson Red',
    };
    const subColors = {
      0xFFFFFFFF: 'White',
      0xFFFFEB3B: 'Yellow',
      0xFF8CE0D6: 'Mint Teal',
      0xFF69F0AE: 'Green',
    };

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: IconButton.filledTonal(
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _sectionTitle('Permissions', cs),
          _groupCard(cs, [
            ListTile(
              leading: const Icon(Icons.notifications_active_outlined),
              title: const Text('Notification permission'),
              subtitle: Text(_notifAllowed ? 'Allowed' : 'Tap to allow'),
              trailing: Icon(
                _notifAllowed ? Icons.check_circle_rounded : Icons.chevron_right,
                color: _notifAllowed ? cs.primary : null,
              ),
              onTap: () async {
                await widget.onRequestNotificationPermission();
                final st = await Permission.notification.status;
                if (mounted) setState(() => _notifAllowed = st.isGranted);
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.folder_open_rounded),
              title: const Text('Folder & video access'),
              subtitle: Text(
                _folderAllowed ? 'Allowed • Tap to rescan' : 'Tap to allow',
              ),
              trailing: Icon(
                _folderAllowed ? Icons.check_circle_rounded : Icons.chevron_right,
                color: _folderAllowed ? cs.primary : null,
              ),
              onTap: () async {
                await widget.onRescanFolders();
                final v = await Permission.videos.status;
                final st = await Permission.storage.status;
                if (mounted) {
                  setState(() => _folderAllowed = v.isGranted || st.isGranted);
                }
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.admin_panel_settings_outlined),
              title: const Text('System app permissions'),
              subtitle: const Text('Open Android permission settings'),
              trailing: const Icon(Icons.open_in_new_rounded, size: 18),
              onTap: () => openAppSettings(),
            ),
          ]),
          _sectionTitle('Appearance', cs),
          _groupCard(cs, [
            ListTile(
              leading: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark theme'),
              subtitle: Text(themeLabels[s.themeMode] ?? 'System Default'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickOption<String>(
                title: 'Dark theme',
                currentValue: s.themeMode,
                options: const [
                  _OptionChoice(value: 'system', label: 'System Default'),
                  _OptionChoice(value: 'light', label: 'Light'),
                  _OptionChoice(value: 'dark', label: 'Dark'),
                ],
                onSelected: (v) => s.themeMode = v,
              ),
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(Icons.contrast_rounded),
              title: const Text('High contrast dark theme'),
              subtitle: const Text(
                'Use pure black background for dark theme',
              ),
              value: s.highContrastDark,
              onChanged: (v) {
                s.highContrastDark = v;
                _update();
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.palette_outlined),
              title: const Text('Dynamic color theme'),
              subtitle: Text(
                accentLabels[s.seedColorValue] ?? 'Material Teal (Default)',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickOption<int>(
                title: 'Dynamic color theme',
                currentValue: s.seedColorValue,
                options: const [
                  _OptionChoice(
                    value: 0xFF006A63,
                    label: 'Material Teal (Default)',
                    dotColor: Color(0xFF006A63),
                  ),
                  _OptionChoice(
                    value: 0xFF0061A4,
                    label: 'Ocean Blue',
                    dotColor: Color(0xFF0061A4),
                  ),
                  _OptionChoice(
                    value: 0xFF6750A4,
                    label: 'Material Purple',
                    dotColor: Color(0xFF6750A4),
                  ),
                  _OptionChoice(
                    value: 0xFF2E7D32,
                    label: 'Forest Green',
                    dotColor: Color(0xFF2E7D32),
                  ),
                  _OptionChoice(
                    value: 0xFFBA1A1A,
                    label: 'Crimson Red',
                    dotColor: Color(0xFFBA1A1A),
                  ),
                ],
                onSelected: (v) => s.seedColorValue = v,
              ),
            ),
          ]),
          _sectionTitle('Player & Audio', cs),
          _groupCard(cs, [
            ListTile(
              leading: const Icon(Icons.speed_rounded),
              title: const Text('Default playback speed'),
              subtitle: Text('${s.defaultSpeed}x'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickOption<double>(
                title: 'Default playback speed',
                currentValue: s.defaultSpeed,
                options: const [
                  _OptionChoice(value: 0.5, label: '0.5x'),
                  _OptionChoice(value: 0.75, label: '0.75x'),
                  _OptionChoice(value: 1.0, label: '1.0x (Normal)'),
                  _OptionChoice(value: 1.25, label: '1.25x'),
                  _OptionChoice(value: 1.5, label: '1.5x'),
                  _OptionChoice(value: 2.0, label: '2.0x'),
                ],
                onSelected: (v) => s.defaultSpeed = v,
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.aspect_ratio_rounded),
              title: const Text('Default resize mode'),
              subtitle: Text(resizeNames[s.defaultResizeIndex.clamp(0, 3)]),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickOption<int>(
                title: 'Default resize mode',
                currentValue: s.defaultResizeIndex,
                options: const [
                  _OptionChoice(value: 0, label: 'Fit'),
                  _OptionChoice(value: 1, label: 'Crop (Zoom)'),
                  _OptionChoice(value: 2, label: 'Stretch'),
                  _OptionChoice(value: 3, label: '100% Original'),
                ],
                onSelected: (v) => s.defaultResizeIndex = v,
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.screen_rotation_rounded),
              title: const Text('Player screen orientation'),
              subtitle:
                  Text(orientationNames[s.defaultOrientation] ?? 'Auto Sensor'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickOption<String>(
                title: 'Player screen orientation',
                currentValue: s.defaultOrientation,
                options: const [
                  _OptionChoice(value: 'auto', label: 'Auto Sensor'),
                  _OptionChoice(value: 'landscape', label: 'Landscape'),
                  _OptionChoice(value: 'portrait', label: 'Portrait'),
                ],
                onSelected: (v) => s.defaultOrientation = v,
              ),
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(Icons.volume_up_rounded),
              title: const Text('Volume boost (Up to 200%)'),
              subtitle: const Text('Amplify quiet audio tracks beyond 100%'),
              value: s.allowVolumeBoost,
              onChanged: (v) {
                s.allowVolumeBoost = v;
                _update();
              },
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(Icons.skip_next_rounded),
              title: const Text('Auto-play next video'),
              subtitle: const Text('Automatically play next item in queue'),
              value: s.autoPlayNext,
              onChanged: (v) {
                s.autoPlayNext = v;
                _update();
              },
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(Icons.history_rounded),
              title: const Text('Resume playback'),
              subtitle: const Text('Continue from last saved timestamp'),
              value: s.resumePlayback,
              onChanged: (v) {
                s.resumePlayback = v;
                _update();
              },
            ),
          ]),
          _sectionTitle('Gestures', cs),
          _groupCard(cs, [
            SwitchListTile(
              secondary: const Icon(Icons.zoom_in_rounded),
              title: const Text('Pinch to zoom'),
              subtitle: const Text('Use two fingers to zoom up to 4x on video'),
              value: s.pinchToZoom,
              onChanged: (v) {
                s.pinchToZoom = v;
                _update();
              },
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(Icons.brightness_medium_rounded),
              title: const Text('Brightness swipe'),
              subtitle: const Text('Vertical swipe on left side of screen'),
              value: s.brightnessGesture,
              onChanged: (v) {
                s.brightnessGesture = v;
                _update();
              },
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(Icons.volume_down_rounded),
              title: const Text('Volume swipe'),
              subtitle: const Text('Vertical swipe on right side of screen'),
              value: s.volumeGesture,
              onChanged: (v) {
                s.volumeGesture = v;
                _update();
              },
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(Icons.swap_horiz_rounded),
              title: const Text('Horizontal seek'),
              subtitle: const Text('Swipe left or right to seek timeline'),
              value: s.seekGesture,
              onChanged: (v) {
                s.seekGesture = v;
                _update();
              },
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(Icons.fast_forward_rounded),
              title: const Text('Long-press 2x speed'),
              subtitle: const Text('Hold screen to fast-forward at 2x speed'),
              value: s.speedUpOnLongPress,
              onChanged: (v) {
                s.speedUpOnLongPress = v;
                _update();
              },
            ),
          ]),
          _sectionTitle('Subtitles', cs),
          _groupCard(cs, [
            ListTile(
              leading: const Icon(Icons.text_fields_rounded),
              title: const Text('Subtitle text size'),
              subtitle: Text('${s.subtitleSize.toInt()} sp'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickOption<double>(
                title: 'Subtitle text size',
                currentValue: s.subtitleSize,
                options: const [
                  _OptionChoice(value: 18.0, label: '18 sp (Small)'),
                  _OptionChoice(value: 22.0, label: '22 sp (Medium)'),
                  _OptionChoice(value: 24.0, label: '24 sp (Default)'),
                  _OptionChoice(value: 30.0, label: '30 sp (Large)'),
                  _OptionChoice(value: 36.0, label: '36 sp (Extra Large)'),
                ],
                onSelected: (v) => s.subtitleSize = v,
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.format_color_text_rounded),
              title: const Text('Subtitle color'),
              subtitle: Text(subColors[s.subtitleColorValue] ?? 'White'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickOption<int>(
                title: 'Subtitle color',
                currentValue: s.subtitleColorValue,
                options: const [
                  _OptionChoice(
                    value: 0xFFFFFFFF,
                    label: 'White',
                    dotColor: Color(0xFFFFFFFF),
                  ),
                  _OptionChoice(
                    value: 0xFFFFEB3B,
                    label: 'Yellow',
                    dotColor: Color(0xFFFFEB3B),
                  ),
                  _OptionChoice(
                    value: 0xFF8CE0D6,
                    label: 'Mint Teal',
                    dotColor: Color(0xFF8CE0D6),
                  ),
                  _OptionChoice(
                    value: 0xFF69F0AE,
                    label: 'Green',
                    dotColor: Color(0xFF69F0AE),
                  ),
                ],
                onSelected: (v) => s.subtitleColorValue = v,
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.vertical_align_bottom_rounded),
              title: const Text('Subtitle vertical position'),
              subtitle:
                  Text('${s.subtitleBottomPadding.toInt()} px from bottom'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickOption<double>(
                title: 'Subtitle vertical position',
                currentValue: s.subtitleBottomPadding,
                options: const [
                  _OptionChoice(value: 16.0, label: '16 px (Low)'),
                  _OptionChoice(value: 28.0, label: '28 px (Default)'),
                  _OptionChoice(value: 48.0, label: '48 px (Medium)'),
                  _OptionChoice(value: 72.0, label: '72 px (High)'),
                  _OptionChoice(value: 100.0, label: '100 px (Top Offset)'),
                ],
                onSelected: (v) => s.subtitleBottomPadding = v,
              ),
            ),
          ]),
          _sectionTitle('Backup & Restore', cs),
          _groupCard(cs, [
            ListTile(
              leading: const Icon(Icons.upload_rounded),
              title: const Text('Export settings'),
              subtitle: const Text(
                'Backup preferences & saved network connections',
              ),
              onTap: _showExportDialog,
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.download_rounded),
              title: const Text('Import settings'),
              subtitle: const Text(
                'Restore settings & network connections from backup',
              ),
              onTap: _showImportDialog,
            ),
          ]),
          _sectionTitle('Storage & About', cs),
          _groupCard(cs, [
            ListTile(
              leading: const Icon(Icons.history_toggle_off_rounded),
              title: const Text('Clear watch history'),
              onTap: () {
                widget.onClearHistory();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Watch history cleared')),
                );
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.delete_sweep_outlined),
              title: const Text('Clear media library'),
              onTap: () {
                widget.onClearLibrary();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Media library cleared')),
                );
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.restore_rounded),
              title: const Text('Reset all settings'),
              onTap: () {
                s = AppSettings();
                _update();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Settings restored to default')),
                );
              },
            ),
            const Divider(height: 1),
            const ListTile(
              leading: Icon(Icons.info_outline_rounded),
              title: Text('NexPlay Material You'),
              subtitle: Text(
                'Version 3.6.0 • HEVC / AV1 / AC-3 / DTS / HLS / ASS Engine',
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 6),
      child: Text(
        title,
        style: TextStyle(
          color: cs.primary,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class NexPlayerScreen extends StatefulWidget {
  final List<VideoItem> videos;
  final int initialIndex;
  final AppSettings settings;
  final ValueChanged<AppSettings> onSettingsUpdated;
  final void Function(
    String source,
    int positionMs,
    int durationMs,
    String resolution,
  ) onMetadataUpdated;

  const NexPlayerScreen({
    super.key,
    required this.videos,
    required this.initialIndex,
    required this.settings,
    required this.onSettingsUpdated,
    required this.onMetadataUpdated,
  });

  @override
  State<NexPlayerScreen> createState() => _NexPlayerScreenState();
}

class _NexPlayerScreenState extends State<NexPlayerScreen> {
  late final Player player;
  late final VideoController controller;
  final TransformationController _transformCtrl = TransformationController();
  StreamSubscription<Playlist>? _playlistSub;
  StreamSubscription<Duration>? _positionSub;
  Timer? _sleepTimer;
  Timer? _hudHideTimer;

  int _currentIndex = 0;
  bool _isLocked = false;
  bool _isLandscape = false;
  bool _isDraggingSubtitle = false;
  double _zoomScale = 1.0;
  late double _speed;
  late int _resizeIndex;
  late double _subtitleBottomOffset;
  double _volumeBoost = 100.0;
  int _loopMode = 0;
  int _sleepMinutesLeft = 0;
  bool _resumedInitial = false;

  // Live Seek HUD state
  bool _isSeekingHudVisible = false;
  Duration _dragStartPos = Duration.zero;
  Duration _seekPreviewPosition = Duration.zero;
  double _dragAccumulatedSec = 0.0;
  int _seekDeltaSeconds = 0;
  TapDownDetails? _doubleTapDetails;

  static const _resizeFits = [
    BoxFit.contain,
    BoxFit.cover,
    BoxFit.fill,
    BoxFit.none,
  ];
  static const _resizeLabels = [
    'Fit',
    'Crop (Zoom)',
    'Stretch',
    '100% Original',
  ];

  static const _accent = Color(0xFF8CE0D6);

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _speed = widget.settings.defaultSpeed;
    _resizeIndex = widget.settings.defaultResizeIndex.clamp(0, 3);
    _subtitleBottomOffset = widget.settings.subtitleBottomPadding;

    player = Player();
    controller = VideoController(player);

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _applyDefaultOrientation();

    _playlistSub = player.stream.playlist.listen((playlist) {
      if (mounted &&
          playlist.index >= 0 &&
          playlist.index < widget.videos.length) {
        setState(() => _currentIndex = playlist.index);
      }
    });

    _positionSub = player.stream.position.listen((pos) {
      final dur = player.state.duration;
      final w = player.state.width ?? 0;
      final h = player.state.height ?? 0;
      final res = (w > 0 && h > 0) ? '${w}x$h' : '';

      if (!_resumedInitial && dur.inMilliseconds > 0) {
        _resumedInitial = true;
        final initialVid = widget.videos[_currentIndex];
        if (widget.settings.resumePlayback &&
            initialVid.lastPositionMs > 2000 &&
            initialVid.lastPositionMs < dur.inMilliseconds - 3000) {
          player.seek(Duration(milliseconds: initialVid.lastPositionMs));
        }
        widget.onMetadataUpdated(
          initialVid.source,
          pos.inMilliseconds,
          dur.inMilliseconds,
          res,
        );
      }
      if (pos.inSeconds % 5 == 0 && dur.inMilliseconds > 0) {
        widget.onMetadataUpdated(
          widget.videos[_currentIndex].source,
          pos.inMilliseconds,
          dur.inMilliseconds,
          res,
        );
      }
    });

    final medias = widget.videos.map((v) => Media(v.source)).toList();
    player.open(Playlist(medias, index: widget.initialIndex));
    player.setRate(_speed);
    if (!widget.settings.autoPlayNext) {
      player.setPlaylistMode(PlaylistMode.none);
    }
  }

  void _applyDefaultOrientation() {
    if (widget.settings.defaultOrientation == 'landscape') {
      _isLandscape = true;
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else if (widget.settings.defaultOrientation == 'portrait') {
      _isLandscape = false;
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    }
  }

  @override
  void dispose() {
    final pos = player.state.position.inMilliseconds;
    final dur = player.state.duration.inMilliseconds;
    final w = player.state.width ?? 0;
    final h = player.state.height ?? 0;
    final res = (w > 0 && h > 0) ? '${w}x$h' : '';
    if (dur > 0) {
      widget.onMetadataUpdated(
        widget.videos[_currentIndex].source,
        pos,
        dur,
        res,
      );
    }
    _sleepTimer?.cancel();
    _hudHideTimer?.cancel();
    _playlistSub?.cancel();
    _positionSub?.cancel();
    _transformCtrl.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    player.dispose();
    super.dispose();
  }

  String _formatPlayerDuration(Duration d) {
    final totalSec = d.inSeconds < 0 ? 0 : d.inSeconds;
    final h = totalSec ~/ 3600;
    final m = ((totalSec % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (totalSec % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  String _formatSeekDelta(int deltaSec) {
    final sign = deltaSec >= 0 ? '+' : '-';
    final absSec = deltaSec.abs();
    return '$sign${absSec}s';
  }

  void _scheduleHideSeekHud() {
    _hudHideTimer?.cancel();
    _hudHideTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) {
        setState(() => _isSeekingHudVisible = false);
      }
    });
  }

  void _onHorizontalSeekStart(DragStartDetails details) {
    _hudHideTimer?.cancel();
    setState(() {
      _dragStartPos = player.state.position;
      _seekPreviewPosition = _dragStartPos;
      _dragAccumulatedSec = 0.0;
      _seekDeltaSeconds = 0;
      _isSeekingHudVisible = true;
    });
  }

  void _onHorizontalSeekUpdate(DragUpdateDetails details) {
    final durMs = player.state.duration.inMilliseconds;
    if (durMs <= 0) return;

    final screenWidth = MediaQuery.of(context).size.width;
    final deltaSec = (details.delta.dx / screenWidth) * 90.0;
    _dragAccumulatedSec += deltaSec;

    final targetMs = (_dragStartPos.inMilliseconds +
            (_dragAccumulatedSec * 1000).round())
        .clamp(0, durMs);
    final actualDeltaSec =
        ((targetMs - _dragStartPos.inMilliseconds) / 1000).round();

    setState(() {
      _seekDeltaSeconds = actualDeltaSec;
      _seekPreviewPosition = Duration(milliseconds: targetMs);
      _isSeekingHudVisible = true;
    });
  }

  void _onHorizontalSeekEnd(DragEndDetails details) {
    if (player.state.duration.inMilliseconds > 0) {
      player.seek(_seekPreviewPosition);
    }
    _scheduleHideSeekHud();
  }

  void _handleDoubleTap() {
    if (_isLocked || _isDraggingSubtitle || _doubleTapDetails == null) return;
    final width = MediaQuery.of(context).size.width;
    final dx = _doubleTapDetails!.localPosition.dx;
    final dur = player.state.duration;
    if (dur.inMilliseconds <= 0) return;

    if (dx < width * 0.35) {
      _applyQuickSeek(-10);
    } else if (dx > width * 0.65) {
      _applyQuickSeek(10);
    } else {
      player.playOrPause();
    }
  }

  void _applyQuickSeek(int deltaSec) {
    final dur = player.state.duration;
    final current =
        _isSeekingHudVisible ? _seekPreviewPosition : player.state.position;
    final newDelta =
        _isSeekingHudVisible ? (_seekDeltaSeconds + deltaSec) : deltaSec;
    final targetMs =
        (current.inMilliseconds + deltaSec * 1000).clamp(0, dur.inMilliseconds);
    final target = Duration(milliseconds: targetMs);

    player.seek(target);
    setState(() {
      _seekDeltaSeconds = newDelta;
      _seekPreviewPosition = target;
      _isSeekingHudVisible = true;
    });
    _scheduleHideSeekHud();
  }

  void _toggleOrientation() {
    setState(() => _isLandscape = !_isLandscape);
    if (_isLandscape) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    }
  }

  void _cycleResize() {
    setState(() {
      _resizeIndex = (_resizeIndex + 1) % _resizeFits.length;
      _transformCtrl.value = Matrix4.identity();
      _zoomScale = 1.0;
    });
    _showToast('Resize: ${_resizeLabels[_resizeIndex]}');
  }

  void _cycleLoopMode() {
    setState(() => _loopMode = (_loopMode + 1) % 3);
    if (_loopMode == 0) {
      player.setPlaylistMode(PlaylistMode.none);
      _showToast('Repeat: Off');
    } else if (_loopMode == 1) {
      player.setPlaylistMode(PlaylistMode.single);
      _showToast('Repeat: Current Video');
    } else {
      player.setPlaylistMode(PlaylistMode.loop);
      _showToast('Repeat: All Videos');
    }
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          duration: const Duration(milliseconds: 900),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _showVolumeBoostSheet() {
    final maxVol = widget.settings.allowVolumeBoost ? 200.0 : 100.0;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF192322),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(Icons.volume_up_rounded, color: _accent),
                    const SizedBox(width: 10),
                    const Text(
                      'Volume & Audio Boost',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${_volumeBoost.toInt()}%',
                      style: const TextStyle(
                        color: _accent,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Slider(
                  value: _volumeBoost.clamp(0.0, maxVol),
                  min: 0.0,
                  max: maxVol,
                  divisions: (maxVol ~/ 10),
                  activeColor: _accent,
                  onChanged: (val) {
                    setModalState(() => _volumeBoost = val);
                    setState(() => _volumeBoost = val);
                    player.setVolume(val);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSleepTimerSheet() {
    const options = [0, 15, 30, 45, 60];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF192322),
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(
              title: Text(
                'Sleep Timer',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...options.map(
              (mins) => ListTile(
                title: Text(
                  mins == 0 ? 'Off' : '$mins Minutes',
                  style: const TextStyle(color: Colors.white),
                ),
                trailing: _sleepMinutesLeft == mins
                    ? const Icon(Icons.check, color: _accent)
                    : null,
                onTap: () {
                  _sleepTimer?.cancel();
                  setState(() => _sleepMinutesLeft = mins);
                  if (mins > 0) {
                    _sleepTimer = Timer(Duration(minutes: mins), () {
                      if (mounted) {
                        player.pause();
                        setState(() => _sleepMinutesLeft = 0);
                        _showToast('Sleep timer ended: Playback paused');
                      }
                    });
                    _showToast('Sleep timer set for $mins min');
                  } else {
                    _showToast('Sleep timer off');
                  }
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSpeedSheet() {
    const speeds = [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0, 2.5, 3.0];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF192322),
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(
              title: Text(
                'Playback Speed',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...speeds.map(
              (s) => ListTile(
                title: Text('${s}x', style: const TextStyle(color: Colors.white)),
                trailing: _speed == s
                    ? const Icon(Icons.check, color: _accent)
                    : null,
                onTap: () {
                  player.setRate(s);
                  setState(() => _speed = s);
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAudioSheet() {
    final tracks = player.state.tracks.audio;
    final active = player.state.track.audio;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF192322),
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(
              title: Text(
                'Audio Track',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...tracks.map((track) {
              final label = track.id == 'no'
                  ? 'Disable Audio'
                  : track.id == 'auto'
                      ? 'Auto (Default)'
                      : [track.title, track.language, 'Track ${track.id}']
                          .where((e) => e != null && e.isNotEmpty)
                          .join(' • ');
              return ListTile(
                title: Text(label, style: const TextStyle(color: Colors.white)),
                trailing: active == track
                    ? const Icon(Icons.check, color: _accent)
                    : null,
                onTap: () {
                  player.setAudioTrack(track);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _loadExternalSubtitle() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['srt', 'vtt', 'ass', 'ssa', 'ttml', 'sub'],
    );
    if (files.isNotEmpty && files.first.path != null) {
      await player.setSubtitleTrack(
        SubtitleTrack.uri(files.first.path!),
      );
      _showToast('Subtitle loaded: ${files.first.name}');
    }
  }

  void _showSubtitleSheet() {
    final tracks = player.state.tracks.subtitle;
    final active = player.state.track.subtitle;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF192322),
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(
              title: Text(
                'Subtitle Track',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.folder_open_rounded, color: _accent),
              title: const Text(
                'Open Subtitle File (.srt / .ass / .vtt / .ttml)',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                _loadExternalSubtitle();
              },
            ),
            ListTile(
              leading: const Icon(Icons.drag_handle_rounded, color: _accent),
              title: const Text(
                'Drag Subtitles to Reposition',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: const Text(
                'Drag vertically on screen to adjust subtitle height',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
              onTap: () {
                Navigator.pop(context);
                setState(() => _isDraggingSubtitle = true);
              },
            ),
            const Divider(color: Colors.white12),
            ...tracks.map((track) {
              final label = track.id == 'no'
                  ? 'Disable Subtitles'
                  : track.id == 'auto'
                      ? 'Auto'
                      : [track.title, track.language, 'Track ${track.id}']
                          .where((e) => e != null && e.isNotEmpty)
                          .join(' • ');
              return ListTile(
                title: Text(label, style: const TextStyle(color: Colors.white)),
                trailing: active == track
                    ? const Icon(Icons.check, color: _accent)
                    : null,
                onTap: () {
                  player.setSubtitleTrack(track);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _showQueueSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF192322),
      builder: (_) => SafeArea(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: widget.videos.length + 1,
          itemBuilder: (ctx, idx) {
            if (idx == 0) {
              return const ListTile(
                title: Text(
                  'Up Next / Queue',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            }
            final vIdx = idx - 1;
            final vid = widget.videos[vIdx];
            final active = vIdx == _currentIndex;
            return ListTile(
              leading: Icon(
                active ? Icons.play_arrow_rounded : Icons.movie_outlined,
                color: active ? _accent : Colors.white54,
              ),
              title: Text(
                vid.displayTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: active ? _accent : Colors.white,
                  fontWeight: active ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              onTap: () {
                player.jump(vIdx);
                Navigator.pop(ctx);
              },
            );
          },
        ),
      ),
    );
  }

  void _showVideoInfoDialog() {
    final vid = widget.videos[_currentIndex];
    final w = player.state.width ?? 0;
    final h = player.state.height ?? 0;
    final dur = player.state.duration;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Media Properties'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('File: ${vid.title}'),
            const SizedBox(height: 6),
            Text('Folder: ${vid.folderName}'),
            const SizedBox(height: 6),
            if (w > 0 && h > 0) Text('Resolution: ${w}x$h'),
            const SizedBox(height: 6),
            Text('Duration: ${dur.inMinutes}m ${dur.inSeconds.remainder(60)}s'),
            const SizedBox(height: 6),
            Text(
              'Path: ${vid.source}',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  MaterialVideoControlsThemeData _buildControlsTheme() {
    return MaterialVideoControlsThemeData(
      volumeGesture: widget.settings.volumeGesture,
      brightnessGesture: widget.settings.brightnessGesture,
      seekGesture: false,
      seekOnDoubleTap: false,
      speedUpOnLongPress: widget.settings.speedUpOnLongPress,
      seekBarPositionColor: _accent,
      seekBarThumbColor: _accent,
      topButtonBar: [
        IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        Expanded(
          child: Text(
            widget.videos[_currentIndex].title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white54),
            borderRadius: BorderRadius.circular(5),
          ),
          child: const Text(
            'HW',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.playlist_play_rounded, color: Colors.white),
          tooltip: 'Queue',
          onPressed: _showQueueSheet,
        ),
        IconButton(
          icon: const Icon(Icons.music_note_rounded, color: Colors.white),
          tooltip: 'Audio Track',
          onPressed: _showAudioSheet,
        ),
        IconButton(
          icon: const Icon(Icons.subtitles_rounded, color: Colors.white),
          tooltip: 'Subtitles',
          onPressed: _showSubtitleSheet,
        ),
      ],
      bottomButtonBar: [
        IconButton(
          icon: const Icon(Icons.lock_open_rounded, color: Colors.white),
          tooltip: 'Lock Controls',
          onPressed: () => setState(() => _isLocked = true),
        ),
        IconButton(
          icon: const Icon(Icons.crop_free_rounded, color: Colors.white),
          tooltip: 'Resize Mode',
          onPressed: _cycleResize,
        ),
        IconButton(
          icon: Icon(
            _loopMode == 1 ? Icons.repeat_one_rounded : Icons.repeat_rounded,
            color: _loopMode > 0 ? _accent : Colors.white,
          ),
          tooltip: 'Repeat Mode',
          onPressed: _cycleLoopMode,
        ),
        IconButton(
          icon: Icon(
            Icons.headphones_rounded,
            color: _volumeBoost > 100 ? _accent : Colors.white,
          ),
          tooltip: 'Volume Boost',
          onPressed: _showVolumeBoostSheet,
        ),
        IconButton(
          icon: const Icon(Icons.shuffle_rounded, color: Colors.white),
          tooltip: 'Sleep Timer & Info',
          onPressed: _showSleepTimerSheet,
        ),
        TextButton(
          onPressed: _showSpeedSheet,
          child: Text(
            _speed.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Spacer(),
        IconButton(
          icon: Icon(
            _isLandscape
                ? Icons.screen_lock_portrait_rounded
                : Icons.screen_rotation_rounded,
            color: Colors.white,
          ),
          tooltip: 'Rotate Screen',
          onPressed: _toggleOrientation,
        ),
        IconButton(
          icon: const Icon(Icons.info_outline_rounded, color: Colors.white),
          tooltip: 'Media Info',
          onPressed: _showVideoInfoDialog,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final controlsTheme = _buildControlsTheme();
    final canSwipeSeek = widget.settings.seekGesture &&
        !_isLocked &&
        !_isDraggingSubtitle &&
        _zoomScale <= 1.02;

    final videoWidget = MaterialVideoControlsTheme(
      normal: controlsTheme,
      fullscreen: controlsTheme,
      child: Video(
        controller: controller,
        fit: _resizeFits[_resizeIndex],
        controls: _isLocked ? NoVideoControls : MaterialVideoControls,
        subtitleViewConfiguration: SubtitleViewConfiguration(
          style: TextStyle(
            height: 1.4,
            fontSize: widget.settings.subtitleSize,
            color: Color(widget.settings.subtitleColorValue),
            backgroundColor: const Color(0x99000000),
          ),
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            _subtitleBottomOffset,
          ),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onDoubleTapDown: (d) => _doubleTapDetails = d,
              onDoubleTap: _handleDoubleTap,
              onHorizontalDragStart:
                  canSwipeSeek ? _onHorizontalSeekStart : null,
              onHorizontalDragUpdate:
                  canSwipeSeek ? _onHorizontalSeekUpdate : null,
              onHorizontalDragEnd: canSwipeSeek ? _onHorizontalSeekEnd : null,
              child: widget.settings.pinchToZoom && !_isLocked
                  ? InteractiveViewer(
                      transformationController: _transformCtrl,
                      minScale: 1.0,
                      maxScale: 4.0,
                      panEnabled: _zoomScale > 1.02,
                      onInteractionUpdate: (_) {
                        final scale = _transformCtrl.value.getMaxScaleOnAxis();
                        if ((scale - _zoomScale).abs() > 0.02) {
                          setState(() => _zoomScale = scale);
                        }
                      },
                      child: videoWidget,
                    )
                  : videoWidget,
            ),
          ),
          if (_isSeekingHudVisible && !_isLocked)
            Center(
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.80),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: _accent.withValues(alpha: 0.55),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _seekDeltaSeconds >= 0
                                ? Icons.fast_forward_rounded
                                : Icons.fast_rewind_rounded,
                            color: _accent,
                            size: 26,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _formatSeekDelta(_seekDeltaSeconds),
                            style: const TextStyle(
                              color: _accent,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${_formatPlayerDuration(_seekPreviewPosition)} / ${_formatPlayerDuration(player.state.duration)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (_zoomScale > 1.05 && !_isLocked)
            Positioned(
              top: 20,
              right: 16,
              child: SafeArea(
                child: FilledButton.tonalIcon(
                  onPressed: () {
                    setState(() {
                      _transformCtrl.value = Matrix4.identity();
                      _zoomScale = 1.0;
                    });
                  },
                  icon: const Icon(Icons.zoom_out_map_rounded, size: 18),
                  label: Text('${_zoomScale.toStringAsFixed(1)}x Reset'),
                ),
              ),
            ),
          if (_isDraggingSubtitle)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragUpdate: (details) {
                  setState(() {
                    _subtitleBottomOffset =
                        (_subtitleBottomOffset - details.delta.dy)
                            .clamp(12.0, 260.0);
                  });
                },
                child: Container(
                  color: Colors.black45,
                  child: SafeArea(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          margin: const EdgeInsets.all(16),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF192322),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.swap_vert_rounded, color: _accent),
                              const SizedBox(width: 8),
                              Text(
                                'Drag up/down (${_subtitleBottomOffset.toInt()} px)',
                                style: const TextStyle(color: Colors.white),
                              ),
                              const SizedBox(width: 12),
                              FilledButton(
                                onPressed: () {
                                  final updated = widget.settings.copy()
                                    ..subtitleBottomPadding =
                                        _subtitleBottomOffset;
                                  widget.onSettingsUpdated(updated);
                                  setState(() => _isDraggingSubtitle = false);
                                  _showToast('Subtitle position saved');
                                },
                                child: const Text('Done'),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(bottom: _subtitleBottomOffset),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              border: Border.all(color: _accent),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Sample Subtitle Position',
                              style: TextStyle(
                                fontSize: widget.settings.subtitleSize,
                                color: Color(widget.settings.subtitleColorValue),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (_isLocked)
            Positioned(
              top: 20,
              left: 16,
              child: SafeArea(
                child: IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                  ),
                  icon: const Icon(Icons.lock_rounded, color: _accent),
                  tooltip: 'Unlock Controls',
                  onPressed: () => setState(() => _isLocked = false),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
