import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sushishop/Front-end/components/button.dart';

class IntroPages extends StatelessWidget {
  const IntroPages({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 138, 60, 55),
      body: SafeArea(
        child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const SizedBox(height: 25),

            //Shop Name
            Text(
              "TOKYO SUSHI",
              style: GoogleFonts.dmSerifDisplay(
                fontSize: 28,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 25),
            
            //icon
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(50.0),
                child: Center(
                  child: Image.asset(
                    'lib/Front-end/images/salmon_eggs.png',
                  ),
                ),
              ),
            ),

            //title
            Text(
              "The Taste Of Japanese Food",
              style: GoogleFonts.dmSerifDisplay(
                fontSize: 50,
                color: Colors.white,
              ),
            ), 
            
            const SizedBox(height: 10),
            
            //subtitle
            Text(
              "Feel the taste of the most popular Japanese food from anywhere and anytime",
                style: TextStyle(
                  color: Colors.grey[200],
                  height: 2,
                ),
              ),
            
            const SizedBox(height: 25),

            //get started button
            Mybutton(text: "Get Started"
            , onTap: () {
              //go to menu page
              // Replace the intro so "back" doesn't return to it.
              Navigator.pushReplacementNamed(context, '/home');
            },),
          
          ],
        ),
      ),
      ),
    );
  }
}
