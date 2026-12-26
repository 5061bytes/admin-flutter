import 'package:karrgo_admin_f/core/ui/ui.dart';

class ServiceMap extends StatelessWidget {
  const ServiceMap(this.art, {super.key});
  final Art art;
  @override
  Widget build(BuildContext context) {
    final height = switch (art) {
      Art.mobileMap => 150.0,
      Art.loginMap => 192.0,
      Art.areaMap => 180.0,
      _ => 214.0,
    };
    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: ColoredBox(
        color: const Color(0xffe8f2ef),
        child: SizedBox(
          height: height,
          child: LayoutBuilder(
            builder: (context, c) => Stack(
              children: [
                art.background,
                for (final (name, x, y) in [
                  (context.strings.zoneA, 0.07, 0.77),
                  (context.strings.zoneB, 0.56, 0.65),
                  (context.strings.zoneC, 0.68, 0.12),
                ])
                  Positioned(
                    left: x * c.maxWidth,
                    top: y * height,
                    right: 2,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Label(name, size: 11, weight: bold),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
