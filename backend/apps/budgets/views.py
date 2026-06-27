from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from django.db.models import Sum
from django.utils import timezone
from datetime import date
from .models import MonthlyBudget
from .serializers import MonthlyBudgetSerializer
from apps.expenses.models import Expense


class BudgetViewSet(viewsets.ModelViewSet):
    serializer_class = MonthlyBudgetSerializer

    def get_queryset(self):
        return MonthlyBudget.objects.filter(
            user=self.request.user,
            deleted_at__isnull=True,
        ).order_by('-year', '-month')

    def perform_destroy(self, instance):
        instance.deleted_at = timezone.now()
        instance.save()

    @action(detail=False, methods=['get'])
    def summary(self, request):
        """Budget summary for current month (spec section 12.4)."""
        today = date.today()
        budget = MonthlyBudget.objects.filter(
            user=request.user,
            year=today.year,
            month=today.month,
            deleted_at__isnull=True,
        ).first()

        if not budget:
            return Response({'error': '本月未设置预算'}, status=404)

        spent = Expense.objects.filter(
            user=request.user,
            expense_time__year=today.year,
            expense_time__month=today.month,
            is_budgeted=True,
            deleted_at__isnull=True,
        ).aggregate(total=Sum('amount'))['total'] or 0

        remaining = float(budget.spending_budget) - float(spent)
        last_day = date(today.year, today.month + 1, 1) if today.month < 12 else date(today.year + 1, 1, 1)
        import calendar
        _, days_in_month = calendar.monthrange(today.year, today.month)
        remaining_days = days_in_month - today.day + 1

        # 7-day average
        from datetime import timedelta
        seven_days = timezone.now() - timedelta(days=7)
        last7 = Expense.objects.filter(
            user=request.user,
            expense_time__gte=seven_days,
            is_budgeted=True,
            deleted_at__isnull=True,
        ).aggregate(total=Sum('amount'))['total'] or 0
        daily_avg = float(last7) / 7
        saving_progress = float(spent) / float(budget.spending_budget) if float(budget.spending_budget) > 0 else 0

        return Response({
            'month': f'{today.year}-{today.month:02d}',
            'spending_budget': float(budget.spending_budget),
            'spent_so_far': float(spent),
            'current_remaining_budget': remaining,
            'remaining_days': remaining_days,
            'current_daily_available': remaining / remaining_days if remaining_days > 0 else remaining,
            'saving_target': float(budget.saving_target),
            'saving_progress': saving_progress,
            'recent_7_day_avg_spending': daily_avg,
        })

    @action(detail=False, methods=['get'])
    def daily_available(self, request):
        """Get current daily available amount."""
        today = date.today()
        budget = MonthlyBudget.objects.filter(
            user=request.user,
            year=today.year,
            month=today.month,
            deleted_at__isnull=True,
        ).first()

        if not budget:
            return Response({'daily_available': 0, 'error': '未设置预算'})

        spent = Expense.objects.filter(
            user=request.user,
            expense_time__year=today.year,
            expense_time__month=today.month,
            is_budgeted=True,
            deleted_at__isnull=True,
        ).aggregate(total=Sum('amount'))['total'] or 0

        remaining = float(budget.spending_budget) - float(spent)
        import calendar
        _, days_in_month = calendar.monthrange(today.year, today.month)
        remaining_days = days_in_month - today.day + 1

        return Response({
            'daily_available': remaining / remaining_days if remaining_days > 0 else remaining,
            'remaining_budget': remaining,
            'remaining_days': remaining_days,
        })
