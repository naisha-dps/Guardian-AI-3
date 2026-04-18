// Guardian AI — Control Panel Screen
// =====================================
// Manual controls for siren, flash, and ultrasonic deterrents.
// Large buttons with clear icons — usable in the dark by farmers.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/api_service.dart';
import '../theme.dart';

// Selected device ID — in production, let user pick from a device list
const String kDeviceId = 'pi-001';

class ControlPanelScreen extends ConsumerStatefulWidget {
  const ControlPanelScreen({super.key});
  @override
  ConsumerState<ControlPanelScreen> createState() => _ControlPanelScreenState();
}

class _ControlPanelScreenState extends ConsumerState<ControlPanelScreen> {
  Map<String, bool> _state = {'siren': false, 'flash': false, 'ultra': false};
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetchStatus();
  }

  Future<void> _fetchStatus() async {
    try {
      final status = await ref.read(apiServiceProvider).fetchActuatorStatus(kDeviceId);
      setState(() => _state = {'siren': false, 'flash': false, 'ultra': false, ...status});
    } catch (_) {}
  }

  Future<void> _toggle(String actuator) async {
    final isOn   = _state[actuator] ?? false;
    final command = '${actuator.toUpperCase()}_${isOn ? "OFF" : "ON"}';
    setState(() { _state[actuator] = !isOn; _loading = true; });
    final ok = await ref.read(apiServiceProvider).sendControlCommand(
      deviceId: kDeviceId,
      command : command,
    );
    if (!ok && mounted) {
      // Revert on failure
      setState(() => _state[actuator] = isOn);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Command failed — check connection')));
    }
    setState(() => _loading = false);
  }

  Future<void> _allOff() async {
    await ref.read(apiServiceProvider).sendControlCommand(
      deviceId: kDeviceId, command: 'ALL_OFF');
    setState(() => _state = {'siren': false, 'flash': false, 'ultra': false});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Control Panel'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_outlined), onPressed: _fetchStatus),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // Device info card
          Card(
            child: ListTile(
              leading : const Icon(Icons.router_outlined, color: GuardianTheme.primary),
              title   : Text(kDeviceId,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Raspberry Pi — Field Unit 1'),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color       : GuardianTheme.primary.withOpacity(0.12),
                  borderRadius: const BorderRadius.all(Radius.circular(20)),
                ),
                child: const Text('Connected',
                    style: TextStyle(color: GuardianTheme.primary, fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Deterrent toggle cards — big, icon-first for low-light use
          _DeterrentTile(
            label    : 'Siren',
            sublabel : 'Loud alarm horn',
            icon     : Icons.volume_up_rounded,
            active   : _state['siren'] ?? false,
            color    : GuardianTheme.danger,
            onToggle : () => _toggle('siren'),
          ),
          const SizedBox(height: 12),
          _DeterrentTile(
            label    : 'Flash Light',
            sublabel : 'Strobe deterrent',
            icon     : Icons.flashlight_on_rounded,
            active   : _state['flash'] ?? false,
            color    : GuardianTheme.warning,
            onToggle : () => _toggle('flash'),
          ),
          const SizedBox(height: 12),
          _DeterrentTile(
            label    : 'Ultrasonic',
            sublabel : '40kHz animal repeller',
            icon     : Icons.graphic_eq_rounded,
            active   : _state['ultra'] ?? false,
            color    : const Color(0xFF7C3AED),
            onToggle : () => _toggle('ultra'),
          ),
          const SizedBox(height: 28),

          // Emergency all-off button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed  : _allOff,
              icon       : const Icon(Icons.power_settings_new, color: GuardianTheme.danger),
              label      : const Text('Turn Everything OFF',
                  style: TextStyle(color: GuardianTheme.danger, fontWeight: FontWeight.w600)),
              style      : OutlinedButton.styleFrom(
                side       : const BorderSide(color: GuardianTheme.danger),
                padding    : const EdgeInsets.symmetric(vertical: 14),
                shape      : const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _DeterrentTile extends StatelessWidget {
  final String   label, sublabel;
  final IconData icon;
  final bool     active;
  final Color    color;
  final VoidCallback onToggle;

  const _DeterrentTile({
    required this.label, required this.sublabel, required this.icon,
    required this.active, required this.color, required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color       : active ? color.withOpacity(0.1) : Theme.of(context).cardTheme.color,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border      : Border.all(
          color: active ? color : Theme.of(context).colorScheme.outlineVariant,
          width: active ? 1.5 : 0.5,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48, height: 48,
          decoration: BoxDecoration(
            color       : active ? color : color.withOpacity(0.12),
            borderRadius: const BorderRadius.all(Radius.circular(12)),
          ),
          child: Icon(icon, color: active ? Colors.white : color, size: 24),
        ),
        title   : Text(label,
            style: TextStyle(fontWeight: FontWeight.w700,
                color: active ? color : null)),
        subtitle: Text(sublabel),
        trailing: Switch(
          value      : active,
          onChanged  : (_) => onToggle(),
          activeColor: color,
        ),
      ),
    );
  }
}