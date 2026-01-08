import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class UserListPage extends StatefulWidget {
  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  late Future<List<dynamic>> users;

  // Warna konsisten
  final Color darkSlate = Color(0xFF1E293B);
  final Color emeraldAccent = Color(0xFF10B981);
  final Color bgColor = Color(0xFFF8FAFC);

  @override
  void initState() {
    super.initState();
    users = AuthService.getAllUsers();
  }

  void refresh() {
    setState(() {
      users = AuthService.getAllUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Daftar User',
          style: TextStyle(
            color: darkSlate,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: users,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: emeraldAccent),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Gagal memuat user',
                style: TextStyle(color: Colors.redAccent),
              ),
            );
          }

          final data = snapshot.data!;

          if (data.isEmpty) {
            return Center(
              child: Text(
                'Belum ada user',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(20),
            itemCount: data.length,
            itemBuilder: (context, index) {
              final user = data[index];

              return Container(
                margin: EdgeInsets.only(bottom: 16),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Avatar
                    CircleAvatar(
                      backgroundColor: emeraldAccent.withOpacity(0.1),
                      child: Icon(
                        Icons.person,
                        color: emeraldAccent,
                      ),
                    ),
                    SizedBox(width: 16),

                    // Info User
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user['name'],
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: darkSlate,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            user['email'],
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),

                    // Role Badge
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: user['role'] == 'admin'
                            ? Colors.redAccent.withOpacity(0.1)
                            : emeraldAccent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        user['role'].toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: user['role'] == 'admin'
                              ? Colors.redAccent
                              : emeraldAccent,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
    