import 'category_response.dart';
import 'currency_type_response.dart';
import 'transaction_method_response.dart';
import '../shared/audit_details.dart';

class TransactionResponse extends AuditableEntity {
  final String id;
  final double value;
  final bool isExpense;
  final CategoryResponse? category;
  final CurrencyTypeResponse currencyType;
  final TransactionMethodResponse transactionMethod;

  TransactionResponse({
    required this.id,
    required this.value,
    required this.isExpense,
    this.category,
    required this.currencyType,
    required this.transactionMethod,
    required String createdBy,
    String? lastModifiedBy,
    required DateTime createdDate,
    DateTime? lastModifiedDate,
  }) : super(
          createdBy: createdBy,
          lastModifiedBy: lastModifiedBy,
          createdDate: createdDate,
          lastModifiedDate: lastModifiedDate,
        );

  factory TransactionResponse.fromJson(Map<String, dynamic> json) {
    return TransactionResponse(
      id: json['id'],
      value: json['value'],
      isExpense: json['isExpense'],
      category: json['category'] != null
          ? CategoryResponse.fromJson(json['category']) 
          : null,
      currencyType: CurrencyTypeResponse.fromJson(json['currencyType']),
      transactionMethod: TransactionMethodResponse.fromJson(json['transactionMethod']),
      createdBy: json['createdBy'],
      lastModifiedBy: json['lastModifiedBy'],
      createdDate: DateTime.parse(json['createdDate']),
      lastModifiedDate: json['lastModifiedDate'] != null
          ? DateTime.parse(json['lastModifiedDate'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'value': value,
      'isExpense': isExpense,
      'category': category?.toJson(),
      'currencyType': currencyType.toJson(),
      'transactionMethod': transactionMethod.toJson(),
      'createdBy': createdBy,
      'lastModifiedBy': lastModifiedBy,
      'createdDate': createdDate.toIso8601String(),
      'lastModifiedDate': lastModifiedDate?.toIso8601String(),
    };
  }
}