import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../services/voice_service.dart';

class VoicePlayerWidget extends StatefulWidget {
  final String? audioUrl;
  final String? transcript;
  final int durationSeconds;

  const VoicePlayerWidget({
    super.key,
    this.audioUrl,
    this.transcript,
    this.durationSeconds = 0,
  });

  @override
  State<VoicePlayerWidget> createState() => _VoicePlayerWidgetState();
}

class _VoicePlayerWidgetState extends State<VoicePlayerWidget> with SingleTickerProviderStateMixin {
  bool _isPlaying = false;
  double _progress = 0.0;
  Timer? _timer;
  late AnimationController _waveController;
  final List<double> _waveformHeights = List.generate(24, (i) => 8.0 + Random().nextDouble() * 20.0);
  double _playbackSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _waveController.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (_isPlaying) {
      _pause();
    } else {
      _play();
    }
  }

  void _play() {
    setState(() => _isPlaying = true);
    _waveController.repeat(reverse: true);

    // If audioUrl is available and TTS or audio player can be triggered
    if (widget.transcript != null && widget.transcript!.isNotEmpty) {
      VoiceService().speak(widget.transcript!);
    }

    final totalSeconds = widget.durationSeconds > 0 ? widget.durationSeconds : 5;
    final interval = 100 ~/ _playbackSpeed;

    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: interval), (t) {
      if (!mounted) return;
      setState(() {
        _progress += 0.1 / totalSeconds;
        if (_progress >= 1.0) {
          _stop();
        }
      });
    });
  }

  void _pause() {
    _timer?.cancel();
    _waveController.stop();
    VoiceService().stop();
    setState(() => _isPlaying = false);
  }

  void _stop() {
    _timer?.cancel();
    _waveController.stop();
    VoiceService().stop();
    setState(() {
      _isPlaying = false;
      _progress = 0.0;
    });
  }

  void _cycleSpeed() {
    setState(() {
      if (_playbackSpeed == 1.0) {
        _playbackSpeed = 1.5;
      } else if (_playbackSpeed == 1.5) {
        _playbackSpeed = 2.0;
      } else {
        _playbackSpeed = 1.0;
      }
    });
    if (_isPlaying) {
      _pause();
      _play();
    }
  }

  String _formatDuration(int secs) {
    final m = secs ~/ 60;
    final s = secs % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final dur = widget.durationSeconds > 0 ? widget.durationSeconds : 5;
    final elapsedSecs = (dur * _progress).floor();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF2E9659).withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2E9659).withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: _togglePlay,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Color(0xFF2E9659),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(_waveformHeights.length, (index) {
                    final h = _waveformHeights[index];
                    final isPlayed = (index / _waveformHeights.length) <= _progress;
                    return AnimatedBuilder(
                      animation: _waveController,
                      builder: (context, child) {
                        final animH = _isPlaying
                            ? h * (0.5 + 0.5 * sin(_waveController.value * 2 * pi + index))
                            : h * 0.6;
                        return Container(
                          width: 3,
                          height: max(4.0, animH),
                          decoration: BoxDecoration(
                            color: isPlayed ? const Color(0xFF2E9659) : Colors.grey.shade400,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        );
                      },
                    );
                  }),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: _cycleSpeed,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Text(
                    '${_playbackSpeed}x',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF2E9659)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isPlaying ? _formatDuration(elapsedSecs) : '🎤 Voice Note',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
              ),
              Text(
                _formatDuration(dur),
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),
          if (widget.transcript != null && widget.transcript!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              '"${widget.transcript}"',
              style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.black87),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
