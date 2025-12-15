// lib/screens/account_page.dart
import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import 'login_page.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  // ดึงข้อมูล User ปัจจุบันมาแสดง
  User? user = MockDatabase.currentUser;

  // ฟังก์ชัน Logout
  void _logout() {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('ออกจากระบบ'),
        content: const Text('คุณต้องการออกจากระบบใช่หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('ยกเลิก'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              // Clear ข้อมูล User
              MockDatabase.currentUser = null;

              Navigator.pop(c); // ปิด Dialog

              // กลับไปหน้า Login และลบประวัติหน้าทั้งหมด (Back ไม่ได้)
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
              );
            },
            child: const Text('ยืนยัน', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ฟังก์ชันแสดง Dialog เปลี่ยนรหัสผ่าน
  void _showChangePasswordDialog() {
    final oldPassController = TextEditingController();
    final newPassController = TextEditingController();
    final confirmPassController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('เปลี่ยนรหัสผ่าน'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ช่องกรอกรหัสเดิม
                TextFormField(
                  controller: oldPassController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'รหัสผ่านเดิม'),
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return 'กรุณากรอกรหัสเดิม';
                    // เช็คว่าตรงกับรหัสปัจจุบันหรือไม่
                    if (value != user?.password)
                      return 'รหัสผ่านเดิมไม่ถูกต้อง';
                    return null;
                  },
                ),
                // ช่องกรอกรหัสใหม่
                TextFormField(
                  controller: newPassController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'รหัสผ่านใหม่'),
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return 'กรุณากรอกรหัสใหม่';
                    if (value.length < 4)
                      return 'รหัสผ่านต้องมีอย่างน้อย 4 ตัว';
                    return null;
                  },
                ),
                // ช่องยืนยันรหัสใหม่
                TextFormField(
                  controller: confirmPassController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'ยืนยันรหัสผ่านใหม่',
                  ),
                  validator: (value) {
                    if (value != newPassController.text)
                      return 'รหัสผ่านไม่ตรงกัน';
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('ยกเลิก'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B0000),
              ),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  // อัปเดตรหัสผ่านใน Mock Data
                  setState(() {
                    user!.password = newPassController.text;
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('เปลี่ยนรหัสผ่านเรียบร้อยแล้ว'),
                    ),
                  );
                }
              },
              child: const Text(
                'บันทึก',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return const Scaffold(body: Center(child: Text('ไม่พบข้อมูลผู้ใช้')));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('ข้อมูลบัญชี'),
        backgroundColor: const Color(0xFF8B0000),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xFF8B0000),
              child: Icon(Icons.person, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 10),
            Text(
              user!.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),

            // Card แสดงข้อมูล
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.email,
                        color: Color(0xFF8B0000),
                      ),
                      title: const Text(
                        'อีเมล / เบอร์โทรศัพท์',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      subtitle: Text(
                        user!.email,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.lock, color: Color(0xFF8B0000)),
                      title: const Text(
                        'รหัสผ่าน',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      // แสดงเป็น ****** ตามความยาวรหัสผ่าน
                      subtitle: Text(
                        '*' * user!.password.length,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      trailing: TextButton(
                        onPressed: _showChangePasswordDialog,
                        child: const Text(
                          'เปลี่ยน',
                          style: TextStyle(color: Colors.orange),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 50),

            // ปุ่ม Logout
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _logout,
                icon: const Icon(Icons.logout),
                label: const Text(
                  'ออกจากระบบ',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
