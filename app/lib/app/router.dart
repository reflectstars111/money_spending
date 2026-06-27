import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/home/home_page.dart';
import '../features/expense/expense_list_page.dart';
import '../features/expense/expense_add_page.dart';
import '../features/expense/expense_detail_page.dart';
import '../features/income/income_list_page.dart';
import '../features/income/income_add_page.dart';
import '../features/budget/budget_setting_page.dart';
import '../features/planning/purchase_impact_page.dart';
import '../features/category/category_list_page.dart';
import '../features/category/category_edit_page.dart';
import '../features/account/account_list_page.dart';
import '../features/account/account_edit_page.dart';
import '../features/statistics/statistics_page.dart';
import '../features/notification_listener/notification_list_page.dart';
import '../features/notification_listener/notification_permission_page.dart';
import '../features/notification_listener/notification_settings_page.dart';
import '../features/ai_advice/ai_advice_page.dart';
import '../features/ledger/ledger_list_page.dart';
import '../features/ledger/ledger_create_page.dart';
import '../features/ledger/ledger_member_page.dart';
import '../features/ledger/join_ledger_page.dart';
import '../features/reimbursement/reimbursement_page.dart';
import '../features/statistics/enhanced_statistics_page.dart';
import '../features/export/data_export_page.dart';
import '../features/import/bill_import_page.dart';
import '../features/reminder/reminder_settings_page.dart';
import '../features/recurring_expense/recurring_expense_list_page.dart';
import '../features/recurring_expense/recurring_expense_edit_page.dart';
import '../features/planned_purchase/planned_purchase_list_page.dart';
import '../features/planned_purchase/planned_purchase_edit_page.dart';
import '../features/auth/login_page.dart';
import '../features/auth/register_page.dart';
import '../features/auth/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authProvider);
  return GoRouter(
    initialLocation: auth.isAuthenticated ? '/' : '/login',
    redirect: (context, state) {
      final isAuth = ref.read(authProvider).isAuthenticated;
      final isLoginRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';
      if (!isAuth && !isLoginRoute) return '/login';
      if (isAuth && isLoginRoute) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),
      // Expense routes
      GoRoute(
        path: '/expenses',
        name: 'expenses',
        builder: (context, state) => const ExpenseListPage(),
      ),
      GoRoute(
        path: '/expenses/add',
        name: 'expense-add',
        builder: (context, state) => const ExpenseAddPage(),
      ),
      GoRoute(
        path: '/expenses/:id',
        name: 'expense-detail',
        builder: (context, state) => ExpenseDetailPage(
          expenseId: state.pathParameters['id']!,
        ),
      ),
      // Income routes
      GoRoute(
        path: '/incomes',
        name: 'incomes',
        builder: (context, state) => const IncomeListPage(),
      ),
      GoRoute(
        path: '/incomes/add',
        name: 'income-add',
        builder: (context, state) => const IncomeAddPage(),
      ),
      // Budget routes
      GoRoute(
        path: '/budget',
        name: 'budget',
        builder: (context, state) => const BudgetSettingPage(),
      ),
      // Planning routes
      GoRoute(
        path: '/planning',
        name: 'planning',
        builder: (context, state) => const PurchaseImpactPage(),
      ),
      // Category routes
      GoRoute(
        path: '/categories',
        name: 'categories',
        builder: (context, state) => const CategoryListPage(),
      ),
      GoRoute(
        path: '/categories/add',
        name: 'category-add',
        builder: (context, state) => const CategoryEditPage(),
      ),
      GoRoute(
        path: '/categories/:id/edit',
        name: 'category-edit',
        builder: (context, state) => CategoryEditPage(
          categoryId: state.pathParameters['id'],
        ),
      ),
      // Account routes
      GoRoute(
        path: '/accounts',
        name: 'accounts',
        builder: (context, state) => const AccountListPage(),
      ),
      GoRoute(
        path: '/accounts/add',
        name: 'account-add',
        builder: (context, state) => const AccountEditPage(),
      ),
      GoRoute(
        path: '/accounts/:id/edit',
        name: 'account-edit',
        builder: (context, state) => AccountEditPage(
          accountId: state.pathParameters['id'],
        ),
      ),
      // Statistics
      GoRoute(
        path: '/statistics',
        name: 'statistics',
        builder: (context, state) => const StatisticsPage(),
      ),
      // Notification routes
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationListPage(),
      ),
      GoRoute(
        path: '/notification-permission',
        name: 'notification-permission',
        builder: (context, state) => const NotificationPermissionPage(),
      ),
      GoRoute(
        path: '/notification-settings',
        name: 'notification-settings',
        builder: (context, state) => const NotificationSettingsPage(),
      ),
      // AI Advice
      GoRoute(
        path: '/ai-advice',
        name: 'ai-advice',
        builder: (context, state) => const AiAdvicePage(),
      ),
      // Recurring Expenses
      GoRoute(
        path: '/recurring',
        name: 'recurring',
        builder: (context, state) => const RecurringExpenseListPage(),
      ),
      GoRoute(
        path: '/recurring/add',
        name: 'recurring-add',
        builder: (context, state) => const RecurringExpenseEditPage(),
      ),
      GoRoute(
        path: '/recurring/:id/edit',
        name: 'recurring-edit',
        builder: (context, state) => RecurringExpenseEditPage(
          expenseId: state.pathParameters['id'],
        ),
      ),
      // Statistics (enhanced)
      GoRoute(
        path: '/stats',
        name: 'stats',
        builder: (context, state) => const EnhancedStatisticsPage(),
      ),
      // Data Export
      GoRoute(
        path: '/export',
        name: 'export',
        builder: (context, state) => const DataExportPage(),
      ),
      // Bill Import
      GoRoute(
        path: '/import',
        name: 'import-bill',
        builder: (context, state) => const BillImportPage(),
      ),
      // Reminder Settings
      GoRoute(
        path: '/reminders',
        name: 'reminders',
        builder: (context, state) => const ReminderSettingsPage(),
      ),
      // Ledgers
      GoRoute(
        path: '/ledgers',
        name: 'ledgers',
        builder: (context, state) => const LedgerListPage(),
      ),
      GoRoute(
        path: '/ledger/create',
        name: 'ledger-create',
        builder: (context, state) => const LedgerCreatePage(),
      ),
      GoRoute(
        path: '/ledger/:id/members',
        name: 'ledger-members',
        builder: (context, state) => LedgerMemberPage(
          ledgerId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/ledger/join',
        name: 'ledger-join',
        builder: (context, state) => const JoinLedgerPage(),
      ),
      // Reimbursement
      GoRoute(
        path: '/reimbursements',
        name: 'reimbursements',
        builder: (context, state) => const ReimbursementPage(),
      ),
      // Planned Purchases
      GoRoute(
        path: '/planned',
        name: 'planned',
        builder: (context, state) => const PlannedPurchaseListPage(),
      ),
      GoRoute(
        path: '/planned/add',
        name: 'planned-add',
        builder: (context, state) => const PlannedPurchaseEditPage(),
      ),
      GoRoute(
        path: '/planned/:id/edit',
        name: 'planned-edit',
        builder: (context, state) => PlannedPurchaseEditPage(
          purchaseId: state.pathParameters['id'],
        ),
      ),
    ],
  );
});
