import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sushishop/Front-end/components/button.dart';
import 'package:sushishop/Front-end/models/food.dart';
import 'package:sushishop/Front-end/theme/colors.dart';


class FoodDetailsPages extends StatefulWidget {
  final Food food;
  const FoodDetailsPages({super.key, required this.food});

  @override
  State<FoodDetailsPages> createState() => _FoodDetailsPagesState();
}

class _FoodDetailsPagesState extends State<FoodDetailsPages> {

  //Quantity
  int quantityCount = 0;
  
  //Decrement Quantity
  void decrementQuantity() {
    setState(() {
      if (quantityCount > 0) quantityCount--;
    });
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
    return Scaffold(
      backgroundColor: Colors.grey[300],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.grey[900],
      ),
      body: Column(
        children: [
          // Scrollable content (image, rating, name, description)
          Expanded(
            child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        children: [
          //image
          Image.asset(food.imageUrl, height: 150),

          const SizedBox(height: 25),

          //rating
          Row(
            children: [
              Icon(Icons.star, color: Colors.yellow[800]),
              const SizedBox(width: 5),
              Text(
                food.rating,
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

            Text("Delicate Slice, Fresh Atlantic Salmon drapes elegantly over a pillow of perfectly seasoned sushi rice. its vibrant hue and butterfly texture promise an exquisite melt-in-your-mouth experience. Paired with a whisper of wasabi and a side of traditional pickled ginger, our salmon is an ode to the purity and simplicity of authentic Japanese flavor. indulge in the ocean's bounty with each savory bite.",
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
                Row(children: [
                  //Price 
                    Text("\$${widget.food.price}", 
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
                  onTap: () {},
                ),
              ),
            ],),
          ),
        ],
      ),
    );
  }
}
