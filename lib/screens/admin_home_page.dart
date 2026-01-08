import 'package:flutter/material.dart';
import 'package:flutter_ecommerce/screens/user_list_page.dart';
import 'product_list_page.dart';
import 'profile_page.dart';

class AdminHomePage extends StatefulWidget {
  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int _index = 0;

  final List<Widget> pages = [
    ProductListPage(),
    UserListPage(),
    ProfilePage(),
  ];

  // ===== TEMA WARNA KONSISTEN: DEEP BLACK & TANGERINE =====
  final Color primaryDark = Color(0xFF121212);    // Hitam Carbon
  final Color accentColor = Color(0xFFFF8F00);    // Oranye Tangerine
  final Color bgColor = Color(0xFFF5F5F5);        // Abu-abu terang latar belakang
  final Color inactiveColor = Color(0xFF757575);  // Abu-abu untuk menu inaktif

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: IndexedStack(
        index: _index,
        children: pages,
      ),

      // ===== BOTTOM NAVIGATION DENGAN TEMA CYBER =====
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: primaryDark,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 25,
              offset: Offset(0, -5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          child: BottomNavigationBar(
            currentIndex: _index,
            backgroundColor: primaryDark,
            selectedItemColor: accentColor,
            unselectedItemColor: inactiveColor,
            selectedFontSize: 12,
            unselectedFontSize: 12,
            type: BottomNavigationBarType.fixed,
            elevation: 0,
            onTap: (value) {
              setState(() => _index = value);
            },
            items: [
              // Menu Inventory (Dashboard)
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4, top: 10),
                  child: Icon(
                    _index == 0 ? Icons.grid_view_rounded : Icons.grid_view_outlined,
                    size: 26,
                  ),
                ),
                label: 'Inventory',
              ),
              
              // Menu Users
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4, top: 10),
                  child: Icon(
                    _index == 1 ? Icons.people_alt_rounded : Icons.people_alt_outlined,
                    size: 26,
                  ),
                ),
                label: 'Users',
              ),
              
              // Menu Account
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4, top: 10),
                  child: Icon(
                    _index == 2 ? Icons.account_circle_rounded : Icons.account_circle_outlined,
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