// lib/screens/search_page.dart
import 'package:flutter/material.dart';
import '../data/mock_data.dart'; // Import Model
import 'ticket_selection_page.dart';

class SearchPage extends StatefulWidget {
  final Ticket? oldTicket; // รับตั๋วเดิมมา ถ้ามีแสดงว่ามาเปลี่ยนตั๋ว

  const SearchPage({super.key, this.oldTicket});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String? origin;
  String? destination;
  bool isRoundTrip = false;
  DateTime? travelDate;
  int passengers = 1;

  final List<String> stations = [
    'สถานีกลางกรุงเทพอภิวัฒน์',
    'เชียงใหม่',
    'อุบลราชธานี',
    'ชุมทางหาดใหญ่'
  ];

  @override
  void initState() {
    super.initState();
    // ถ้าเป็นการเปลี่ยนตั๋ว ให้ดึงข้อมูลเดิมมาใส่ (Option) หรือเริ่มใหม่ก็ได้
    // ในที่นี้ให้เริ่มกรอกใหม่ตามโจทย์ แต่จำนวนคนอาจจะเท่าเดิมได้
    if (widget.oldTicket != null) {
      passengers = widget.oldTicket!.passengers;
    }
  }

  void _search() {
    if (origin == null || destination == null || travelDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณากรอกข้อมูลให้ครบถ้วน')),
      );
      return;
    }
    if (origin == destination) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ต้นทางและปลายทางต้องไม่ซ้ำกัน')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TicketSelectionPage(
          origin: origin!,
          destination: destination!,
          date: travelDate!,
          passengers: passengers,
          oldTicket: widget.oldTicket, // ส่งตั๋วเดิมต่อไป
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.oldTicket != null ? 'ค้นหาเที่ยวรถใหม่' : 'ค้นหาเที่ยวรถไฟ'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.oldTicket != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.orange[100], borderRadius: BorderRadius.circular(8)),
                  child: const Row(
                    children: [
                      Icon(Icons.info, color: Colors.orange),
                      SizedBox(width: 10),
                      Expanded(child: Text('กำลังทำการเปลี่ยนตั๋ว กรุณาเลือกเที่ยวรถใหม่')),
                    ],
                  ),
                ),
              const Text('ต้นทาง', style: TextStyle(fontWeight: FontWeight.bold)),
              DropdownButtonFormField<String>(
                value: origin,
                decoration: const InputDecoration(hintText: 'กรุณาเลือกสถานีต้นทาง'),
                items: stations.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (val) => setState(() => origin = val),
              ),
              const SizedBox(height: 10),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('ไป-กลับ ?'),
                  Switch(
                    value: isRoundTrip, 
                    activeColor: const Color(0xFF8B0000),
                    onChanged: (val) => setState(() => isRoundTrip = val)
                  ),
                ],
              ),
              const SizedBox(height: 10),

              const Text('ปลายทาง', style: TextStyle(fontWeight: FontWeight.bold)),
              DropdownButtonFormField<String>(
                value: destination,
                decoration: const InputDecoration(hintText: 'กรุณาเลือกสถานีปลายทาง'),
                items: stations.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (val) => setState(() => destination = val),
              ),
              const SizedBox(height: 20),

              const Text('วันเดินทางไป', style: TextStyle(fontWeight: FontWeight.bold)),
              InkWell(
                onTap: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) setState(() => travelDate = picked);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(travelDate == null 
                        ? 'วว/ดด/ปปปป' 
                        : '${travelDate!.day}/${travelDate!.month}/${travelDate!.year + 543}'),
                      const Icon(Icons.calendar_today),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              const Text('จำนวนผู้โดยสาร', style: TextStyle(fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle, color: Colors.orange),
                      onPressed: () {
                        if (passengers > 1) setState(() => passengers--);
                      },
                    ),
                    Text('$passengers', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: Colors.orange),
                      onPressed: () {
                        if (passengers < 50) setState(() => passengers++);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _search,
                  child: const Text('ค้นหา', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}