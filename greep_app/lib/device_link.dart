import 'package:flutter/foundation.dart';

abstract class DeviceLink {
  ValueListenable<bool> get connected;
  Future<void> connect();
  Future<void> disconnect();
  Future<void> send(String command);
}