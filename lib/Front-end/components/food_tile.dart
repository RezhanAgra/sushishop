import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sushishop/Front-end/components/food_image.dart';
import 'package:sushishop/Front-end/models/food.dart';
import 'package:sushishop/Front-end/components/animations.dart';
import 'package:sushishop/Front-end/utils/format.dart';
class FoodTile extends StatelessWidget {
  final Food food;
  final void Function()? onTap;

  /// Hero tag for the image; must match the one passed to the details page.
  final Object? heroTag;
  const FoodTile({
  super.key,
  required this.food,
  this.onTap,
  this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final image = FoodImage(food.imagePath, height: 120);
    return PressableScale(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
        ),
        margin: const EdgeInsets.only(left: 25),
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            //image
            heroTag == null ? image : Hero(tag: heroTag!, child: image),
      
            //text
            Text(food.name, style: GoogleFonts.dmSerifDisplay(fontSize: 20),
            ),
      
            //price and rating
            // Sized by its content so long prices never overflow.
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                //price
                Text(formatRupiah(food.price), style: GoogleFonts.dmSerifDisplay(fontSize: 16),),
                const SizedBox(width: 16,),
                //rating
                Icon(Icons.star, color: Colors.yellow[700], size: 18,),
                Text(food.rating.toString(), style: GoogleFonts.dmSerifDisplay(fontSize: 18),),
              ],
            )
          ],
        ),
      ),
    );
  }
}