import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// A custom video player widget
class PromoVideoPlayer extends StatefulWidget {
  /// The video source URL
  final String videoSource;

  /// Whether the video source is a network URL
  final bool isNetwork;

  /// Whether to autoplay the video
  final bool autoPlay;

  /// Whether to loop the video
  final bool loop;

  /// Whether to show video controls
  final bool showControls;

  /// Creates a new [PromoVideoPlayer]
  const PromoVideoPlayer({
    super.key,
    required this.videoSource,
    this.isNetwork = false,
    this.autoPlay = true,
    this.loop = false,
    this.showControls = true,
  });

  @override
  State<PromoVideoPlayer> createState() => _PromoVideoPlayerState();
}

class _PromoVideoPlayerState extends State<PromoVideoPlayer> {
  VideoPlayerController? _controller;
  bool _isPlaying = false;
  bool _isInitialized = false;
  bool _hasError = false;
  String? _errorMessage;
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    // Initialize video player
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      if (widget.isNetwork) {
        _controller = VideoPlayerController.networkUrl(
          Uri.parse(widget.videoSource),
        );
      } else {
        _controller = VideoPlayerController.asset(widget.videoSource);
      }

      await _controller!.initialize();

      _controller!.addListener(() {
        if (mounted) {
          setState(() {
            _isPlaying = _controller!.value.isPlaying;
            _progress =
                _controller!.value.position.inMilliseconds /
                _controller!.value.duration.inMilliseconds;
          });
        }
      });

      if (widget.autoPlay) {
        await _controller!.play();
        setState(() => _isPlaying = true);
      }

      if (widget.loop) {
        _controller!.setLooping(true);
      }

      setState(() => _isInitialized = true);

      if (mounted) {
        setState(() => _isInitialized = true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = widget.isNetwork
              ? 'Failed to load video from network'
              : 'Failed to load video asset';
        });
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    setState(() {
      if (_isPlaying) {
        _controller?.pause();
        _isPlaying = false;
      } else {
        _controller?.play();
        _isPlaying = true;
      }
    });
  }

  void _replay() {
    _controller?.seekTo(Duration.zero);
    _controller?.play();
    setState(() {
      _isPlaying = true;
      _progress = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return _buildErrorState();
    }

    if (!_isInitialized) {
      return _buildLoadingState();
    }

    return GestureDetector(
      onTap: widget.showControls ? _togglePlayPause : null,
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(16),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Video player
              if (_controller?.value.isInitialized ?? false)
                AspectRatio(
                  aspectRatio: _controller!.value.aspectRatio,
                  child: VideoPlayer(_controller!),
                ),

              // Controls overlay
              if (widget.showControls) ...[
                // Play/Pause button
                if (!_isPlaying) _buildPlayButton(),

                // Bottom controls bar
                _buildControlsBar(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayButton() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Icon(Icons.play_arrow, size: 40, color: Colors.black),
    );
  }

  Widget _buildControlsBar() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black.withValues(alpha: 0.7), Colors.transparent],
          ),
        ),
        child: Row(
          children: [
            Icon(
              widget.isNetwork ? Icons.language : Icons.videocam,
              color: Colors.white,
              size: 16,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: LinearProgressIndicator(
                value: _progress,
                backgroundColor: Colors.white.withValues(alpha: 0.3),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            const SizedBox(width: 8),
            if (!_isPlaying && _progress > 0.9)
              GestureDetector(
                onTap: _replay,
                child: const Icon(Icons.replay, color: Colors.white, size: 20),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
            const SizedBox(height: 16),
            Text(
              widget.isNetwork ? 'Loading video...' : 'Initializing...',
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(
                _errorMessage ?? 'Failed to load video',
                style: const TextStyle(color: Colors.white, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  setState(() {
                    _hasError = false;
                    _isInitialized = false;
                  });
                  _initializePlayer();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
