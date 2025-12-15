// lib/screens/change_ticket_page.dart
import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import 'search_page.dart';

class ChangeTicketPage extends StatefulWidget {
  const ChangeTicketPage({super.key});

  @override
  State<ChangeTicketPage> createState() => _ChangeTicketPageState();
}

class _ChangeTicketPageState extends State<ChangeTicketPage> {
  // ดึงรายการตั๋วที่ยังไม่หมดอายุ
  List<Ticket> getActiveTickets() {
    final now = DateTime.now();
    return MockDatabase.bookedTickets
        .where((t) => t.departureTime.isAfter(now))
        .toList();
  }

  void _confirmChange(Ticket ticket) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ยืนยันการเปลี่ยนแปลง'),
        content: const Text(
          'ระบบจะนำท่านไปยังหน้าค้นหาเพื่อเลือกเที่ยวรถใหม่\n\n- หากตั๋วใหม่แพงกว่า: ต้องจ่ายเพิ่ม\n- หากตั๋วใหม่ถูกกว่า: ไม่ได้รับเงินคืน',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ยกเลิก'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // ปิด Dialog
              // ไปยังหน้า SearchPage พร้อมส่งข้อมูลตั๋วเดิมไป
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SearchPage(oldTicket: ticket),
                ),
              );
            },
            child: const Text('ยืนยัน'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tickets = getActiveTickets();

    return Scaffold(
      appBar: AppBar(
        title: const Text('เปลี่ยนแปลงตั๋ว'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: tickets.isEmpty
          ? const Center(
              child: Text(
                'ไม่พบข้อมูลตั๋วที่สามารถเปลี่ยนแปลงได้',
                style: TextStyle(color: Colors.grey, fontSize: 18),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: tickets.length,
              itemBuilder: (context, index) {
                final t = tickets[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 15),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${t.origin} -> ${t.destination}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${t.totalPrice} บาท',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              size: 16,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${t.departureTime.day}/${t.departureTime.month}/${t.departureTime.year + 543} เวลา ${t.departureTime.hour}:${t.departureTime.minute.toString().padLeft(2, '0')}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.orange,
                              side: const BorderSide(color: Colors.orange),
                            ),
                            onPressed: () => _confirmChange(t),
                            child: const Text('เปลี่ยนแปลงตั๋ว'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
