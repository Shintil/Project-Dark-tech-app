import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'device_link.dart';

class Hm10Link implements DeviceLink {
  static final Guid _serviceUuid = Guid('FFE0');
  static final Guid _charUuid = Guid('FFE1');

  BluetoothDevice? _device;
  BluetoothCharacteristic? _char;
  final _connected = ValueNotifier<bool>(false);

  @override
  ValueListenable<bool> get connected => _connected;

  String get deviceName {
    final name = _device?.platformName ?? '';
    return name.isEmpty ? 'device' : name;
  }

  void selectDevice(BluetoothDevice device) => _device = device;

  @override
  Future<void> connect() async {
    final device = _device;
    if (device == null) throw StateError('No device selected');

    await device.connect(
      license: License.free,
      timeout: const Duration(seconds: 15),
    );

    device.connectionState.listen((state) {
      if (state == BluetoothConnectionState.disconnected) {
        _char = null;
        _connected.value = false;
      }
    });

    try {
      final services = await device.discoverServices();
      final service = services.firstWhere((s) => s.uuid == _serviceUuid);
      _char = service.characteristics.firstWhere((c) => c.uuid == _charUuid);
      _connected.value = true;
    } catch (e) {
      await device.disconnect();
      throw StateError('FFE0/FFE1 not found on this device');
    }
  }

  @override
  Future<void> disconnect() async {
    await _device?.disconnect();
    _char = null;
    _connected.value = false;
  }

  @override
  Future<void> send(String command) async {
    final c = _char;
    if (c == null) throw StateError('Not connected');
    await c.write(
      utf8.encode(command),
      withoutResponse: c.properties.writeWithoutResponse,
    );
  }
}