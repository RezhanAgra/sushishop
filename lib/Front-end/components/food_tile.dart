import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sushishop/Front-end/models/food.dart';
class FoodTile extends StatelessWidget {
  final Food food;
  final void Function()? onTap;
  const FoodTile({
  super.key, 
  required this.food,
  this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
            Image.asset(
              food.imageUrl,
              height: 120,
            ),
      
            //text
            Text(food.name, style: GoogleFonts.dmSerifDisplay(fontSize: 20),
            ),
      
            //price and rating
            SizedBox(
              width: 160,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  
                  //price
                  Text('\$${food.price}', style: GoogleFonts.dmSerifDisplay(fontSize: 20),),
                  const SizedBox(width: 4,),
                  //rating
                  Icon(Icons.star, color: Colors.yellow[700], size: 18,),
                  Text(food.rating, style: GoogleFonts.dmSerifDisplay(fontSize: 18),),
                ],),
            )
          ],
        ),
      ),
    );
  }
}