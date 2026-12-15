import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'app_theme.dart';
import 'commands.dart';
import 'hm10_link.dart';
import 'scan_page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Greep',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const ControlPage(),
      );
}

class ControlPage extends StatefulWidget {
  const ControlPage({super.key});

  @override
  State<ControlPage> createState() => _ControlPageState();
}

class _ControlPageState extends State<ControlPage> {
  final Hm10Link link = Hm10Link();
  bool busy = false;

  // true = last command for that servo was "trek" (pulled)
  final Map<int, bool> pulled = {1: false, 2: false, 3: false};

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _connect() async {
    if (busy) return;
    final device = await Navigator.push<BluetoothDevice>(
      context,
      MaterialPageRoute(builder: (_) => const ScanPage()),
    );
    if (device == null) return;
    link.selectDevice(device);
    setState(() => busy = true);
    try {
      await link.connect();
    } catch (e) {
      _toast('Verbinden mislukt: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _send(String command) async {
    try {
      await link.send('$command\n');
    } catch (e) {
      _toast('Versturen mislukt: $e');
    }
  }

  Future<void> _onTile(FingerCommand c) async {
    final servo = c.servo;
    if (servo == null) {
      await _send(releaseCommand);
      return;
    }
    final willPull = !(pulled[servo] ?? false);
    setState(() => pulled[servo] = willPull);
    await _send('${willPull ? 'trek' : 'duw'} $servo');
  }

  @override
  void dispose() {
    link.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ValueListenableBuilder<bool>(
          valueListenable: link.connected,
          builder: (context, isConnected, _) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              _Header(onScan: _connect),
              const SizedBox(height: 40),
              Text(
                'Bedien je hand.',
                style: text.displaySmall?.copyWith(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.5,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Verbind met de module en stuur een commando.',
                style: text.bodyLarge,
              ),
              const SizedBox(height: 28),
              _StatusCard(
                connected: isConnected,
                onPressed: isConnected ? link.disconnect : _connect,
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.1,
                children: [
                  for (final c in fingerCommands)
                    _CommandTile(
                      icon: c.icon,
                      label: c.label,
                      sublabel: c.servo == null
                          ? null
                          : ((pulled[c.servo] ?? false) ? 'Duw' : 'Trek'),
                      enabled: isConnected,
                      color: c.servo == null ? AppColors.orange : null,
                      onTap: () => _onTile(c),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Small building blocks ----------

class _Header extends StatelessWidget {
  const _Header({required this.onScan});
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        ClipOval(
          child: Image.asset(
            'assets/icon/splash_logo.png',
            width: 32,
            height: 32,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.circle, color: AppColors.mint, size: 32),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'Greep',
          style: text.titleLarge?.copyWith(
            color: AppColors.teal,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: onScan,
          icon: const Icon(Icons.bluetooth_searching),
          color: AppColors.teal,
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.connected, required this.onPressed});
  final bool connected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(28),
      ),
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
                  'Module',
                  style: text.titleMedium?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  connected ? 'Verbonden' : 'Niet verbonden',
                  style: text.bodyMedium?.copyWith(
                    color: connected ? AppColors.teal : AppColors.orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: onPressed,
            child: Text(connected ? 'Verbreek' : 'Verbind'),
          ),
        ],
      ),
    );
  }
}

class _CommandTile extends StatelessWidget {
  const _CommandTile({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
    this.sublabel,
    this.color,
  });
  final IconData icon;
  final String label;
  final String? sublabel; // shows what the next tap does (Trek / Duw)
  final bool enabled;
  final VoidCallback onTap;
  final Color? color; // optional custom color, e.g. orange for the stop button

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(28);
    return Material(
      color: enabled ? (color ?? AppColors.teal) : AppColors.card,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            height: 110,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  size: 28,
                  color: enabled
                      ? (color == null ? AppColors.mint : Colors.white)
                      : AppColors.muted,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: text.titleMedium?.copyWith(
                        color: enabled ? Colors.white : AppColors.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (sublabel != null)
                      Text(
                        sublabel!,
                        style: text.bodyMedium?.copyWith(
                          color: enabled ? AppColors.mint : AppColors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}