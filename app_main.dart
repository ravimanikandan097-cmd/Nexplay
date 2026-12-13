import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  runApp(const NexPlayApp());
}

class NexPlayApp extends StatelessWidget {
  const NexPlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NexPlay',
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF0E1015),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00E5FF),
          brightness: Brightness.dark,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class VideoItem {
  final String title;
  final String source;
  final bool isNetwork;

  VideoItem({
    required this.title,
    required this.source,
    this.isNetwork = false,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<VideoItem> _playlist = [];

  Future<void> _pickLocalVideos() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.video,
      allowMultiple: true,
    );
    if (result == null) return;

    final picked = result.files
        .where((f) => f.path != null)
        .map((f) => VideoItem(title: f.name, source: f.path!))
        .toList();

    if (picked.isEmpty) return;

    final startIndex = _playlist.length;
    setState(() {
      _playlist.addAll(picked);
    });
    _openPlayer(startIndex);
  }

  Future<void> _showUrlDialog() async {
    final urlController = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1E29),
        title: const Text('வீடியோ லிங்க் (URL) இயக்கு'),
        content: TextField(
          controller: urlController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'https://example.com/video.mp4',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('ரத்து செய்'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, urlController.text.trim()),
            child: const Text('இயக்கு'),
          ),
        ],
      ),
    );

    if (url != null && url.isNotEmpty) {
      final segments = Uri.tryParse(url)?.pathSegments ?? [];
      final title = (segments.isNotEmpty && segments.last.isNotEmpty)
          ? segments.last
          : 'Network Stream';
      final startIndex = _playlist.length;
      setState(() {
        _playlist.add(
          VideoItem(title: title, source: url, isNetwork: true),
        );
      });
      _openPlayer(startIndex);
    }
  }

  void _openPlayer(int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NexPlayerScreen(
          videos: List.from(_playlist),
          initialIndex: index,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF141821),
        title: const Row(
          children: [
            Icon(Icons.play_circle_fill, color: Color(0xFF00E5FF), size: 28),
            SizedBox(width: 10),
            Text(
              'NexPlay',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.link),
            tooltip: 'Stream URL',
            onPressed: _showUrlDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF00E5FF),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _pickLocalVideos,
                    icon: const Icon(Icons.video_library),
                    label: const Text(
                      'வீடியோ தேர்ந்தெடு',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 16,
                    ),
                  ),
                  onPressed: _showUrlDialog,
                  icon: const Icon(Icons.public),
                  label: const Text('URL'),
                ),
              ],
            ),
          ),
          Expanded(
            child: _playlist.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.movie_creation_outlined,
                          size: 72,
                          color: Colors.white24,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'வீடியோக்களைத் தேர்ந்தெடுத்து பார்க்கத் தொடங்குங்கள்',
                          style: TextStyle(color: Colors.white54, fontSize: 15),
                        ),
                        SizedBox(height: 6),
                        Text(
                          '4K • MKV • MP4 • Dual Audio • Subtitles',
                          style: TextStyle(color: Colors.white30, fontSize: 12),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _playlist.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, color: Colors.white10),
                    itemBuilder: (context, index) {
                      final item = _playlist[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF1E2433),
                          child: Icon(
                            item.isNetwork ? Icons.wifi : Icons.play_arrow,
                            color: const Color(0xFF00E5FF),
                          ),
                        ),
                        title: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          item.isNetwork ? 'Online Stream' : 'Local Video',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white38,
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () =>
                              setState(() => _playlist.removeAt(index)),
                        ),
                        onTap: () => _openPlayer(index),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class NexPlayerScreen extends StatefulWidget {
  final List<VideoItem> videos;
  final int initialIndex;

  const NexPlayerScreen({
    super.key,
    required this.videos,
    required this.initialIndex,
  });

  @override
  State<NexPlayerScreen> createState() => _NexPlayerScreenState();
}

class _NexPlayerScreenState extends State<NexPlayerScreen> {
  late final Player player;
  late final VideoController controller;
  StreamSubscription<Playlist>? _playlistSub;

  int _currentIndex = 0;
  bool _isLocked = false;
  bool _isLandscape = false;
  double _speed = 1.0;
  int _fitIndex = 0;

  static const _fits = [BoxFit.contain, BoxFit.cover, BoxFit.fill];
  static const _fitLabels = ['Fit (சாதாரணம்)', 'Zoom (முழுத் திரை)', 'Stretch'];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    player = Player();
    controller = VideoController(player);

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _playlistSub = player.stream.playlist.listen((playlist) {
      if (mounted &&
          playlist.index >= 0 &&
          playlist.index < widget.videos.length) {
        setState(() => _currentIndex = playlist.index);
      }
    });

