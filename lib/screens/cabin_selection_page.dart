import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import 'payment_page.dart';

class CabinSelectionPage extends StatefulWidget {
  final String origin;
  final String destination;
  final DateTime date;
  final int passengers;
  final Map<String, dynamic> trainInfo;
  final Ticket? oldTicket;

  const CabinSelectionPage({
    super.key,
    required this.origin,
    required this.destination,
    required this.date,
    required this.passengers,
    required this.trainInfo,
    this.oldTicket,
  });

  @override
  State<CabinSelectionPage> createState() => _CabinSelectionPageState();
}

class _CabinSelectionPageState extends State<CabinSelectionPage> {
  int? selectedCabinIndex;

  // ฟังก์ชันดึงข้อมูลตู้โดยสาร ให้สัมพันธ์กับขบวนรถ (Mock Data อิง รฟท.)
  List<Map<String, dynamic>> getCabinsForTrain() {
    String trainType = widget.trainInfo['type'];
    String trainNo = widget.trainInfo['no'];

    // 1. รถด่วนพิเศษ CNR (รถแดงรุ่นใหม่) - ขบวน 9, 23, 31
    if (trainType.contains('CNR') || ['9', '23', '31'].contains(trainNo)) {
      return [
        {
          'code': 'อาน.cnr',
          'name': 'ชั้น 1 (เหมาห้อง)',
          'class': 'First Class CNR',
          'type': 'ปรับอากาศ',
          'seatType': 'เตียงนอน',
          'price': 1453,
        },
        {
          'code': 'อนท.cnr',
          'name': 'ชั้น 2 (เตียงล่าง)',
          'class': 'Second Class CNR',
          'type': 'ปรับอากาศ',
          'seatType': 'เตียงนอน',
          'price': 941,
        },
        {
          'code': 'อนท.cnr',
          'name': 'ชั้น 2 (เตียงบน)',
          'class': 'Second Class CNR',
          'type': 'ปรับอากาศ',
          'seatType': 'เตียงนอน',
          'price': 841,
        },
        {
          'code': 'เลดี้',
          'name': 'Lady Car (เฉพาะสุภาพสตรี)',
          'class': 'Second Class CNR',
          'type': 'ปรับอากาศ',
          'seatType': 'เตียงนอน',
          'price': 941,
        },
      ];
    }
    // 2. รถด่วนพิเศษ ดีเซลราง (สปรินเตอร์) - ขบวน 7, 21, 39, 41, etc.
    else if (trainType.contains('ด่วนพิเศษ') &&
        !trainType.contains('CNR') &&
        (int.tryParse(trainNo) ?? 0) < 50) {
      // ส่วนใหญ่รถดีเซลรางจะมีแค่แบบนั่งปรับอากาศ
      return [
        {
          'code': 'กซข.ป.',
          'name': 'นั่งปรับอากาศ',
          'class': 'ชั้น 2',
          'type': 'ปรับอากาศ',
          'seatType': 'นั่ง',
          'price': 640,
        },
      ];
    }
    // 3. รถเร็ว (Rapid) - ขบวน 109, 135, 139, 169, 171
    else if (trainType.contains('เร็ว')) {
      return [
        {
          'code': 'บชท.',
          'name': 'นั่งพัดลม (เบาะนวม)',
          'class': 'ชั้น 2',
          'type': 'พัดลม',
          'seatType': 'นั่ง',
          'price': 430,
        },
        {
          'code': 'บชส.',
          'name': 'นั่งพัดลม (ธรรมดา)',
          'class': 'ชั้น 3',
          'type': 'พัดลม',
          'seatType': 'นั่ง',
          'price': 230,
        },
        {
          'code': 'บนท.ป.',
          'name': 'นอนปรับอากาศ',
          'class': 'ชั้น 2',
          'type': 'ปรับอากาศ',
          'seatType': 'เตียงนอน',
          'price': 750,
        },
      ];
    }
    // 4. รถด่วน (Express) / รถทั่วไป - ขบวน 51, 83, 85
    else {
      return [
        {
          'code': 'บนอ.ป.',
          'name': 'ชั้น 1 (ห้องส่วนตัว)',
          'class': 'First Class',
          'type': 'ปรับอากาศ',
          'seatType': 'เตียงนอน',
          'price': 1200,
        },
        {
          'code': 'บนท.ป.',
          'name': 'นอนปรับอากาศ',
          'class': 'ชั้น 2',
          'type': 'ปรับอากาศ',
          'seatType': 'เตียงนอน',
          'price': 790,
        },
        {
          'code': 'บนท.',
          'name': 'นอนพัดลม',
          'class': 'ชั้น 2',
          'type': 'พัดลม',
          'seatType': 'เตียงนอน',
          'price': 550,
        },
        {
          'code': 'บชส.',
          'name': 'นั่งพัดลม',
          'class': 'ชั้น 3',
          'type': 'พัดลม',
          'seatType': 'นั่ง',
          'price': 250,
        },
      ];
    }
  }

