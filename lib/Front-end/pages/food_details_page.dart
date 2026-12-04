import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sushishop/Front-end/components/food_image.dart';
import 'package:sushishop/Front-end/components/button.dart';
import 'package:provider/provider.dart';
import 'package:sushishop/Front-end/models/food.dart';
import 'package:sushishop/Front-end/models/shop.dart';
import 'package:sushishop/Front-end/theme/colors.dart';
import 'package:sushishop/Front-end/utils/format.dart';
import 'package:sushishop/Front-end/components/animations.dart';


class FoodDetailsPages extends StatefulWidget {
  final Food food;

  /// Hero tag of the image tapped on the previous page, if any.
  final Object? heroTag;
  const FoodDetailsPages({super.key, required this.food, this.heroTag});

  @override
  State<FoodDetailsPages> createState() => _FoodDetailsPagesState();
}

class _FoodDetailsPagesState extends State<FoodDetailsPages> {

  //Quantity
  int quantityCount = 1;

  //Decrement Quantity
  void decrementQuantity() {
    setState(() {
      if (quantityCount > 1) quantityCount--;
    });
  }

  //Add To Cart
  void addToCart() {
    context.read<Shop>().addToCart(widget.food, quantityCount);
    // Capture these before popping: this page's context is gone afterwards.
    final navigator = Navigator.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$quantityCount x ${widget.food.name} added to cart'),
        action: SnackBarAction(
          label: 'View Cart',
          onPressed: () => navigator.pushNamed('/cart_page'),
        ),
      ),
    );
    navigator.pop();
  }

  //Increment Quantity
    void incrementQuantity(){
      setState(() {
        quantityCount++;
      });
    }

  @override
  Widget build(BuildContext context) {
    final food = widget.food;
    final isFavorite = context.watch<Shop>().isFavorite(food);
    return Scaffold(
      backgroundColor: Colors.grey[300],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.grey[900],
        actions: [
          IconButton(
            onPressed: () => context.read<Shop>().toggleFavorite(food),
            icon: AnimatedHeart(
              isFavorite: isFavorite,
              inactiveColor: Colors.grey[900]!,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Scrollable content (image, rating, name, description)
          Expanded(
            child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        children: [
          //image
          widget.heroTag == null
              ? FoodImage(food.imagePath, height: 150)
              : Hero(
                  tag: widget.heroTag!,
                  child: FoodImage(food.imagePath, height: 150),
                ),

          const SizedBox(height: 25),

          //rating
          Row(
            children: [
              Icon(Icons.star, color: Colors.yellow[800]),
              const SizedBox(width: 5),
              Text(
                food.rating.toString(),
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          //name
          Text(food.name, 
          style: GoogleFonts.dmSerifDisplay
          (fontSize: 28)
          ),

          const SizedBox(height: 10),

           //Description
          Text(
            "Description",
            style: TextStyle(
              color: Colors.grey[900],
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),

            const SizedBox(height: 10),

            Text(food.description,
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.bold,
                fontSize: 14,
                height: 1.6,
              ),
            ),

            const SizedBox(height: 25),
        ],
            ),
          ),

           // price + quantity + add to cart button (full width, stuck to bottom)
          Container(
            width: double.infinity,
            color: primaryColor,
            padding: const EdgeInsets.fromLTRB(25, 10, 25, 20),
            child: Column(children: [
              // Price + Quantity
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                  //Price
                    Text(formatRupiah(widget.food.price * quantityCount),
                    style: TextStyle(color: Colors.white, 
                    fontWeight: FontWeight.bold, 
                    fontSize: 18
                      ),
                    ),
                  
                  //Quantity
                  Row(
                    children: [
                    // Minus Button 
                  Container(
                    decoration: BoxDecoration(
                      color: secondaryColor,
                      shape: BoxShape.circle,
                      ),
                    child: IconButton(
                    icon: const Icon(Icons.remove, 
                    color: Colors.white,
                      ),
                    onPressed: decrementQuantity,
                    ),
                  ),
                    // Quantity Count
                    Text(quantityCount.toString(), 
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      ),
                    ),
                    //Plus Button
                  Container(
                    decoration: BoxDecoration(
                      color: secondaryColor,
                      shape: BoxShape.circle,
                      ),
                    child: IconButton(
                    icon: const Icon(Icons.add,
                    color: Colors.white,
                      ),
                    onPressed: incrementQuantity,
                    ),
                  ),
                  ],),
                ],),

              const SizedBox(height: 10),

              //Add to cart Button (full width + oval)
              SizedBox(
                width: double.infinity,
                child: Mybutton(
                  text: "Add To Cart",
                  onTap: addToCart,
                ),
              ),
            ],),
          ),
        ],
      ),
    );
  }
}
