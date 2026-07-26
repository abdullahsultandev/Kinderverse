import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../models/poem_model.dart';
import '../widgets/animated_background.dart';

class PoemYouTubePage extends StatefulWidget {
  final Poem poem;

  const PoemYouTubePage({super.key, required this.poem});

  @override
  State<PoemYouTubePage> createState() => _PoemYouTubePageState();
}

class _PoemYouTubePageState extends State<PoemYouTubePage>
    with SingleTickerProviderStateMixin {
  YoutubePlayerController? _ytController;
  late final AnimationController _bgController;
  late final String _videoId;
  bool _hasError = false;
  bool _isFullScreen = false;

  @override
  void initState() {
    super.initState();
    _videoId = _extractVideoId(widget.poem.videoId);

    _bgController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 260), _createPlayer);
    });
  }

  @override
  void dispose() {
    _bgController.dispose();
    _ytController?.close();
    super.dispose();
  }

  String _extractVideoId(String source) {
    final videoUri = Uri.tryParse(source);
    if (videoUri != null && videoUri.host.contains('youtube.com')) {
      return videoUri.queryParameters['v'] ?? source;
    }
    if (videoUri != null && videoUri.host.contains('youtu.be')) {
      return videoUri.pathSegments.isNotEmpty
          ? videoUri.pathSegments.first
          : source;
    }
    return source;
  }

  void _createPlayer() {
    if (!mounted || _ytController != null) return;
    setState(() {
      _ytController = YoutubePlayerController.fromVideoId(
        videoId: _videoId,
        autoPlay: true,
        params: const YoutubePlayerParams(
          mute: false,
          showControls: true,
          showFullscreenButton: true,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = _ytController;
    final page = PopScope(
      canPop: !_isFullScreen,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _isFullScreen) {
          controller?.exitFullScreen();
        }
      },
      child: AnimatedBackground(
        controller: _bgController,
        child: OrientationBuilder(
          builder: (context, orientation) {
            _isFullScreen = orientation == Orientation.landscape;

            return Scaffold(
              extendBodyBehindAppBar: true,
              backgroundColor: Colors.transparent,
              body: SafeArea(
                child: Column(
                  children: [
                    if (!_isFullScreen) _PoemHeader(poem: widget.poem),
                    Expanded(
                      child: Center(
                        child:
                            _hasError
                                ? _buildErrorWidget()
                                : _buildPlayerArea(controller),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );

    if (controller == null) return page;
    return YoutubePlayerControllerProvider(controller: controller, child: page);
  }

  Widget _buildPlayerArea(YoutubePlayerController? controller) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius:
              _isFullScreen ? BorderRadius.zero : BorderRadius.circular(12),
        ),
        child:
            controller == null
                ? Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(widget.poem.thumbnailPath, fit: BoxFit.cover),
                    Container(color: Colors.black.withValues(alpha: 0.28)),
                    const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  ],
                )
                : YoutubePlayer(controller: controller),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha((0.9 * 255).round()),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.redAccent.withAlpha((0.3 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent, size: 64),
          const SizedBox(height: 16),
          const Text(
            'Unable to load video',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Please check your internet connection\nand try again',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _hasError = false;
              });
              final controller = _ytController;
              if (controller == null) {
                _createPlayer();
              } else {
                controller.loadVideoById(videoId: _videoId);
              }
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PoemHeader extends StatelessWidget {
  const _PoemHeader({required this.poem});

  final Poem poem;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.deepPurple,
                size: 28,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 52),
              child: Text(
                poem.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
