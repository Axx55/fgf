import 'app_config.dart';

class SupabaseConfig {
  static const String url = AppConfig.supabaseUrl;
  static const String anonKey = AppConfig.supabaseAnonKey;

  // Table names
  static const String tableAdmins = 'admins';
  static const String tableClientTypes = 'client_types';
  static const String tableClients = 'clients';
  static const String tableCities = 'cities';
  static const String tableDistricts = 'districts';
  static const String tableSchools = 'schools';
  static const String tableRequests = 'requests';
  static const String tableBanks = 'banks';
  static const String tablePaymentTransactions = 'payment_transactions';
  static const String tableSubscriptions = 'subscriptions';
  static const String tableBuses = 'buses';
  static const String tableDrivers = 'drivers';
  static const String tableRoutes = 'routes';
  static const String tableRouteSubscriptions = 'route_subscriptions';

  // RPC function names
  static const String rpcVerifyClientLogin = 'verify_client_login';
  static const String rpcRegisterClient = 'register_client';
  static const String rpcGetClientByPhone = 'get_client_by_phone';
  static const String rpcUpdateClient = 'update_client';
  static const String rpcVerifyAdminLogin = 'verify_admin_login';
  static const String rpcVerifyDriverLogin = 'verify_driver_login';
  static const String rpcSubmitRequest = 'submit_request';
  static const String rpcGetClientRequests = 'get_client_requests';
  static const String rpcGetClientPayments = 'get_client_payments';
  static const String rpcGetSubscriptionRemaining =
      'get_subscription_remaining';
}
