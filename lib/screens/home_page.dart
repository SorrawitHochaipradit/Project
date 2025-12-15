// lib/screens/home_page.dart
import 'package:flutter/material.dart';
import 'search_page.dart';
import 'change_ticket_page.dart';
import 'cancel_ticket_page.dart';
import 'account_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // URL ของรูปภาพข่าว (เก็บเป็นตัวแปรเพื่อให้แก้ที่เดียวแล้วเปลี่ยนทั้งรูปเล็กและรูปใหญ่)
  final String newsImageUrl =
      'https://scontent.fbkk22-1.fna.fbcdn.net/v/t39.30808-6/588899776_1311232164368105_7823029135583511894_n.jpg?_nc_cat=100&ccb=1-7&_nc_sid=833d8c&_nc_ohc=D0FH7aYv6-YQ7kNvwGdy6Qx&_nc_oc=AdkzAd9j6hK3CU4d4yPUDOJNnnjZlqS_fb18A_xitYFJW3duSFnHqNPLzjZkvWZDoxo&_nc_zt=23&_nc_ht=scontent.fbkk22-1.fna&_nc_gid=h2__Gh_IC-lGMDzqAMEAJA&oh=00_AfmuTFNvnfXwtMIQS0wIrKYH6tf0XbhIejXf12EAunCGzw&oe=69454CB4';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.only(
                top: 60,
                bottom: 30,
                left: 20,
                right: 20,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFF8B0000),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AccountPage(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(50),
                    child: const Icon(
                      Icons.account_circle,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'ยินดีต้อนรับ',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'ค้นหาเที่ยวรถไฟ',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    height: 100,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(10),
                      image: const DecorationImage(
                        image: NetworkImage(
                          'https://png.pngtree.com/png-clipart/20230330/original/pngtree-train-thai-yellow-side-png-image_9009898.png',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildMenuButton(context, Icons.search, 'ค้นหา', () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SearchPage(),
                      ),
                    );
                  }),
                  _buildMenuButton(
                    context,
                    Icons.edit_calendar,
                    'เปลี่ยนตั๋ว',
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ChangeTicketPage(),
                        ),
                      );
                    },
                  ),
                  _buildMenuButton(
                    context,
                    Icons.cancel_presentation,
                    'ยกเลิกตั๋ว',
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CancelTicketPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ข่าวประชาสัมพันธ์',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  // --- ส่วนแสดงรูปภาพข่าว (แก้ไข) ---
                  GestureDetector(
                    onTap: () {
                      // กดแล้วไปหน้าดูรูปเต็ม
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              FullScreenNewsPage(imageUrl: newsImageUrl),
                        ),
                      );
                    },
                    child: Hero(
                      tag: 'newsImage', // Tag สำหรับ Animation
                      child: Container(
                        height: 300,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(10),
                          image: DecorationImage(
                            image: NetworkImage(newsImageUrl),
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              borderRadius: const BorderRadius.only(
                                bottomLeft: Radius.circular(10),
                                bottomRight: Radius.circular(10),
                              ),
                            ),
                            // ใช้ Material เพื่อให้ Text แสดงผลถูกต้องใน Hero Widget
                            child: const Material(
                              color: Colors.transparent,
                              child: Text(
                                'เส้นทางสถานีชุมทางหาดใหญ่อาจจะล่าช้า',
                                style: TextStyle(color: Colors.white),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ------------------------------------
                  const SizedBox(height: 20),
                  const Align(
                    alignment: Alignment.bottomRight,
                    child: Icon(Icons.train, size: 50, color: Colors.orange),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(50),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: const BoxDecoration(
              color: Color(0xFFEEEEEE),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF8B0000), size: 30),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

// --- หน้าสำหรับแสดงรูปภาพเต็มจอ ---
class FullScreenNewsPage extends StatelessWidget {
  final String imageUrl;

  const FullScreenNewsPage({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // พื้นหลังสีดำเพื่อให้รูปเด่น
      appBar: AppBar(
        backgroundColor: Colors.transparent, // โปร่งใส
        iconTheme: const IconThemeData(color: Colors.white), // ปุ่ม Back สีขาว
        elevation: 0,
      ),
      body: Center(
        // InteractiveViewer ช่วยให้ใช้นิ้วซูมเข้า-ออกได้
        child: InteractiveViewer(
          panEnabled: true, // เลื่อนรูปได้
          minScale: 0.5,
          maxScale: 4.0,
          child: Hero(
            tag: 'newsImage', // Tag เดียวกันเพื่อให้เชื่อม Animation
            child: Image.network(
              imageUrl,
              fit: BoxFit.contain, // แสดงรูปให้ครบทั้งใบ
            ),
          ),
        ),
      ),
    );
  }
}
