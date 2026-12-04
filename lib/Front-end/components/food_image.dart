import 'package:material_ui/material_ui.dart';

/// Shows a menu image from the app bundle or, for items added later from the
/// Supabase dashboard, from an http(s) URL.
class FoodImage extends StatelessWidget {
  final String path;
  final double height;

  const FoodImage(this.path, {super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    final fallback = SizedBox(
      height: height,
      width: height,
      child: Icon(Icons.set_meal, size: height * 0.6, color: Colors.grey),
    );
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        height: height,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return Image.asset(path, height: height, errorBuilder: (_, _, _) => fallback);
  }
}