    final medias = widget.videos.map((v) => Media(v.source)).toList();
    player.open(Playlist(medias, index: widget.initialIndex));
  }

  @override
  void dispose() {
    _playlistSub?.cancel();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    player.dispose();
    super.dispose();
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

  void _cycleFit() {
    setState(() => _fitIndex = (_fitIndex + 1) % _fits.length);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('Screen Mode: ${_fitLabels[_fitIndex]}'),
          duration: const Duration(milliseconds: 900),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _showSpeedSheet() {
    const speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1E29),
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(
              title: Text(
                'வேகம் (Playback Speed)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ...speeds.map(
              (s) => ListTile(
                title: Text('${s}x'),
                trailing: _speed == s
                    ? const Icon(Icons.check, color: Color(0xFF00E5FF))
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
      backgroundColor: const Color(0xFF1A1E29),
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(
              title: Text(
                'ஆடியோ டிராக் (Audio Track)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ...tracks.map((track) {
              final label = track.id == 'no'
                  ? 'Mute / Off'
                  : track.id == 'auto'
                      ? 'Auto (Default)'
                      : [track.title, track.language, 'Track ${track.id}']
                          .where((e) => e != null && e.isNotEmpty)
                          .join(' • ');
              return ListTile(
                title: Text(label),
                trailing: active == track
                    ? const Icon(Icons.check, color: Color(0xFF00E5FF))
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
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['srt', 'vtt', 'ass', 'sub'],
    );
    if (result != null && result.files.single.path != null) {
      await player.setSubtitleTrack(
        SubtitleTrack.uri(result.files.single.path!),
      );
    }
  }

  void _showSubtitleSheet() {
    final tracks = player.state.tracks.subtitle;
    final active = player.state.track.subtitle;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1E29),
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(
              title: Text(
                'சப்டைட்டில் (Subtitles)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.folder_open, color: Color(0xFF00E5FF)),
              title: const Text('போனில் இருந்து .srt / .vtt தேர்ந்தெடு'),
              onTap: () {
                Navigator.pop(context);
                _loadExternalSubtitle();
              },
            ),
            const Divider(color: Colors.white12),
            ...tracks.map((track) {
              final label = track.id == 'no'
                  ? 'Subtitles Off'
                  : track.id == 'auto'
                      ? 'Auto'
                      : [track.title, track.language, 'Track ${track.id}']
                          .where((e) => e != null && e.isNotEmpty)
                          .join(' • ');
              return ListTile(
                title: Text(label),
                trailing: active == track
                    ? const Icon(Icons.check, color: Color(0xFF00E5FF))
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

  MaterialVideoControlsThemeData _buildControlsTheme() {
    return MaterialVideoControlsThemeData(
      volumeGesture: true,
      brightnessGesture: true,
      seekGesture: true,
      seekOnDoubleTap: true,
      speedUpOnLongPress: true,
      seekBarPositionColor: const Color(0xFF00E5FF),
      seekBarThumbColor: const Color(0xFF00E5FF),
      topButtonBar: [
        IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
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
        IconButton(
          icon: const Icon(Icons.audiotrack, color: Colors.white),
          tooltip: 'Audio Track',
          onPressed: _showAudioSheet,
        ),
        IconButton(
          icon: const Icon(Icons.subtitles, color: Colors.white),
          tooltip: 'Subtitles',
          onPressed: _showSubtitleSheet,
        ),
        TextButton(
          onPressed: _showSpeedSheet,
          child: Text(
            '${_speed}x',
            style: const TextStyle(
              color: Color(0xFF00E5FF),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
      bottomButtonBar: [
        const MaterialPositionIndicator(),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.lock_open, color: Colors.white),
          tooltip: 'Screen Lock',
          onPressed: () => setState(() => _isLocked = true),
        ),
        IconButton(
          icon: const Icon(Icons.aspect_ratio, color: Colors.white),
          tooltip: 'Screen Fit / Zoom',
          onPressed: _cycleFit,
        ),
        IconButton(
          icon: Icon(
            _isLandscape ? Icons.screen_lock_portrait : Icons.screen_rotation,
            color: Colors.white,
          ),
          tooltip: 'Rotate',
          onPressed: _toggleOrientation,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final controlsTheme = _buildControlsTheme();

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: MaterialVideoControlsTheme(
              normal: controlsTheme,
              fullscreen: controlsTheme,
              child: Video(
                controller: controller,
                fit: _fits[_fitIndex],
                controls: _isLocked ? NoVideoControls : MaterialVideoControls,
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
                  icon: const Icon(Icons.lock, color: Color(0xFF00E5FF)),
                  tooltip: 'Unlock Screen',
                  onPressed: () => setState(() => _isLocked = false),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