  void _goToPayment() {
    if (selectedCabinIndex == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('กรุณาเลือกตู้โดยสาร')));
      return;
    }

    final cabins = getCabinsForTrain();
    final selectedCabin = cabins[selectedCabinIndex!];

    int pricePerPerson = selectedCabin['price'];
    int total = pricePerPerson * widget.passengers;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentPage(
          origin: widget.origin,
          destination: widget.destination,
          date: widget.date,
          passengers: widget.passengers,
          trainInfo: widget.trainInfo,
          cabinInfo: selectedCabin,
          totalPrice: total,
          oldTicket: widget.oldTicket,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cabins = getCabinsForTrain();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'เลือกตู้โดยสาร (${widget.trainInfo['no']})',
        ), // แสดงเลขขบวนที่หัวข้อ
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
          ),
        ],
      ),
      body: Column(
        children: [
          // Header Summary
          Container(
            padding: const EdgeInsets.all(15),
            color: Colors.grey[100],
            child: Row(
              children: [
                const Icon(Icons.train, color: Color(0xFF8B0000)),
                const SizedBox(width: 10),
                Text(
                  '${widget.trainInfo['type']} ขบวน ${widget.trainInfo['no']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: cabins.length,
              itemBuilder: (context, index) {
                final cabin = cabins[index];
                bool isSelected = selectedCabinIndex == index;

                // กำหนดไอคอนตามประเภทที่นั่ง
                IconData seatIcon = Icons.chair; // นั่ง
                if (cabin['seatType'].contains('นอน')) seatIcon = Icons.bed;

                // กำหนดไอคอนตามระบบปรับอากาศ
                IconData airIcon = Icons.mode_fan_off; // พัดลม
                Color airColor = Colors.grey;
                if (cabin['type'].contains('ปรับอากาศ')) {
                  airIcon = Icons.ac_unit;
                  airColor = Colors.blue;
                }

                return GestureDetector(
                  onTap: () => setState(() => selectedCabinIndex = index),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: isSelected
                          ? Border.all(color: const Color(0xFF8B0000), width: 2)
                          : Border.all(color: Colors.transparent, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Left Info
                        Expanded(
                          flex: 3,
                          child: Padding(
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${cabin['code']} : ${cabin['name']}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  cabin['class'],
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(airIcon, size: 16, color: airColor),
                                    const SizedBox(width: 5),
                                    Text(
                                      cabin['type'],
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(width: 10),
                                    const Text(
                                      '|',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                    const SizedBox(width: 10),
                                    Icon(
                                      seatIcon,
                                      size: 16,
                                      color: Colors.orange,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      cabin['seatType'],
                                      style: const TextStyle(
                                        color: Colors.orange,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Right Price
                        Expanded(
                          flex: 2,
                          child: Container(
                            height: 110,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF8B0000).withOpacity(0.1)
                                  : const Color(0xFFFFF8E1),
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(13),
                                bottomRight: Radius.circular(13),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${cabin['price']}',
                                  style: TextStyle(
                                    color: isSelected
                                        ? const Color(0xFF8B0000)
                                        : Colors.orange,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 22,
                                  ),
                                ),
                                Text(
                                  'บาท',
                                  style: TextStyle(
                                    color: isSelected
                                        ? const Color(0xFF8B0000)
                                        : Colors.orange,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _goToPayment,
                child: const Text('ชำระเงิน', style: TextStyle(fontSize: 18)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
