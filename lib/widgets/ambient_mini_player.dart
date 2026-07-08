import 'package:flutter/material.dart';
import '../services/global_audio_service.dart';
import '../theme/colors.dart';

class AmbientMiniPlayer extends StatefulWidget {
  const AmbientMiniPlayer({super.key});

  @override
  State<AmbientMiniPlayer> createState() => _AmbientMiniPlayerState();
}

class _AmbientMiniPlayerState extends State<AmbientMiniPlayer> {
  final _audio = GlobalAudioService.instance;

  @override
  void initState() {
    super.initState();
    _audio.addListener(_onChanged);
  }

  @override
  void dispose() {
    _audio.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_audio.isPlaying) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.glassPurpleBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(color: AppColors.purple, shape: BoxShape.circle),
            child: const Icon(Icons.graphic_eq_rounded, color: AppColors.white, size: 14),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${_audio.currentSoundLabel} playing',
              style: const TextStyle(color: AppColors.white, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          GestureDetector(
            onTap: _audio.stop,
            child: const Icon(Icons.stop_circle_outlined, color: AppColors.textTertiary, size: 22),
          ),
        ],
      ),
    );
  }
}