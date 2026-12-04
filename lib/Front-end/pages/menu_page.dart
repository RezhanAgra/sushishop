import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sushishop/Front-end/components/button.dart';
import 'package:sushishop/Front-end/models/food.dart';
import 'package:sushishop/Front-end/theme/colors.dart';
import 'package:sushishop/Front-end/components/food_tile.dart';
import 'package:sushishop/Front-end/pages/food_details_page.dart';
class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State <MenuPage> createState() =>  MenuPageState();
}

class MenuPageState extends State<MenuPage> {

//Food Menu 
List<Food> foodMenu = [
  //Salmon Sushi
  Food(
    name: 'Salmon Sushi',
    rating: '4.9',
    price: '21.00',
    imageUrl: 'lib/Front-end/images/salmon_sushi.png',
  ),
  
  //Tuna Sushi
  Food(
    name: 'Tuna',
    rating: '4.8',
    price: '23.00',
    imageUrl: 'lib/Front-end/images/tuna.png',
  )
];

//navigate to fooditem details pages
void navigateToFoodDetails(int index){
  Navigator.push(context, MaterialPageRoute(builder: (context) => FoodDetailsPages(food: foodMenu[index]),),);
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    backgroundColor: Colors.grey[300],
    appBar: AppBar(
    
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: Icon(
        Icons.menu,
        color: Colors.grey[900],
        ),
        title: Text('Tokyo Sushi', style: TextStyle(color: Colors.grey[900]),),
    ),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //promo banner
        Container(
          decoration: BoxDecoration(
            color: primaryColor,
            borderRadius: BorderRadius.circular(20),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 25),
          padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 30),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start, 
                children: [
                  //promo message
                  Text('Get 32% promo', style: GoogleFonts.dmSerifDisplay(color: Colors.white, fontSize: 20)),

                  const SizedBox(height: 20),

                  //reedem button
                  Mybutton(
                    text: 'Redeem',
                    onTap: () {},
                  ),
                ],
              ),

                //Image
                Image.asset(
                  'lib/Front-end/images/many_sushi.png',
                    height: 100,
                ),
            
            ],
          ),
        ),
         const SizedBox(height: 25),
        //search bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: TextField(
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white),
                borderRadius: BorderRadius.circular(20),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white),
                borderRadius: BorderRadius.circular(20),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white),
                borderRadius: BorderRadius.circular(20),
              ),
              hintText: "Search Here...",
            ),
          ),
        ),
        
        const SizedBox(height: 25),
        //menu list 
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Text("Food Menu", style: TextStyle(
            fontWeight: FontWeight.bold, 
            color: Colors.grey[900],
            fontSize: 18,
            ),
            ),
        ),

        const SizedBox(height: 10),

        Expanded(
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: foodMenu.length,
            itemBuilder: (context, index) => FoodTile(
              food: foodMenu[index],
              onTap: () => navigateToFoodDetails(index),
            ),
          ),
        ),

        const SizedBox(height: 25),
        
        //Popular food
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(20),
          ),
          margin: const EdgeInsets.only(left: 25, right: 25, bottom: 25),
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            //image
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.asset(
                  'lib/Front-end/images/salmon_sushi.png',
                  height: 100,
                ),
                
                const SizedBox(width: 20),
                
                //name and price
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //name
                    Text('Salmon Sushi', style: GoogleFonts.dmSerifDisplay(fontSize: 18),
                    ),  
                
                    const SizedBox(height: 10),
                
                    //price
                    Text('\$21.00', 
                    style: TextStyle(
                      color: Colors.grey[700]),
                    ),
                  ],
                ),
              ],
            ),

                //heart
                const Icon(
                Icons.favorite_outline,
                color: Colors.grey, 
                size:28,
            ),
          ],
          ),
        ),
      ],
    ),
    );
  }
}
