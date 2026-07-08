import 'package:flutter/material.dart';
import '../services/global_audio_service.dart';
import '../theme/colors.dart';
import '../widgets/glass_card.dart';

class JoyAmbientsScreen extends StatefulWidget {
  const JoyAmbientsScreen({super.key});

  @override
  State<JoyAmbientsScreen> createState() => _JoyAmbientsScreenState();
}

class _JoyAmbientsScreenState extends State<JoyAmbientsScreen> {
  final _audio = GlobalAudioService.instance;

  final _sounds = const [
    _AmbientSound(id: 'rain', label: 'Rain', icon: Icons.water_drop_outlined, file: 'sounds/rain.mp3'),
    _AmbientSound(id: 'ocean', label: 'Ocean', icon: Icons.waves_rounded, file: 'sounds/ocean.mp3'),
    _AmbientSound(id: 'night', label: 'Night', icon: Icons.nightlight_outlined, file: 'sounds/night.mp3'),
    _AmbientSound(id: 'whitenoise', label: 'White Noise', icon: Icons.blur_on_rounded, file: 'sounds/whitenoise.mp3'),
  ];

  @override
  void initState() {
    super.initState();
    _audio.addListener(_onAudioChanged);
  }

  @override
  void dispose() {
    _audio.removeListener(_onAudioChanged);
    super.dispose();
  }

  void _onAudioChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _toggleSound(_AmbientSound sound) async {
    if (_audio.currentSoundId == sound.id) {
      await _audio.stop();
    } else {
      await _audio.play(sound.id, sound.label, sound.file);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPlaying = _audio.isPlaying;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.white, size: 18),
                  ),
                  const Text('JoyAmbients', style: TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                children: [
                  const Text(
                    'Play a focus sound while you study — it keeps playing across the app',
                    style: TextStyle(color: AppColors.textTertiary, fontSize: 13),
                  ),
                  const SizedBox(height: 20),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.1,
                    children: _sounds.map((sound) {
                      final active = _audio.currentSoundId == sound.id;
                      return GlassCard(
                        borderRadius: 18,
                        tinted: active,
                        onTap: () => _toggleSound(sound),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: active ? AppColors.purple : AppColors.glassFill,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                sound.icon,
                                color: active ? AppColors.white : AppColors.purpleLight,
                                size: 26,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              sound.label,
                              style: TextStyle(
                                color: active ? AppColors.white : AppColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (active) ...[
                              const SizedBox(height: 4),
                              const Text('Playing', style: TextStyle(color: AppColors.purpleLight, fontSize: 10)),
                            ],
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 28),
                  if (isPlaying) ...[
                    const Text('Volume', style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.volume_down_rounded, color: AppColors.textTertiary, size: 20),
                        Expanded(
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: AppColors.purple,
                              inactiveTrackColor: AppColors.glassFill,
                              thumbColor: AppColors.purple,
                              overlayColor: AppColors.glassPurpleFill,
                            ),
                            child: Slider(
                              value: _audio.volume,
                              onChanged: _audio.setVolume,
                            ),
                          ),
                        ),
                        const Icon(Icons.volume_up_rounded, color: AppColors.textTertiary, size: 20),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _audio.stop,
                        icon: const Icon(Icons.stop_rounded, size: 18),
                        label: const Text('Stop'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmbientSound {
  const _AmbientSound({
    required this.id,
    required this.label,
    required this.icon,
    required this.file,
  });

  final String id;
  final String label;
  final IconData icon;
  final String file;
}