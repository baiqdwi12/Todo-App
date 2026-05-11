import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Providers/Auth_Provider.dart';
import '../constants/app_styles.dart';
import 'Register_Screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  String _username = '';
  String _password = '';
  bool _isLoading = false;
  String? _error;
  bool _obscurePassword = true;

  void _login(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    _formKey.currentState!.save();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final error = await authProvider.login(_username, _password);
    setState(() {
      _isLoading = false;
      _error = error;
    });
    if (error == null) {
      // Navigasi ke Home (ganti sesuai kebutuhan)
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 32),
                Text(
                  'Login',
                  style: AppStyles.heading1.copyWith(color: Colors.deepPurple),
                ),
                const SizedBox(height: 8),
                Text(
                  'Welcome back! Please login to your account.',
                  style: AppStyles.bodyMedium.copyWith(color: Colors.grey[700]),
                ),
                const SizedBox(height: 32),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        style: AppStyles.inputText,
                        decoration: InputDecoration(
                          labelText: 'Username',
                          labelStyle: AppStyles.inputLabel,
                          hintStyle: AppStyles.inputHint,
                          prefixIcon: Icon(
                            Icons.person,
                            color: Colors.deepPurple,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onSaved: (val) => _username = val!.trim(),
                        validator: (val) => val == null || val.isEmpty
                            ? 'Username required'
                            : null,
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        style: AppStyles.inputText,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          labelStyle: AppStyles.inputLabel,
                          hintStyle: AppStyles.inputHint,
                          prefixIcon: Icon(
                            Icons.lock,
                            color: Colors.deepOrange,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.grey,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        obscureText: _obscurePassword,
                        onSaved: (val) => _password = val!.trim(),
                        validator: (val) => val == null || val.isEmpty
                            ? 'Password required'
                            : null,
                      ),
                      const SizedBox(height: 20),
                      if (_error != null) ...[
                        Text(_error!, style: AppStyles.errorText),
                        const SizedBox(height: 10),
                      ],
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _isLoading ? null : () => _login(context),
                          child: _isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : Text(
                                  'Login',
                                  style: AppStyles.buttonPrimary.copyWith(
                                    fontSize: 18,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Don\'t have an account?',
                      style: AppStyles.bodyMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RegisterScreen(),
                          ),
                        );
                      },
                      child: Text(
                        'Register',
                        style: AppStyles.buttonSecondary.copyWith(
                          color: Colors.deepOrange,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
