import 'package:flutter/widgets.dart';

/// The white Salora logo (splash, login card, drawer). Decoded at the size it
/// is shown (cacheHeight), not at the file size, to save memory.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, required this.height});

  static const asset = 'assets/images/logo.png';

  final double height;

  @override
  Widget build(BuildContext context) {
    final px = (height * MediaQuery.devicePixelRatioOf(context)).round();
    return Image.asset(
      asset,
      height: height,
      cacheHeight: px,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
  }
}
