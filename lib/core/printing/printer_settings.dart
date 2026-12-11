import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/db/database_providers.dart';
import 'package:pos/core/printing/esc_pos.dart';

/// Printer choice of THIS phone (not of the business): kept in the local
/// `meta` table, so it survives logout.
class PrinterSettings {
  const PrinterSettings({
    this.address = '',
    this.name = '',
    this.paper = PaperSize.mm58,
    this.autoPrint = false,
    this.copies = 1,
    this.alwaysImage = false,
  });

  /// Bluetooth MAC of the paired printer ('' = none chosen).
  final String address;
  final String name;
  final PaperSize paper;

  /// Print by itself after a sale.
  final bool autoPrint;

  /// 1-3 copies.
  final int copies;

  /// Image mode even for English (for printers whose font is broken).
  final bool alwaysImage;

  bool get hasPrinter => address.isNotEmpty;

  PrinterSettings copyWith({
    String? address,
    String? name,
    PaperSize? paper,
    bool? autoPrint,
    int? copies,
    bool? alwaysImage,
  }) => PrinterSettings(
    address: address ?? this.address,
    name: name ?? this.name,
    paper: paper ?? this.paper,
    autoPrint: autoPrint ?? this.autoPrint,
    copies: (copies ?? this.copies).clamp(1, 3),
    alwaysImage: alwaysImage ?? this.alwaysImage,
  );

  Map<String, dynamic> toJson() => {
    'address': address,
    'name': name,
    'paper': paper.name,
    'auto_print': autoPrint,
    'copies': copies,
    'always_image': alwaysImage,
  };

  factory PrinterSettings.fromJson(Map<String, dynamic> j) => PrinterSettings(
    address: '${j['address'] ?? ''}',
    name: '${j['name'] ?? ''}',
    paper: j['paper'] == PaperSize.mm80.name ? PaperSize.mm80 : PaperSize.mm58,
    autoPrint: j['auto_print'] == true,
    copies: ((j['copies'] as num?)?.toInt() ?? 1).clamp(1, 3),
    alwaysImage: j['always_image'] == true,
  );
}

class PrinterSettingsController extends AsyncNotifier<PrinterSettings> {
  static const _key = 'printer.settings';

  @override
  Future<PrinterSettings> build() async {
    final raw = await ref.read(metaDaoProvider).get(_key);
    if (raw == null) return const PrinterSettings();
    try {
      return PrinterSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const PrinterSettings();
    }
  }

  Future<void> save(PrinterSettings s) async {
    state = AsyncData(s);
    await ref.read(metaDaoProvider).set(_key, jsonEncode(s.toJson()));
  }
}

final printerSettingsProvider =
    AsyncNotifierProvider<PrinterSettingsController, PrinterSettings>(
      PrinterSettingsController.new,
    );
