import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme/app_theme.dart';
import 'roles/admin/admin_home.dart';
import 'features/user/main_user_navigation.dart';
import 'features/doctor/main_doctor_navigation.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'test_firebase.dart';

class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({required this.title, super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          '$title\nUnder Construction',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, color: Colors.grey),
        ),
      ),
    );
  }
}

class MetaFixApp extends StatelessWidget {
  const MetaFixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MetaFix',
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
      routes: {
        '/dashboard': (context) => const PlaceholderScreen(title: 'Dashboard'),
        '/appointments':
            (context) => const PlaceholderScreen(title: 'Appointments'),
        '/schedule': (context) => const PlaceholderScreen(title: 'Schedule'),
        '/profile': (context) => const PlaceholderScreen(title: 'Profile'),
        '/manage_users':
            (context) => const PlaceholderScreen(title: 'Manage Users'),
        '/manage_doctors':
            (context) => const PlaceholderScreen(title: 'Manage Doctors'),
        '/manage_products':
            (context) => const PlaceholderScreen(title: 'Manage Products'),
        '/patients': (context) => const PlaceholderScreen(title: 'Patients'),
        '/reports': (context) => const PlaceholderScreen(title: 'Reports'),
        '/settings': (context) => const PlaceholderScreen(title: 'Settings'),
        '/firebase-test': (context) => const FirebaseTestScreen(),
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<fb_auth.User?>(
      stream: fb_auth.FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: MetaFixLoading());
        }
        if (snapshot.hasData) {
          return const SplashScreen();
        }
        return const LoginScreen();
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
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLogin = true;
  String? _error;
  bool _loading = false;

  Future<void> _signInWithEmail() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (_isLogin) {
        await fb_auth.FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } else {
        await fb_auth.FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      }
    } on fb_auth.FirebaseAuthException catch (e) {
      setState(() {
        _error = e.message;
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final googleUser = await GoogleSignIn.instance.authenticate();
      if (googleUser == null) {
        setState(() => _loading = false);
        return;
      }
      final googleAuth = await googleUser.authentication;
      final credential = fb_auth.GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );
      await fb_auth.FirebaseAuth.instance.signInWithCredential(credential);
    } on fb_auth.FirebaseAuthException catch (e) {
      setState(() {
        _error = e.message;
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFe3eee2),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'MetaFix Login',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF24522c),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_error != null)
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 8),
                  _loading
                      ? const MetaFixLoading()
                      : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF24522c),
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _signInWithEmail,
                        child: Text(_isLogin ? 'Login' : 'Register'),
                      ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => setState(() => _isLogin = !_isLogin),
                    child: Text(
                      _isLogin
                          ? 'Create an account'
                          : 'Already have an account? Login',
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF24522c),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: const BorderSide(color: Color(0xFF24522c)),
                    ),
                    icon: const Icon(Icons.login),
                    label: const Text('Sign in with Google'),
                    onPressed: _signInWithGoogle,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToHome();
  }

  Future<void> _navigateToHome() async {
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFe3eee2),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFF24522c),
                borderRadius: BorderRadius.circular(60),
              ),
              child: const Icon(
                Icons.medical_services,
                color: Colors.white,
                size: 60,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'MetaFix',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF24522c),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Personalized Orthopedics',
              style: TextStyle(fontSize: 16, color: Color(0xFF24522c)),
            ),
            const SizedBox(height: 32),
            const MetaFixLoading(),
          ],
        ),
      ),
    );
  }
}

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFe3eee2),
      appBar: AppBar(
        leading: IconButton(
          icon: SvgPicture.asset('idea/Icons/menu.svg', width: 28, height: 28),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text('Select Role'),
        backgroundColor: const Color(0xFF24522c),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Welcome to MetaFix',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF24522c),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose your role to continue',
              style: TextStyle(fontSize: 16, color: Color(0xFF24522c)),
            ),
            const SizedBox(height: 48),
            _buildRoleCard(
              context,
              'Admin',
              SvgPicture.asset('assets/icons/admin.svg', width: 32, height: 32),
              'Manage the platform',
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminHome()),
              ),
            ),
            const SizedBox(height: 16),
            _buildRoleCard(
              context,
              'Doctor',
              SvgPicture.asset(
                'assets/icons/doctor.svg',
                width: 32,
                height: 32,
              ),
              'Manage appointments & patients',
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MainDoctorNavigation()),
              ),
            ),
            const SizedBox(height: 16),
            _buildRoleCard(
              context,
              'User',
              SvgPicture.asset('assets/icons/user.svg', width: 32, height: 32),
              'Book appointments & shop',
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MainUserNavigation()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleCard(
    BuildContext context,
    String title,
    Widget iconWidget,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF24522c),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: iconWidget,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF24522c),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Color(0xFF24522c)),
            ],
          ),
        ),
      ),
    );
  }
}

class MetaFixLoading extends StatelessWidget {
  const MetaFixLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset('assets/icons/metaflix.png', width: 72, height: 72),
          const SizedBox(height: 24),
          const CircularProgressIndicator(),
        ],
      ),
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MetaFixApp());
}
