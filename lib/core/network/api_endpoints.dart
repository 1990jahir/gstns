/// Centralized API endpoint definitions synced with Apidog (Project ID 1394685, main).
class ApiEndpoints {
  static const String baseUrl = 'https://gstsof.com';
  static const String devBaseUrl = 'https://gstsof.test:8444';

  // ---------------- Auth (Before Login - Basic Auth) ----------------
  static const String challenge = '/api/v1/auth/challenge';
  static const String login = '/api/v1/auth/login';
  static const String refreshToken = '/api/v1/auth/token/refresh';
  static const String sendOtp = '/api/v1/auth/otp/send';
  static const String verifyOtp = '/api/v1/auth/otp/verify';

  // ---------------- Auth & Context (After Login - Bearer Auth) ----------------
  static const String logout = '/api/v1/auth/logout';
  static const String me = '/api/v1/auth/me';
  static const String meContext = '/api/v1/me/context';
  static const String gstinLookup = '/api/v1/gstin/lookup';

  // ---------------- Sign-up Flow (Basic Auth + PoW Challenge) ----------------
  static const String registerCheck = '/api/v1/register/check';
  static const String registerGstinLookup = '/api/v1/register/gstin-lookup';
  static const String registerOtpSend = '/api/v1/register/otp/send';
  static const String registerOtpVerify = '/api/v1/register/otp/verify';
  static const String register = '/api/v1/register';
  static const String verifyGstin = registerGstinLookup; // Backward compatibility alias

  // ---------------- Dashboard (Bearer Auth + X-Financial-Year / X-Branch-Id) ----------------
  static const String dashboardOverview = '/api/v1/dashboard/overview';
  static const String dashboardChart = '/api/v1/dashboard/chart';
  static const String dashboardIncomeExpense = '/api/v1/dashboard/income-expense';
  static const String dashboardRecentActivity = '/api/v1/dashboard/recent-activity';

  // ---------------- Customers (Bearer Auth) ----------------
  static const String customers = '/api/v1/customers';
  static String customerById(int id) => '/api/v1/customers/$id';
  static String customerStatus(int id) => '/api/v1/customers/$id/status';

  // ---------------- Vendors (Bearer Auth) ----------------
  static const String vendors = '/api/v1/vendors';
  static String vendorById(int id) => '/api/v1/vendors/$id';
  static String vendorStatus(int id) => '/api/v1/vendors/$id/status';

  // ---------------- Lookups (Bearer Auth) ----------------
  static const String lookupStates = '/api/v1/lookups/states';
  static const String lookupUoms = '/api/v1/lookups/uoms';
  static const String lookupGstRates = '/api/v1/lookups/gst-rates';
  static const String lookupPaymentModes = '/api/v1/lookups/payment-modes';
  static const String lookupTdsSections = '/api/v1/lookups/tds-sections';
  static const String lookupCancelReasons = '/api/v1/lookups/cancel-reasons';
  static const String lookupDocumentSeries = '/api/v1/lookups/document-series';
  static const String lookupGstTreatments = '/api/v1/lookups/gst-treatments';

  // ---------------- Legacy / Future Endpoints ----------------
  static const String invoices = '/api/v1/invoices';
  static const String purchaseBills = '/api/v1/purchase/bills';
  static const String debitNotes = '/api/v1/debit-notes';
  static const String reportsProfitLoss = '/api/v1/reports/profit-loss';

  // ---------------- Prod Env OAuth / Basic Credentials (Apidog) ----------------
  static const String defaultClientId = '01a14e3c-cf62-7271-b65e-9a822a42bd27';
  static const String defaultClientSecret = 'yMe1tn3mT71PYx4iR5HYAeYd1LMjucHd1VtIxrrk';
  static const String basicAuthToken =
      'MDFhMTRlM2MtY2Y2Mi03MjcxLWI2NWUtOWE4MjJhNDJiZDI3OnlNZTF0bjNtVDcxUFl4NGlSNUhZQWVZZDFMTWp1Y0hkMVZ0SXhycms=';

  /// Paths that require HTTP Basic authentication instead of Bearer token.
  static const Set<String> basicAuthPaths = {
    challenge,
    login,
    refreshToken,
    sendOtp,
    verifyOtp,
    registerCheck,
    registerGstinLookup,
    registerOtpSend,
    registerOtpVerify,
    register,
  };
}
