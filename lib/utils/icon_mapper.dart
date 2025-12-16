import 'package:flutter/material.dart';

Icon getCategoryIcon(int? iconId, double size) {
  switch (iconId) {
    case 1: // Fuel
      return Icon(Icons.local_gas_station, color: Colors.blue, size: size);
    case 2: // Travel
      return Icon(Icons.airplane_ticket, color: Colors.orange, size: size);
    case 3: // Transport
      return Icon(Icons.directions_car, color: Colors.green, size: size);
    case 4: // Health
      return Icon(Icons.health_and_safety, color: Colors.red, size: size);
    case 5: // Gift
      return Icon(Icons.card_giftcard, color: Colors.purple, size: size);
    case 6: // Groceries
      return Icon(Icons.shopping_cart, color: Colors.green, size: size);
    case 7: // Maintenance
      return Icon(Icons.build, color: Colors.grey, size: size);
    case 8: // Education
      return Icon(Icons.school, color: Colors.blueAccent, size: size);
    case 9: // Entertainment
      return Icon(Icons.movie, color: Colors.pink, size: size);
    case 10: // Rent
      return Icon(Icons.home, color: Colors.brown, size: size);
    case 11: // Mortgage
      return Icon(Icons.account_balance, color: Colors.teal, size: size);
    default:
      return Icon(Icons.attach_money, color: Colors.green, size: size);
  }
}

Icon getTransactionMethodIcon(String? transactionMethod, double size) {
  switch (transactionMethod?.toLowerCase()) {
    case "cash":
      return Icon(Icons.money, color: Colors.green, size: size);
    case "card":
      return Icon(Icons.credit_card, color: Colors.blue, size: size);
    default:
      return Icon(Icons.payment, color: Colors.grey, size: size);
  }
}