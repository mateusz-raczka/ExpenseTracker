import 'category_response.dart';
import 'currency_type_response.dart';
import 'period_type_response.dart';
import '../shared/audit_details.dart';

class CategoryBudgetResponse extends AuditableEntity {
  final String id;
  final double amount;
  final double maxAmount;
  final PeriodTypeResponse periodType;
  final CategoryResponse category;
  final CurrencyTypeResponse currencyType;

  CategoryBudgetResponse({
    required this.id,
    required this.amount,
    required this.maxAmount,
    required this.periodType,
    required this.category,
    required this.currencyType,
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

  factory CategoryBudgetResponse.fromJson(Map<String, dynamic> json) {
    return CategoryBudgetResponse(
      id: json['id'],
      amount: (json['amount'] as num).toDouble(),
      maxAmount: (json['maxAmount'] as num).toDouble(),
      periodType: PeriodTypeResponse.fromJson(json['periodType']),
      category: CategoryResponse.fromJson(json['category']),
      currencyType: CurrencyTypeResponse.fromJson(json['currencyType']),
      createdBy: json['createdBy'],
      lastModifiedBy: json['lastModifiedBy'],
      createdDate: DateTime.parse(json['createdDate']),
      lastModifiedDate:
          json['lastModifiedDate'] != null
              ? DateTime.parse(json['lastModifiedDate'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'maxAmount': maxAmount,
      'periodType': periodType.toJson(),
      'category': category.toJson(),
      'currencyType': currencyType.toJson(),
      'createdBy': createdBy,
      'lastModifiedBy': lastModifiedBy,
      'createdDate': createdDate.toIso8601String(),
      'lastModifiedDate': lastModifiedDate?.toIso8601String(),
    };
  }
}
