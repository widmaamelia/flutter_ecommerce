import 'package:flutter/material.dart';
import 'package:flutter_ecommerce/screens/admin_home_page.dart';
import 'package:flutter_ecommerce/screens/customer_home_page.dart';
import '../services/auth_service.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool loading = false;
  bool _isObscure = true;

  // Warna Slate & Emerald
  final Color darkSlate = Color(0xFF1E293B);
  final Color emeraldAccent = Color(0xFF10B981);
  final Color fieldColor = Color(0xFFF1F5F9);

  void login() async {
  setState(() => loading = true);

  final result = await AuthService.login(
    emailCtrl.text,
    passCtrl.text,
  );

  setState(() => loading = false);

  if (result != null) {
    final role = result['role'];

    if (role == 'admin') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => AdminHomePage()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => CustomerHomePage()),
      );
    }
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Login gagal'),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 80),
              
              // Judul Besar
              Text(
                "Welcome Back",
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: darkSlate,
                  letterSpacing: -1.5,
                ),
              ),
              Text(
                "Silakan masuk untuk melanjutkan",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),
              
              SizedBox(height: 60),

              // Field Email
              _buildInputLabel("Email Address"),
              _buildTextField(emailCtrl, Icons.alternate_email_rounded, false),
              
              SizedBox(height: 20),

              // Field Password
              _buildInputLabel("Password"),
              _buildTextField(passCtrl, Icons.lock_open_rounded, true),

              SizedBox(height: 40),

              // Tombol Login
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: loading ? null : login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkSlate,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 0,
                  ),
                  child: loading
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Sign In',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              SizedBox(height: 20),

              // Link ke Register
              Center(
                child: TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => RegisterPage()),
                  ),
                  child: RichText(
                    text: TextSpan(
                      text: "Belum punya akun? ",
                      style: TextStyle(color: Colors.grey),
                      children: [
                        TextSpan(
                          text: "Daftar Sekarang",
                          style: TextStyle(
                            color: emeraldAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget Label Input
  Widget _buildInputLabel(String label) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: darkSlate,
          fontSize: 14,
        ),
      ),
    );
  }

  // Widget TextField Modern
  Widget _buildTextField(TextEditingController ctrl, IconData icon, bool isPass) {
    return TextField(
      controller: ctrl,
      obscureText: isPass ? _isObscure : false,
      decoration: InputDecoration(
        prefixIcon: Icon(
          icon,
          color: darkSlate.withOpacity(0.5),
          size: 20,
        ),
        suffixIcon: isPass
            ? IconButton(
                icon: Icon(
                  _isObscure ? Icons.visibility_off : Icons.visibility,
                  size: 20,
                  color: Colors.grey,
                ),
                onPressed: () => setState(() => _isObscure = !_isObscure),
              )
            : null,
        filled: true,
        fillColor: fieldColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 18),
        hintText: isPass ? "••••••••" : "example@mail.com",
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
      ),
    );
  }
}