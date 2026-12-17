
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:elan/data/wardrobe_store.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolors.beige,

      body: SingleChildScrollView(
        child: Column(
          children: [

            // TOP NAVBAR
            Container(
              height: 48, // CHANGE: Navbar height
              color: Appcolors.maroon,
              padding: const EdgeInsets.symmetric(horizontal: 25),

              child: Row(
                children: [
                  _navItem(context, 'Home', '/home'),
                  _navItem(context, 'About Us', '/about'),
                  _navItem(context, 'Wardrobe', '/wardrobe'),
                  AnimatedBuilder(
                    animation: WardrobeStore.instance,
                    builder: (context, child) {
                      final empty = WardrobeStore.instance.isEmpty;
                      return TextButton(
                        onPressed: empty ? null : () => context.go('/try-on'),
                        child: Text('Try-On',
                            style: TextStyle(
                                color: empty ? Colors.white38 : Colors.white,
                                fontFamily: 'Gelasio',
                                fontSize: 13)),
                      );
                    },
                  ),
                  _navItem(context, 'Profile', '/profile'),

                  const Spacer(),

                  // LOGO (currently commented out)
                  // const Text(
                  //   'Élan',
                  //   style: TextStyle(
                  //     fontFamily: 'Island Moments',
                  //     fontSize: 42,
                  //     color: Colors.white,
                  //   ),
                  // ),
                ],
              ),
            ),

            // HERO SECTION
            Container(
              height: 300, // CHANGE: Hero image height
              width: double.infinity,
              margin: const EdgeInsets.symmetric(
                horizontal: 25,
                vertical: 15,
              ),

              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),

                image: const DecorationImage(
                  image: AssetImage('assets/images/home.png'),
                  fit: BoxFit.cover,
                  alignment: Alignment(0, -0.4),
                ),
              ),

              child: Stack(
                alignment: Alignment.center,
                children: [

                  // HERO LOGO
                  const Center(
                    child: Text(
                      'Élan',
                      style: TextStyle(
                        fontFamily: 'Island Moments',
                        fontSize: 250,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  // EXPLORE NOW
                  Positioned(
                    left: 20,
                    bottom: 20,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Appcolors.buttonBeige,
                        foregroundColor: Appcolors.maroon,
                      ),
                      child: const Text('Explore Now →'),
                    ),
                  ),
                ],
              ),
            ),

            // HOW ÉLAN WORKS
            const Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 10,
                ),

                child: Text(
                  'How Élan Works',
                  style: TextStyle(
                    fontFamily: 'Gelasio',
                    fontSize: 23,
                    color: Appcolors.maroon,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // HORIZONTAL CAROUSEL
            SizedBox(
              height: 145,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 25),

                children: [

                  _featureCard(
                    'Create Your Profile',
                    'Enter your basic body and face details and get your body shape, face shape, and color palette.',
                    'Create',
                    () => context.go('/profile'),
                  ),

                  const SizedBox(width: 30),

                  _featureCard(
                    'Build Your Wardrobe',
                    'Upload your clothes and accessories. él​an organizes them by category and color for easy access.',
                    'Build',
                    () => context.go('/wardrobe'),
                  ),

                  const SizedBox(width: 30),

                  _featureCard(
                    'Try Your Outfit',
                    'Preview selected clothing combinations using the 2D virtual try-on feature.',
                    'Try Now',
                    () => context.go('/try-on'),
                  ),

                  const SizedBox(width: 30),

                  _featureCard(
                    'Plan Your Looks',
                    'Add your week’s schedule and Use the weekly planner to organize what you want to wear.',
                    'Plan',
                    () => context.go('/planner'),
                  ),

                  const SizedBox(width: 30),

                  _featureCard(
                    'Saved Collection',
                    'helps you save time when you are running late and dont have time to put together a new outfit. Simply pick a saved look and get ready in no time.',
                    'Try Now',
                    () => context.go('/saved-looks'),
                  ),

                  const SizedBox(width: 30),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // ABOUT US SECTION
            Container(
              height: 350,
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 30),
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Appcolors.abtUs,
                borderRadius: BorderRadius.circular(18),
              ),

              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    'About Us',
                    style: TextStyle(
                      fontFamily: 'Gelasio',
                      fontSize: 22,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 15),

                  Text(
                    'Style that feels like you.',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 15),

                  Text(
                    'Élan is a virtual wardrobe and personal styling '
                    'platform designed to make getting dressed easier, '
                    'smarter and more personal. We bring your wardrobe, '
                    'style preferences and everyday outfit planning '
                    'together in one place.\n\n'
                    'From organizing the clothes you already own to '
                    'discovering outfit combinations and visualizing '
                    'your look, Élan helps you make confident styling '
                    'choices without the everyday “What should I wear?” '
                    'struggle.\n\n'
                    'Our goal is simple — less time deciding, more time '
                    'feeling good in what you wear.',
                    style: TextStyle(
                      fontSize: 18,
                      height: 1.4,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // TESTIMONIALS HEADING
            const Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 30),
                child: Text(
                  'Testimonials',
                  style: TextStyle(
                    fontFamily: 'Gelasio',
                    fontSize: 23,
                    color: Appcolors.maroon,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // TESTIMONIAL CARDS
            SizedBox(
              height: 190, // CHANGE: Testimonial card height
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),

                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

                    Expanded(
                      child: _testimonial(
                        'Steve Henderson',
                        'The weekly planner is a game changer. '
                        'I can decide what I will wear before the week starts.',
                        'assets/images/testimo-1.png',
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: _testimonial(
                        'Riya Chaturvedi',
                        'My wardrobe feels completely different. '
                        'I can organize my clothes and save my favourites.',
                        'assets/images/testimo-2.png',
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: _testimonial(
                        'Nadeem Kallam',
                        'Finally, I know what to wear! '
                        'It makes getting dressed so much easier.',
                        'assets/images/testimo-3.png',
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // REUSABLE NAVBAR BUTTON
  Widget _navItem(
    BuildContext context,
    String title,
    String route,
  ) {
    return TextButton(
      onPressed: () => context.go(route),

      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontFamily: 'Gelasio',
          fontSize: 13,
        ),
      ),
    );
  }

  // REUSABLE FEATURE CARDS
  Widget _featureCard(
    String title,
    String description,
    String buttonText,
    VoidCallback onPressed,
  ) {
    return Container(
      width: 250, // CHANGE: Card width
      margin: const EdgeInsets.only(right: 15),
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: Appcolors.cardDark,
        borderRadius: BorderRadius.circular(15),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'Gelasio',
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 5),

          Expanded(
            child: Text(
              description,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
              ),
            ),
          ),

          Center(
            child: SizedBox(
              height: 25,
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Appcolors.maroon,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                ),

                child: Text(
                  buttonText,
                  style: const TextStyle(fontSize: 10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // REUSABLE TESTIMONIAL CARDS
  Widget _testimonial(
    String name,
    String review,
    String imagePath,
  ) {
    return Container(
      padding: const EdgeInsets.all(13),

      decoration: BoxDecoration(
        color: Appcolors.buttonBeige,
        borderRadius: BorderRadius.circular(17),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // PROFILE IMAGE + NAME
          Row(
            children: [

              CircleAvatar(
                radius: 19, // CHANGE: Round image size
                backgroundImage: AssetImage(imagePath),
              ),

              const SizedBox(width: 7),

              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // REVIEW
          Expanded(
            child: Text(
              '"$review"',
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
