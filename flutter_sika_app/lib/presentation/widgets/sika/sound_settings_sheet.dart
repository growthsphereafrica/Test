import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../config/theme.dart';
import '../../../core/services/sound_service.dart';

class SoundSettingsSheet extends StatefulWidget {
  const SoundSettingsSheet({super.key});

  @override
  State<SoundSettingsSheet> createState() => _SoundSettingsSheetState();
}

class _SoundSettingsSheetState extends State<SoundSettingsSheet> {
  bool _enabled = SoundService.instance.isEnabled;
  double _speed = 1.0;
  double _pitch = 1.0;
  String _voice = 'female';

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _enabled = prefs.getBool('sound_enabled') ?? true;
      _speed = prefs.getDouble('sound_speed') ?? 1.0;
      _pitch = prefs.getDouble('sound_pitch') ?? 1.0;
      _voice = prefs.getString('sound_voice') ?? 'female';
      SoundService.instance.isEnabled = _enabled;
    });
  }

  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound_enabled', _enabled);
    await prefs.setDouble('sound_speed', _speed);
    await prefs.setDouble('sound_pitch', _pitch);
    await prefs.setString('sound_voice', _voice);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.cardBorderDark,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Kasa Nhyehyɛe / Voice Settings',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),

          SwitchListTile(
            title: const Text('Kasa / Voice'),
            subtitle: Text(_enabled ? 'Ɛyɛ adwuma / On' : 'Ɛgyae / Off'),
            value: _enabled,
            activeThumbColor: AppTheme.primaryGreen,
            onChanged: (val) {
              setState(() {
                _enabled = val;
                SoundService.instance.isEnabled = val;
              });
              _savePrefs();
            },
          ),
          const Divider(color: AppTheme.cardBorderDark),

          const Text('Mu / Voice',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() => _voice = 'female');
                    _savePrefs();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: _voice == 'female'
                          ? AppTheme.primaryGreen
                          : AppTheme.backgroundDark,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _voice == 'female'
                            ? AppTheme.primaryGreen
                            : AppTheme.cardBorderDark,
                      ),
                    ),
                    child: Center(
                      child: Text('Baabia / Female',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _voice == 'female'
                                ? Colors.white
                                : AppTheme.textSecondary,
                          )),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() => _voice = 'male');
                    _savePrefs();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: _voice == 'male'
                          ? AppTheme.primaryGreen
                          : AppTheme.backgroundDark,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _voice == 'male'
                            ? AppTheme.primaryGreen
                            : AppTheme.cardBorderDark,
                      ),
                    ),
                    child: Center(
                      child: Text('Barima / Male',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _voice == 'male'
                                ? Colors.white
                                : AppTheme.textSecondary,
                          )),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Speed', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              Text('${(_speed * 100).round()}%',
                  style: const TextStyle(fontSize: 13, color: AppTheme.primaryGreen)),
            ],
          ),
          Slider(
            value: _speed,
            min: 0.5,
            max: 2.0,
            divisions: 6,
            activeColor: AppTheme.primaryGreen,
            onChanged: (val) => setState(() => _speed = val),
            onChangeEnd: (_) => _savePrefs(),
          ),
          const SizedBox(height: 4),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Pitch', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              Text('${(_pitch * 100).round()}%',
                  style: const TextStyle(fontSize: 13, color: AppTheme.primaryGreen)),
            ],
          ),
          Slider(
            value: _pitch,
            min: 0.5,
            max: 2.0,
            divisions: 6,
            activeColor: AppTheme.accentGold,
            onChanged: (val) => setState(() => _pitch = val),
            onChangeEnd: (_) => _savePrefs(),
          ),
          const SizedBox(height: 8),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('ASA WO / DONE'),
            ),
          ),
        ],
      ),
    );
  }
}
