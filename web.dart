import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'config.dart';

class RobotArmControllerWeb extends StatefulWidget {
  const RobotArmControllerWeb({super.key});

  @override
  State<RobotArmControllerWeb> createState() => _RobotArmControllerWebState();
}

class _RobotArmControllerWebState extends State<RobotArmControllerWeb> {
  final List<int> _angles = [90, 90, 90, 90];
  final List<List<int>> _saved = [];
  int _poseCounter = 0;
  bool _running = false;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _startPollingRunStatus();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  void _startPollingRunStatus() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
      try {
        final uri = Uri.parse('$apiBase/get_run_pose.php');
        final res = await http.get(uri, headers: {'Accept': 'application/json'});
        if (res.statusCode == 200) {
          final data = json.decode(res.body) as Map<String, dynamic>;
          if (data['run'] == 1 && data['pose'] is Map) {
            final p = data['pose'] as Map;
            setState(() {
              _running = true;
              _angles[0] = (p['m1'] as num).round();
              _angles[1] = (p['m2'] as num).round();
              _angles[2] = (p['m3'] as num).round();
              _angles[3] = (p['m4'] as num).round();
            });
          } else {
            setState(() => _running = false);
          }
        }
      } catch (_) {
        // Silent: keep UI usable even if server is offline
      }
    });
  }

  Future<void> _resetStatusOnServer() async {
    try {
      await http.post(Uri.parse('$apiBase/update_status.php'));
    } catch (_) {}
  }

  void _reset() {
    setState(() {
      for (var i = 0; i < _angles.length; i++) {
        _angles[i] = 90;
      }
    });
  }

  void _savePose() {
    setState(() {
      _poseCounter += 1;
      _saved.add(List<int>.from(_angles));
    });
  }

  Widget _motorSlider(int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Motor ${index + 1}: ${_angles[index]}'),
        Slider(
          min: 0,
          max: 180,
          divisions: 180,
          value: _angles[index].toDouble(),
          onChanged: (v) => setState(() => _angles[index] = v.round()),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Robot Arm Control Panel',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepPurple),
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const SizedBox(height: 8),
                  const Text('Robot Arm Control Panel',
                      style:
                          TextStyle(fontSize: 26, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  _motorSlider(0),
                  _motorSlider(1),
                  _motorSlider(2),
                  _motorSlider(3),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      FilledButton.tonal(
                        onPressed: _reset,
                        child: const Text('Reset'),
                      ),
                      FilledButton.tonal(
                        onPressed: _savePose,
                        child: const Text('Save Pose'),
                      ),
                      FilledButton(
                        onPressed: () async {
                          // Tell the backend that the action is complete / reset run flag
                          await _resetStatusOnServer();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Run flag cleared')),
                            );
                          }
                        },
                        child: const Text('Run'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('Saved Poses:',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  ..._saved.asMap().entries.map((e) {
                    final i = e.key;
                    final p = e.value;
                    final label =
                        'Pose ${i + 1}: ${p[0]}, ${p[1]}, ${p[2]}, ${p[3]}';
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        title: Text(label),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.play_arrow),
                              onPressed: () {
                                setState(() {
                                  for (var j = 0; j < _angles.length; j++) {
                                    _angles[j] = p[j];
                                  }
                                });
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => setState(() => _saved.removeAt(i)),
                            )
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                  const SizedBox(height: 60),
                  if (_running)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 24.0),
                        child: Text('Running pose from server…'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}