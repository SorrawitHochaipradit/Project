// lib/screens/cancel_ticket_page.dart
import 'package:flutter/material.dart';
import '../data/mock_data.dart'; // Import Model

class CancelTicketPage extends StatefulWidget {
  const CancelTicketPage({super.key});

  @override
  State<CancelTicketPage> createState() => _CancelTicketPageState();
}

class _CancelTicketPageState extends State<CancelTicketPage> {
  // ดึงรายการตั๋วที่ยังไม่หมดอายุ (เวลาออกยังไม่ถึงปัจจุบัน)
  List<Ticket> getActiveTickets() {
    final now = DateTime.now();
    return MockDatabase.bookedTickets
        .where((t) => t.departureTime.isAfter(now))
        .toList();
  }

  void _confirmCancel(Ticket ticket) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ยืนยันการยกเลิก'),
        content: const Text('คุณต้องการยกเลิกตั๋วใบนี้ใช่หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ปิด'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context); // ปิด Dialog ยืนยัน
              _processRefund(ticket);
            },
            child: const Text('ยืนยัน'),
          ),
        ],
      ),
    );
  }

  void _processRefund(Ticket ticket) {
    final now = DateTime.now();
    final difference = ticket.departureTime.difference(now);

    double refundPercentage = 0;
    String conditionText = "";

    if (difference.inDays >= 3) {
      refundPercentage = 0.8; // คืน 80% (หัก 20%)
      conditionText = "ล่วงหน้า 3 วันขึ้นไป (หัก 20%)";
    } else if (difference.inHours >= 1) {
      // น้อยกว่า 3 วัน แต่มากกว่า 1 ชม.
      refundPercentage = 0.5; // คืน 50% (หัก 50%)
      conditionText = "ล่วงหน้าน้อยกว่า 3 วัน (หัก 50%)";
    } else {
      // กรณีฉุกเฉิน น้อยกว่า 1 ชม.
      refundPercentage = 0.3; // คืน 30% (หัก 70%)
      conditionText = "กรณีฉุกเฉิน น้อยกว่า 1 ชั่วโมง (หัก 70%)";
    }

    double refundAmount = ticket.totalPrice * refundPercentage;

    // ลบตั๋วออกจากระบบ
    setState(() {
      MockDatabase.removeTicket(ticket);
    });

    // แสดง Dialog สำเร็จ
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ยกเลิกตั๋วเรียบร้อย'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('ดำเนินการคืนเงินเรียบร้อยแล้ว'),
            const SizedBox(height: 10),
            Text(
              'เงื่อนไข: $conditionText',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 5),
            Text(
              'จำนวนเงินที่ได้รับคืน: ${refundAmount.toStringAsFixed(2)} บาท',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ตกลง'),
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
        title: const Text('ยกเลิกตั๋ว'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: tickets.isEmpty
          ? const Center(
              child: Text(
                'ไม่พบข้อมูลตั๋วที่สามารถยกเลิกได้',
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
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                            ),
                            onPressed: () => _confirmCancel(t),
                            child: const Text('ยกเลิกการจองตั๋ว'),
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
