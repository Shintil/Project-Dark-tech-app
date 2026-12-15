import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'app_theme.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});
  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  @override
  void initState() {
    super.initState();
    _scan();
  }

  @override
  void dispose() {
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  Future<void> _scan() async {
    try {
      await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.locationWhenInUse,
      ].request();
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 8));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Zoeken mislukt: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(28);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Zoek module',
          style: text.titleLarge?.copyWith(
            color: AppColors.teal,
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.teal),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<List<ScanResult>>(
                stream: FlutterBluePlus.scanResults,
                initialData: const [],
                builder: (context, snap) {
                  final results = (snap.data ?? [])
                      .where((r) => r.device.platformName.isNotEmpty)
                      .toList();
                  if (results.isEmpty) {
                    return Center(
                      child: Text('Geen apparaten gevonden', style: text.bodyLarge),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final r = results[i];
                      return Material(
                        color: AppColors.card,
                        borderRadius: radius,
                        child: InkWell(
                          borderRadius: radius,
                          onTap: () {
                            FlutterBluePlus.stopScan();
                            Navigator.pop(context, r.device);
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                const CircleAvatar(
                                  radius: 22,
                                  backgroundColor: AppColors.mint,
                                  child: Icon(Icons.bluetooth, color: AppColors.teal),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        r.device.platformName,
                                        style: text.titleMedium?.copyWith(
                                          color: AppColors.ink,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(r.device.remoteId.str, style: text.bodySmall),
                                    ],
                                  ),
                                ),
                                Text('${r.rssi} dBm', style: text.bodyMedium),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: StreamBuilder<bool>(
                stream: FlutterBluePlus.isScanning,
                initialData: false,
                builder: (context, snap) {
                  final scanning = snap.data ?? false;
                  return SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: scanning ? null : _scan,
                      child: Text(scanning ? 'Zoeken...' : 'Zoek opnieuw'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}