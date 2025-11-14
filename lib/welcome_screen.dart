import 'package:flutter/material.dart';

class WelcomeScreen extends StatelessWidget {
  final String firstName;
  final VoidCallback onContinue;

  const WelcomeScreen({
    super.key,
    required this.firstName,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    String displayName = firstName.isNotEmpty ? firstName : 'User';

    return Scaffold(
      backgroundColor: const Color(0xFF646464),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(onPressed: () {}, icon: const Icon(Icons.more_horiz, color: Colors.white)),
                  IconButton(onPressed: onContinue, icon: const Icon(Icons.close, color: Colors.white)),
                ],
              ),
              const Spacer(),
              Text(
                'Welcome, $displayName!',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white, height: 1.2),
              ),
              const SizedBox(height: 20),
              RichText(
                textAlign: TextAlign.center,
                text: const TextSpan(
                  style: TextStyle(fontSize: 18, color: Colors.white, height: 1.5),
                  children: <TextSpan>[
                    TextSpan(text: 'Your creative journey continues here in the '),
                    TextSpan(
                      text: 'Color Mix Lab',
                      style: TextStyle(color: Color(0xFFFF3131), fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: '. Get ready to blend, experiment, and unleash your artistic flair. Let\'s create some vibrant masterpieces together!'),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [Color(0xAAFFFFFF), Color(0x00FFFFFF)],
                    stops: [0.8, 1.0],
                  ),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
                ),
                child: ClipOval(child: Image.asset('assets/images/logo.png', fit: BoxFit.cover)),
              ),
              const SizedBox(height: 50),
              OutlinedButton(
                onPressed: onContinue,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  side: const BorderSide(color: Colors.white, width: 2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text('Continue', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
