class AppConstants {
  // App Info
  static const String appName = 'Diamond Fit';
  static const String appVersion = '1.0.0';

  // Routes
  static const String loginRoute = '/login';
  static const String registerRoute = '/register';
  static const String homeRoute = '/home';
  static const String customerListRoute = '/customers';
  static const String customerDetailRoute = '/customer-detail';
  static const String addCustomerRoute = '/add-customer';
  static const String sessionPlanRoute = '/session-plan';
  static const String paymentPlanRoute = '/payment-plan';
  static const String attendanceRoute = '/attendance';
  static const String calendarRoute = '/calendar';
  static const String reportsRoute = '/reports';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String customersCollection = 'customers';
  static const String sessionsCollection = 'sessions';
  static const String paymentsCollection = 'payments';
  static const String attendanceCollection = 'attendance';

  // Validation
  static const int minPasswordLength = 6;
  static const int maxNameLength = 50;
  static const int tcLength = 11;
  static const int phoneLength = 10;

  // Date Formats
  static const String dateFormat = 'dd/MM/yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';

  // Error Messages
  static const String networkError = 'İnternet bağlantınızı kontrol edin';
  static const String genericError = 'Bir hata oluştu. Lütfen tekrar deneyin';
  static const String authError = 'Giriş bilgilerinizi kontrol edin';
  static const String requiredField = 'Bu alan zorunludur';
}
