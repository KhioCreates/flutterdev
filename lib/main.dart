import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'signup.dart';
import 'forgotpass.dart';
import 'profile_setup.dart';
import '../firebase_options.dart';
import 'main_app_screen.dart';
import 'welcome_screen.dart';



void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform.copyWith(
      databaseURL: 'https://fluttercolormixer-default-rtdb.firebaseio.com',
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Color Mix Lab',
      theme: _buildThemeData(),
      home: const AuthGate(),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/signup': (_) => const SignUp(),
        '/forgot': (_) => ForgotPasswordScreen(),
        '/main': (_) => const MainAppScreen(),
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return LoggedInGate(key: ValueKey(snapshot.data!.uid));
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}

enum OnboardingState { needsProfileSetup, needsWelcome, completed }

class LoggedInGate extends StatefulWidget {
  const LoggedInGate({super.key});

  @override
  State<LoggedInGate> createState() => _LoggedInGateState();
}

class _LoggedInGateState extends State<LoggedInGate> {
  late final ValueNotifier<OnboardingState> _onboardingState;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser!;
    final isFirstSignIn =
        user.metadata.lastSignInTime!
            .difference(user.metadata.creationTime!)
            .inSeconds <
            2;
    final isProfileIncomplete =
        user.displayName == null || user.displayName!.isEmpty;

    if (isFirstSignIn || isProfileIncomplete) {
      _onboardingState = ValueNotifier(OnboardingState.needsProfileSetup);
    } else {
      _onboardingState = ValueNotifier(OnboardingState.completed);
    }
  }

  @override
  void dispose() {
    _onboardingState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<OnboardingState>(
      valueListenable: _onboardingState,
      builder: (context, state, child) {
        switch (state) {
          case OnboardingState.needsProfileSetup:
            return ProfileSetupScreen(
              onSetupComplete: () {
                _onboardingState.value = OnboardingState.needsWelcome;
              },
            );
          case OnboardingState.needsWelcome:
            final user = FirebaseAuth.instance.currentUser!;
            return WelcomeScreen(
              firstName: user.displayName?.split(' ').first ?? '',
              onContinue: () {
                _onboardingState.value = OnboardingState.completed;
              },
            );
          case OnboardingState.completed:
            return const MainAppScreen();
        }
      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  bool _rememberMe = false;

  Future<void> _signInWithGoogle() async {
    setState(() => _loading = true);
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message ?? 'Login failed.')));
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset:
      false, // <-- ONLY CHANGE: keeps white container from moving
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 20,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      Hero(
                        tag: 'app-logo',
                        child: Container(
                          width: 180,
                          height: 180,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/images/logo.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Color Mix Lab',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 20),
                      _buildTextField(
                        controller: _emailCtrl,
                        label: 'Email or Phone',
                        icon: Icons.person,
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Please enter your email'
                            : null,
                      ),
                      const SizedBox(height: 15),
                      _buildTextField(
                        controller: _passCtrl,
                        label: 'Password',
                        icon: Icons.lock,
                        obscureText: true,
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Please enter your password'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Checkbox(
                            value: _rememberMe,
                            onChanged: (value) =>
                                setState(() => _rememberMe = value!),
                          ),
                          const Text('Remember Me'),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(30, 10, 30, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/forgot'),
                    child: Text(
                      'Forgot Password?',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ),
                  const SizedBox(height: 4),
                  _buildElevatedButton(
                    onPressed: _loading ? null : _submit,
                    text: 'Login',
                  ),
                  const SizedBox(height: 15),
                  const Text('or', textAlign: TextAlign.center),
                  const SizedBox(height: 15),
                  _buildElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/signup'),
                    text: 'Create an account',
                    isPrimary: false,
                  ),
                  const SizedBox(height: 20),
                  _buildGoogleSignInButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    FormFieldValidator<String>? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: Colors.white, width: 2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: Colors.white, width: 2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.primary,
              width: 2,
            ),
          ),
          filled: true,
          fillColor: const Color(0xFFced7e0),
        ),
        validator: validator,
      ),
    );
  }

  Widget _buildElevatedButton({
    required VoidCallback? onPressed,
    required String text,
    bool isPrimary = true,
  }) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
        borderRadius: BorderRadius.circular(20),
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary
              ? const Color(0xFF646464)
              : const Color(0xFFced7e0),
          foregroundColor: isPrimary ? Colors.white : Colors.black54,
        ),
        child: _loading && isPrimary
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(text),
      ),
    );
  }

  Widget _buildGoogleSignInButton() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
        borderRadius: BorderRadius.circular(20),
      ),
      child: ElevatedButton.icon(
        onPressed: _signInWithGoogle,
        icon: SvgPicture.asset(
          'assets/images/google_logo.svg',
          height: 24,
          width: 24,
        ),
        label: const Text('Sign in with Google'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          side: const BorderSide(color: Colors.grey),
        ),
      ),
    );
  }
}

ThemeData _buildThemeData() {
  final seed = const Color(0xFF646464);
  return ThemeData(
    useMaterial3: true,
    colorSchemeSeed: seed,
    scaffoldBackgroundColor: const Color(0xFFced7e0),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        fontSize: 40,
        fontWeight: FontWeight.w800,
        color: Colors.white,
        shadows: [
          Shadow(offset: Offset(1, 1), blurRadius: 3, color: Colors.black26),
        ],
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: const TextStyle(color: Colors.black54),
      prefixIconColor: Colors.black54,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Colors.white, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Colors.white, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: seed, width: 2),
      ),
      filled: true,
      fillColor: Colors.white.withOpacity(0.8),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(vertical: 18),
        elevation: 0,
        backgroundColor: seed,
        foregroundColor: Colors.white,
      ),
    ),
  );
}
