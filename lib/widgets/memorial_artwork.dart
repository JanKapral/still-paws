import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class MemorialArtwork extends StatelessWidget {
  const MemorialArtwork({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/memorial_scene.png',
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
                Positioned(
                  top: width * .50,
                  left: width * .24,
                  right: width * .24,
                  height: width * .12,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAD6A5),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.ink,
                        fontFamily: 'serif',
                        fontSize: 16,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
