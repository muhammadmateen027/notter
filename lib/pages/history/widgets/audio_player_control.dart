import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

/// A widget that provides playback controls for an audio file.
class AudioPlayerControl extends StatefulWidget {
  /// Creates a new instance of [AudioPlayerControl].
  const AudioPlayerControl({required this.filePath, super.key});

  /// The path to the audio file.
  final String filePath;

  @override
  State<AudioPlayerControl> createState() => _AudioPlayerControlState();
}

class _AudioPlayerControlState extends State<AudioPlayerControl> {
  late AudioPlayer _player;
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _player.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() => _isPlaying = state == PlayerState.playing);
      }
    });
    _player.onDurationChanged.listen((d) {
      if (mounted) {
        setState(() => _duration = d);
      }
    });
    _player.onPositionChanged.listen((p) {
      if (mounted) {
        setState(() => _position = p);
      }
    });
  }

  @override
  void dispose() {
    unawaited(_player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              icon: Icon(_isPlaying ? Icons.pause_circle : Icons.play_circle),
              onPressed: () {
                if (_isPlaying) {
                  unawaited(_player.pause());
                } else {
                  unawaited(_player.play(DeviceFileSource(widget.filePath)));
                }
              },
            ),
            Expanded(
              child: Slider(
                value: _position.inSeconds.toDouble(),
                max: _duration.inSeconds.toDouble() > 0
                    ? _duration.inSeconds.toDouble()
                    : 1.0,
                onChanged: (value) {
                  unawaited(_player.seek(Duration(seconds: value.toInt())));
                },
              ),
            ),
          ],
        ),
        Text(
          '${_position.inSeconds} / ${_duration.inSeconds}s',
          style: const TextStyle(fontSize: 10),
        ),
      ],
    );
  }
}
