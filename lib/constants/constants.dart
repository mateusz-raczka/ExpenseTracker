class ApiUrls {
  // Base URL for the API
  static const String baseUrl = 'http://10.0.2.2:8887/api'; // 192.168.1.29:8887 / 10.0.2.2:8887

  // Authentication Endpoints
  static const String loginUrl = '/user/login';
  static const String registerUrl = '/user/register';
  static const String refreshTokenUrl = '/user/refresh_token';

  // Transaction Endpoints
  static const String transactionDeleteUrl = '/transaction/delete/';
  static const String transactionUpdateUrl = '/transaction/update/';
  static const String transactionCreateUrl = '/transaction/add/';
  static const String transactionGetAllUrl = '/transaction/getalltransactions/';
  static const String transactionGetByIdUrl = '/transaction/getbyid/';

  // Incomes Endpoints
  static const String incomeGetAllUrl = '/transaction/getallincomes/';

  // Expenses Endpoints
  static const String expenseGetAllUrl = '/transaction/getallexpenses/';

  // Category Endpoints
  static const String categoryGetAllUrl = '/category/getall/';
  static const String categoryGetByIdUrl = '/category/getbyid/';
  static const String categoryCreateUrl = '/category/add/';
  static const String categoryUpdateUrl = '/category/update/';
  static const String categoryDeleteUrl = '/category/delete/';

  // Transaction Method Endpoints
  static const String transactionMethodGetAllUrl = '/transactionmethod/getall/';

  // Category Budget Endpoints
  static const String categoryBudgetAddUrl = '/categorybudget/add';
  static const String categoryBudgetGetAllUrl = '/categorybudget/getall';
  static const String categoryBudgetGetByIdUrl = '/categorybudget/getbyid/';
  static const String categoryBudgetUpdateUrl = '/categorybudget/update/';
  static const String categoryBudgetDeleteUrl = '/categorybudget/delete/';

  // Currency Type Endpoints
  static const String currencyTypeGetAllUrl = '/currencytype/getall/';

  // Period Type Endpoints
  static const String periodTypeGetAllUrl = '/periodtype/getall/';

  // Chart Data Endpoints
  static const String chartGetDataUrl = '/chart/getbyperiodtype/';

  // Settings Endpoints
  static const String settingsUpdateUrl = '/settings/update/';

  // Reports endpoints
  static const String chartReportGenerateUrl = '/reports/generatechartexcel';
}