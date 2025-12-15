// lib/screens/payment_page.dart
import 'package:flutter/material.dart';
import '../data/mock_data.dart';

class PaymentPage extends StatelessWidget {
  final String origin;
  final String destination;
  final DateTime date;
  final int passengers;
  final Map<String, dynamic> trainInfo;
  final Map<String, dynamic> cabinInfo;
  final int totalPrice;
  final Ticket? oldTicket; // ถ้ามีแสดงว่ามาเปลี่ยนตั๋ว

  const PaymentPage({
    super.key,
    required this.origin,
    required this.destination,
    required this.date,
    required this.passengers,
    required this.trainInfo,
    required this.cabinInfo,
    required this.totalPrice,
    this.oldTicket,
  });

  @override
  Widget build(BuildContext context) {
    // คำนวณส่วนต่างราคา
    int priceDiff = 0;
    bool needToPayMore = false;

    if (oldTicket != null) {
      if (totalPrice > oldTicket!.totalPrice) {
        priceDiff = totalPrice - oldTicket!.totalPrice;
        needToPayMore = true;
      } else {
        // ถ้าราคาใหม่ถูกกว่า ไม่คืนเงิน
        priceDiff = 0;
      }
    } else {
      priceDiff = totalPrice;
      needToPayMore = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('ชำระเงิน'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 5)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(oldTicket != null ? 'สรุปการเปลี่ยนแปลงตั๋ว' : 'สรุปการจอง', 
                       style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF8B0000))),
                  const Divider(),
                  _buildSummaryRow('เส้นทาง', '$origin -> $destination'),
                  _buildSummaryRow('วันที่', '${date.day}/${date.month}/${date.year + 543}'),
                  _buildSummaryRow('เวลา', '${trainInfo['dep']}'),
                  _buildSummaryRow('ขบวน', '${trainInfo['type']} ${trainInfo['no']}'),
                  _buildSummaryRow('ตู้', '${cabinInfo['code']} (${cabinInfo['class']})'),
                  _buildSummaryRow('ผู้โดยสาร', '$passengers ท่าน'),
                  const Divider(),
                  if (oldTicket != null) ...[
                    _buildSummaryRow('ราคาตั๋วเดิม', '${oldTicket!.totalPrice} บาท'),
                    _buildSummaryRow('ราคาตั๋วใหม่', '$totalPrice บาท'),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('ส่วนต่างที่ต้องชำระ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('$priceDiff บาท', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: needToPayMore ? Colors.red : Colors.green)),
                      ],
                    ),
                    if (!needToPayMore && totalPrice < oldTicket!.totalPrice)
                      const Text('* ราคาตั๋วใหม่ถูกกว่า จะไม่มีการคืนเงินส่วนต่าง', style: TextStyle(color: Colors.red, fontSize: 12)),
                  ] else ...[
                     Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('ราคารวม', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('$totalPrice บาท', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.red)),
                      ],
                    ),
                  ]
                ],
              ),
            ),
            const SizedBox(height: 30),
            // แสดง QR Code เฉพาะเมื่อต้องจ่ายเงินเพิ่ม
            if (needToPayMore) ...[
              const Text('สแกน QR Code เพื่อชำระเงิน', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey)),
                child: const Icon(Icons.qr_code_2, size: 150),
              ),
              const SizedBox(height: 40),
            ],
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // 1. สร้างตั๋วใหม่
                  // แปลงเวลาสตริง เช่น "07:30" ให้เป็น DateTime จริง
                  List<String> timeParts = trainInfo['dep'].split(':');
                  DateTime departureDateTime = DateTime(
                    date.year, date.month, date.day, 
                    int.parse(timeParts[0]), int.parse(timeParts[1])
                  );

                  final newTicket = Ticket(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    origin: origin,
                    destination: destination,
                    departureTime: departureDateTime,
                    trainType: trainInfo['type'],
                    trainNo: trainInfo['no'],
                    cabinClass: cabinInfo['code'],
                    passengers: passengers,
                    totalPrice: totalPrice,
                  );

                  // 2. บันทึกลง MockDatabase
                  MockDatabase.addTicket(newTicket);

                  // 3. ถ้าเป็นการเปลี่ยนตั๋ว ให้ลบตั๋วเก่าออก
                  if (oldTicket != null) {
                    MockDatabase.removeTicket(oldTicket!);
                  }

                  showDialog(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('สำเร็จ'),
                      content: Text(oldTicket != null ? 'เปลี่ยนแปลงตั๋วเรียบร้อยแล้ว' : 'การจองเสร็จสมบูรณ์'),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(c);
                            // กลับไปหน้าแรกสุด (Home)
                            Navigator.popUntil(context, (route) => route.isFirst);
                          },
                          child: const Text('ตกลง'),
                        )
                      ],
                    ),
                  );
                },
                child: const Text('เรียบร้อย', style: TextStyle(fontSize: 18)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}