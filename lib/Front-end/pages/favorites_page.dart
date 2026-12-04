import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sushishop/Front-end/components/food_image.dart';
import 'package:provider/provider.dart';
import 'package:sushishop/Front-end/models/shop.dart';
import 'package:sushishop/Front-end/pages/food_details_page.dart';
import 'package:sushishop/Front-end/utils/format.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<Shop>();
    final favorites = shop.favorites;

    return Scaffold(
      backgroundColor: Colors.grey[300],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.grey[900],
        title: Text('Favorites', style: GoogleFonts.dmSerifDisplay(fontSize: 24)),
      ),
      body: favorites.isEmpty
          ? Center(
              child: Text(
                'No favorites yet.\nTap the ♡ on a dish to save it here.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[700], fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final food = favorites[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    leading: FoodImage(food.imagePath, height: 50),
                    title: Text(food.name,
                        style: GoogleFonts.dmSerifDisplay(fontSize: 18)),
                    subtitle: Text(formatRupiah(food.price)),
                    trailing: IconButton(
                      icon: const Icon(Icons.favorite, color: Colors.red),
                      onPressed: () => shop.toggleFavorite(food),
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FoodDetailsPages(food: food),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
