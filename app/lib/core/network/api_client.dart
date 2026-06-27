import 'package:dio/dio.dart';

/// API client for communicating with the Django backend.
class ApiClient {
  late final Dio dio;

  ApiClient({String? baseUrl}) {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl ?? 'http://10.0.2.2:8000/api', // Android emulator → host
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    // Auth interceptor
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        // Token will be injected by the auth provider
        handler.next(options);
      },
      onError: (error, handler) {
        handler.next(error);
      },
    ));
  }

  /// Set the JWT access token for authenticated requests.
  void setToken(String? token) {
    if (token != null) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      dio.options.headers.remove('Authorization');
    }
  }

  // ── Auth ───────────────────────────────────────────

  Future<Response> register(Map<String, dynamic> data) =>
      dio.post('/auth/register', data: data);

  Future<Response> login(Map<String, dynamic> data) =>
      dio.post('/auth/login', data: data);

  Future<Response> logout(Map<String, dynamic> data) =>
      dio.post('/auth/logout', data: data);

  Future<Response> getProfile() => dio.get('/auth/profile');

  Future<Response> updateProfile(Map<String, dynamic> data) =>
      dio.put('/auth/profile', data: data);

  // ── Expenses ───────────────────────────────────────

  Future<Response> getExpenses({Map<String, dynamic>? params}) =>
      dio.get('/expenses/', queryParameters: params);

  Future<Response> createExpense(Map<String, dynamic> data) =>
      dio.post('/expenses/', data: data);

  Future<Response> updateExpense(String id, Map<String, dynamic> data) =>
      dio.put('/expenses/$id/', data: data);

  Future<Response> deleteExpense(String id) =>
      dio.delete('/expenses/$id/');

  // ── Incomes ────────────────────────────────────────

  Future<Response> getIncomes({Map<String, dynamic>? params}) =>
      dio.get('/incomes/', queryParameters: params);

  Future<Response> createIncome(Map<String, dynamic> data) =>
      dio.post('/incomes/', data: data);

  Future<Response> updateIncome(String id, Map<String, dynamic> data) =>
      dio.put('/incomes/$id/', data: data);

  Future<Response> deleteIncome(String id) =>
      dio.delete('/incomes/$id/');

  // ── Budget ─────────────────────────────────────────

  Future<Response> getBudgetSummary() =>
      dio.get('/budget/summary/');

  Future<Response> getDailyAvailable() =>
      dio.get('/budget/daily_available/');

  Future<Response> createBudget(Map<String, dynamic> data) =>
      dio.post('/budget/', data: data);

  // ── Planning ───────────────────────────────────────

  Future<Response> calculatePurchaseImpact(Map<String, dynamic> data) =>
      dio.post('/planning/purchase-impact', data: data);

  // ── Categories ─────────────────────────────────────

  Future<Response> getCategories({Map<String, dynamic>? params}) =>
      dio.get('/categories/', queryParameters: params);

  Future<Response> createCategory(Map<String, dynamic> data) =>
      dio.post('/categories/', data: data);

  // ── Accounts ───────────────────────────────────────

  Future<Response> getAccounts() => dio.get('/accounts/');

  Future<Response> createAccount(Map<String, dynamic> data) =>
      dio.post('/accounts/', data: data);

  // ── Sync ───────────────────────────────────────────

  Future<Response> pushSync(Map<String, dynamic> data) =>
      dio.post('/sync/push', data: data);

  Future<Response> pullSync({String? lastSyncTime}) =>
      dio.get('/sync/pull', queryParameters: {
        if (lastSyncTime != null) 'last_sync_time': lastSyncTime,
      });

  // ── Ledgers ────────────────────────────────────────

  Future<Response> getLedgers() => dio.get('/ledgers/');

  Future<Response> createLedger(Map<String, dynamic> data) =>
      dio.post('/ledgers/', data: data);

  Future<Response> joinLedger(String id, String inviteCode) =>
      dio.post('/ledgers/$id/join/', data: {'invite_code': inviteCode});

  Future<Response> leaveLedger(String id) =>
      dio.post('/ledgers/$id/leave/');

  Future<Response> updateMemberRole(String ledgerId, Map<String, dynamic> data) =>
      dio.put('/ledgers/$ledgerId/update_member_role/', data: data);

  Future<Response> removeMember(String ledgerId, String userId) =>
      dio.delete('/ledgers/$ledgerId/remove_member/', data: {'user_id': userId});

  // ── Reimbursement ───────────────────────────────────

  Future<Response> getReimbursements({String? ledgerId}) =>
      dio.get('/reimbursements/', queryParameters: {
        if (ledgerId != null) 'ledger_id': ledgerId,
      });

  Future<Response> createReimbursement(Map<String, dynamic> data) =>
      dio.post('/reimbursements/', data: data);

  Future<Response> reviewReimbursement(String id, String action) =>
      dio.post('/reimbursements/$id/review/', data: {'action': action});

  // ── Projects ────────────────────────────────────────

  Future<Response> getProjects({String? ledgerId}) =>
      dio.get('/projects/', queryParameters: {
        if (ledgerId != null) 'ledger_id': ledgerId,
      });

  Future<Response> createProject(Map<String, dynamic> data) =>
      dio.post('/projects/', data: data);

  // ── AI ─────────────────────────────────────────────

  Future<Response> getPlanningAdvice(Map<String, dynamic> data) =>
      dio.post('/ai/planning-advice', data: data);

  Future<Response> getPurchaseAdvice(Map<String, dynamic> data) =>
      dio.post('/ai/purchase-advice', data: data);

  Future<Response> getSavingAdvice(Map<String, dynamic> data) =>
      dio.post('/ai/saving-advice', data: data);

  Future<Response> getMonthlySummary(Map<String, dynamic> data) =>
      dio.post('/ai/monthly-summary', data: data);
}
