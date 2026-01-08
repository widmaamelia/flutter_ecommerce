import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'product_list_page.dart';
import 'profile_page.dart';
import 'cart_page.dart';

class CustomerHomePage extends StatefulWidget {
  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();
  int? userId;

  // ===== TEMA WARNA KONSISTEN (Sama dengan Admin) =====
  final Color primaryDark = const Color(0xFF121212);    // Hitam Carbon
  final Color accentColor = const Color(0xFFFF8F00);    // Oranye Tangerine
  final Color bgColor = const Color(0xFFF5F5F5);        // Abu-abu terang latar belakang
  final Color inactiveColor = const Color(0xFF757575);  // Abu-abu inaktif

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  void loadUser() async {
    final user = await AuthService.getProfile();
    setState(() {
      userId = user?['id'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      
      // ===== APP BAR DENGAN TEMA MODERN =====
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5, // Sedikit shadow agar terpisah dari body
        title: Text(
          _currentIndex == 0 ? 'SHOPPING' : 'MY PROFILE',
          style: TextStyle(
            color: primaryDark,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          // Tombol Keranjang dengan warna aksen
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: IconButton(
              icon: Icon(
                Icons.shopping_bag_outlined, // Icon tas belanja lebih modern
                color: primaryDark,
              ),
              onPressed: () async {
                final user = await AuthService.getProfile();
                final id = user?['id'];

                if (id == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Gagal memuat user ID')),
                  );
                  return;
                }

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CartPage(userId: id),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // PageView untuk navigasi
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() => _currentIndex = index);
        },
        children: [
          ProductListPage(),
          ProfilePage(),
        ],
      ),

      // ===== BOTTOM NAVIGATION DENGAN TEMA CYBER (SAMA DENGAN ADMIN) =====
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: primaryDark,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 25,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            backgroundColor: primaryDark,
            selectedItemColor: accentColor,
            unselectedItemColor: inactiveColor,
            selectedFontSize: 12,
            unselectedFontSize: 12,
            type: BottomNavigationBarType.fixed,
            elevation: 0,
            onTap: (index) {
              setState(() => _currentIndex = index);
              _pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            },
            items: [
              // Menu Belanja
              BottomNavigationBarItem(
                icon: Padding(
                  padding: const EdgeInsets.only(bottom: 4, top: 10),
                  child: Icon(
                    _currentIndex == 0 ? Icons.home_rounded : Icons.home_outlined,
                    size: 26,
                  ),
                ),
                label: 'Shop',
              ),
              
              // Menu Profile
              BottomNavigationBarItem(
                icon: Padding(
                  padding: const EdgeInsets.only(bottom: 4, top: 10),
                  child: Icon(
                    _currentIndex == 1 ? Icons.person_rounded : Icons.person_outline_rounded,
                    size: 26,
                  ),
                ),
                label: 'Account',
              ),
            ],
          ),
        ),
      ),
    );
  }
}