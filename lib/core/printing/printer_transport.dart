import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/utils/logger.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

/// A printer the phone is paired with (Android Bluetooth settings).
class PairedPrinter {
  const PairedPrinter(this.name, this.address);
  final String name;
  final String address;
}

/// The wire to the printer. Swappable in tests (and later USB / Wi-Fi).
abstract class PrinterTransport {
  /// Asks for "Nearby devices" (Android 12+). true = allowed.
  Future<bool> askPermission();
  Future<bool> bluetoothOn();
  Future<List<PairedPrinter>> paired();
  Future<bool> connect(String address);
  Future<bool> write(List<int> bytes);
  Future<void> disconnect();
}

/// Bluetooth (classic SPP) thermal printers via print_bluetooth_thermal.
class BluetoothPrinterTransport implements PrinterTransport {
  const BluetoothPrinterTransport();

  @override
  Future<bool> askPermission() =>
      _safe(() => PrintBluetoothThermal.isPermissionBluetoothGranted, false);

  @override
  Future<bool> bluetoothOn() =>
      _safe(() => PrintBluetoothThermal.bluetoothEnabled, false);

  @override
  Future<List<PairedPrinter>> paired() => _safe(
    () async => [
      for (final p in await PrintBluetoothThermal.pairedBluetooths)
        PairedPrinter(p.name, p.macAdress),
    ],
    const <PairedPrinter>[],
  );

  @override
  Future<bool> connect(String address) async {
    if (await _safe(() => PrintBluetoothThermal.connectionStatus, false)) {
      return true;
    }
    return _safe(
      () => PrintBluetoothThermal.connect(macPrinterAddress: address),
      false,
    );
  }

  @override
  Future<bool> write(List<int> bytes) =>
      _safe(() => PrintBluetoothThermal.writeBytes(bytes), false);

  @override
  Future<void> disconnect() async {
    await _safe(() => PrintBluetoothThermal.disconnect, false);
  }

  static Future<T> _safe<T>(Future<T> Function() f, T fallback) async {
    try {
      return await f();
    } catch (e, st) {
      AppLogger.e('printer', error: e, stackTrace: st, tag: 'printer');
      return fallback;
    }
  }
}

final printerTransportProvider = Provider<PrinterTransport>(
  (ref) => const BluetoothPrinterTransport(),
);
