// lib/data/mock_data.dart
import 'package:flutter/material.dart';

// โมเดลข้อมูลตั๋ว (ของเดิม)
class Ticket {
  final String id;
  final String origin;
  final String destination;
  final DateTime departureTime;
  final String trainType;
  final String trainNo;
  final String cabinClass;
  final int passengers;
  final int totalPrice;

  Ticket({
    required this.id,
    required this.origin,
    required this.destination,
    required this.departureTime,
    required this.trainType,
    required this.trainNo,
    required this.cabinClass,
    required this.passengers,
    required this.totalPrice,
  });
}

// --- ส่วนที่เพิ่มใหม่สำหรับ User ---
class User {
  String email; // หรือเบอร์โทร
  String password;
  String name;

  User({required this.email, required this.password, required this.name});
}

class MockDatabase {
  // เก็บรายการตั๋ว
  static List<Ticket> bookedTickets = [];

  static void addTicket(Ticket ticket) {
    bookedTickets.add(ticket);
  }

  static void removeTicket(Ticket ticket) {
    bookedTickets.removeWhere((t) => t.id == ticket.id);
  }

  // --- เก็บผู้ใช้ปัจจุบันที่ Login อยู่ ---
  static User? currentUser;
}
