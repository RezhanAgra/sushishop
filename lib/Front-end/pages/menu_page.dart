import 'package:material_ui/material_ui.dart';
import 'package:sushishop/Front-end/components/food_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:sushishop/Front-end/components/button.dart';
import 'package:sushishop/Front-end/models/food.dart';
import 'package:sushishop/Front-end/models/shop.dart';
import 'package:sushishop/Front-end/theme/colors.dart';
import 'package:sushishop/Front-end/components/food_tile.dart';
import 'package:sushishop/Front-end/pages/food_details_page.dart';
import 'package:sushishop/Front-end/components/app_drawer.dart';
import 'package:sushishop/Front-end/utils/format.dart';
import 'package:sushishop/Front-end/components/animations.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => MenuPageState();
}

class MenuPageState extends State<MenuPage> {
  String searchQuery = '';

  //navigate to fooditem details pages
  void navigateToFoodDetails(Food food, {Object? heroTag}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FoodDetailsPages(food: food, heroTag: heroTag),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<Shop>();

    if (shop.menu.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.grey[300],
        drawer: const AppDrawer(),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.grey[900],
          title: const Text('Tokyo Sushi'),
        ),
        body: Center(
          child: shop.isLoading
              ? const CircularProgressIndicator()
              : Padding(
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        shop.loadError ?? 'The menu is empty right now',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[800]),
                      ),
                      const SizedBox(height: 15),
                      FilledButton(
                        style:
                            FilledButton.styleFrom(backgroundColor: primaryColor),
                        onPressed: shop.load,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
        ),
      );
    }

    final foodMenu = shop.search(searchQuery);
    final popularFood = shop.menu.reduce(
      (a, b) => a.rating >= b.rating ? a : b,
    );

    return Scaffold(
      backgroundColor: Colors.grey[300],
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu, color: Colors.grey[900]),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text('Tokyo Sushi', style: TextStyle(color: Colors.grey[900])),
        actions: [
          //cart button with item count
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/cart_page'),
            icon: PopOnChange(
              trigger: shop.totalItems,
              child: Badge(
                isLabelVisible: shop.totalItems > 0,
                label: Text('${shop.totalItems}'),
                child: Icon(Icons.shopping_cart, color: Colors.grey[900]),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 25),
        children: [
          //promo banner
          FadeSlideIn(
            child: Container(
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
                      Text(
                        'Get ${Shop.bannerPercent}% promo',
                        style: GoogleFonts.dmSerifDisplay(
                          color: Colors.white,
                          fontSize: 20,
                        ),
                      ),

                      const SizedBox(height: 20),

                      //reedem button
                      Mybutton(
                        text: shop.promoApplied ? 'Redeemed' : 'Redeem',
                        onTap: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          final error = await shop.redeemPromo();
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                error ??
                                    '${shop.voucherPercent}% discount will be applied at checkout',
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  //Image
                  Floating(
                    child: Image.asset(
                      'lib/Front-end/images/many_sushi.png',
                      height: 100,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 25),
          //search bar
          FadeSlideIn(
            delay: const Duration(milliseconds: 100),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25.0),
              child: TextField(
                onChanged: (value) => setState(() => searchQuery = value),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderSide: const BorderSide(color: Colors.white),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Colors.white),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Colors.white),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  hintText: "Search Here...",
                ),
              ),
            ),
          ),

          const SizedBox(height: 25),
          //menu list
          FadeSlideIn(
            delay: const Duration(milliseconds: 200),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25.0),
              child: Text(
                "Food Menu",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[900],
                  fontSize: 18,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          SizedBox(
            height: 280,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: foodMenu.isEmpty
                  ? Center(
                      key: const ValueKey('empty'),
                      child: Text(
                        'No menu matches "$searchQuery"',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                    )
                  : ListView.builder(
                      key: const ValueKey('list'),
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(right: 25),
                      itemCount: foodMenu.length,
                      itemBuilder: (context, index) {
                        final food = foodMenu[index];
                        final heroTag = 'menu-${food.name}';
                        // Keyed by food so dishes that reappear after a
                        // search slide in again instead of popping in.
                        return FadeSlideIn(
                          key: ValueKey(food.name),
                          delay: Duration(milliseconds: 250 + index * 100),
                          from: const Offset(0.3, 0),
                          child: FoodTile(
                            food: food,
                            heroTag: heroTag,
                            onTap: () =>
                                navigateToFoodDetails(food, heroTag: heroTag),
                          ),
                        );
                      },
                    ),
            ),
          ),

          const SizedBox(height: 25),

          //Popular food
          FadeSlideIn(
            delay: const Duration(milliseconds: 500),
            child: PressableScale(
              onTap: () => navigateToFoodDetails(
                popularFood,
                heroTag: 'popular-${popularFood.name}',
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                ),
                margin: const EdgeInsets.symmetric(horizontal: 25),
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        //image
                        Hero(
                          tag: 'popular-${popularFood.name}',
                          child: FoodImage(popularFood.imagePath, height: 100),
                        ),

                        const SizedBox(width: 20),

                        //name and price
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            //name
                            Text(
                              popularFood.name,
                              style: GoogleFonts.dmSerifDisplay(fontSize: 18),
                            ),

                            const SizedBox(height: 10),

                            //price
                            Text(
                              formatRupiah(popularFood.price),
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                          ],
                        ),
                      ],
                    ),

                    //heart
                    IconButton(
                      onPressed: () => shop.toggleFavorite(popularFood),
                      icon: AnimatedHeart(
                        isFavorite: shop.isFavorite(popularFood),
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
