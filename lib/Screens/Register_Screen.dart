import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Providers/Auth_Provider.dart';
import '../constants/app_styles.dart';
import 'Login_Screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  String _username = '';
  String _email = '';
  String _password = '';
  String _role = 'client';
  bool _isLoading = false;
  String? _error;

  void _register(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    _formKey.currentState!.save();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final error = await authProvider.register(
      _username,
      _email,
      _password,
      _role,
    );
    if (error == null) {
      Navigator.pushReplacementNamed(context, '/login');
    } else {
      setState(() {
        _isLoading = false;
        _error = error;
      });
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
                  'Register',
                  style: AppStyles.heading1.copyWith(color: Colors.deepOrange),
                ),
                const SizedBox(height: 8),
                Text(
                  'Create your account to get started.',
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
                          labelText: 'Email',
                          labelStyle: AppStyles.inputLabel,
                          hintStyle: AppStyles.inputHint,
                          prefixIcon: Icon(
                            Icons.email,
                            color: Colors.deepOrange,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onSaved: (val) => _email = val!.trim(),
                        validator: (val) => val == null || val.isEmpty
                            ? 'Email required'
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
                            color: Colors.deepPurple,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        obscureText: true,
                        onSaved: (val) => _password = val!.trim(),
                        validator: (val) => val == null || val.isEmpty
                            ? 'Password required'
                            : null,
                      ),
                      const SizedBox(height: 20),
                      DropdownButtonFormField<String>(
                        value: _role,
                        style: AppStyles.inputText,
                        decoration: InputDecoration(
                          labelText: 'Role',
                          labelStyle: AppStyles.inputLabel,
                          prefixIcon: Icon(
                            Icons.verified_user,
                            color: Colors.deepOrange,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: 'client',
                            child: Text('Client', style: AppStyles.bodyMedium),
                          ),
                          DropdownMenuItem(
                            value: 'admin',
                            child: Text('Admin', style: AppStyles.bodyMedium),
                          ),
                        ],
                        onChanged: (val) => setState(() => _role = val!),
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
                            backgroundColor: Colors.deepOrange,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _isLoading
                              ? null
                              : () => _register(context),
                          child: _isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : Text(
                                  'Register',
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
                      'Already have an account?',
                      style: AppStyles.bodyMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        );
                      },
                      child: Text(
                        'Login',
                        style: AppStyles.buttonSecondary.copyWith(
                          color: Colors.deepPurple,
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
