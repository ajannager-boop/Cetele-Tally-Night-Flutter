import 'package:material_ui/material_ui.dart';

/// Android Adaptive.kt paritesi: <600 dar, >=600 geniş, >=840 çok geniş.
abstract final class Adaptive {
  static const wideBreakpoint = 600.0;
  static const expandedBreakpoint = 840.0;
  static const listMaxWidth = 840.0;
  static const gridMaxWidth = 1080.0;
  static const panelWidth = 400.0;
  static const dialogMaxWidth = 560.0;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wideBreakpoint;
  static bool isExpanded(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= expandedBreakpoint;
  static bool isShortHeight(BuildContext context) =>
      MediaQuery.sizeOf(context).height < 480;
}

/// İçeriği en fazla [maxWidth] genişliğinde tutup yatayda ortalar.
class AdaptiveContent extends StatelessWidget {
  const AdaptiveContent({
    super.key,
    required this.child,
    this.maxWidth = Adaptive.listMaxWidth,
  });
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}
