from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from django.db.models import Sum
from datetime import date, timedelta
from apps.expenses.models import Expense
from apps.budgets.models import MonthlyBudget


@api_view(['POST'])
@permission_classes([IsAuthenticated])
def purchase_impact(request):
    """Calculate impact of a planned purchase (spec section 12.5).

    Request:
    {
        "name": "耳机",
        "amount": 450,
        "planned_date": "2026-06-15"
    }

    Returns:
    {
        "current_remaining_budget": 1500,
        "current_daily_available": 100,
        "remaining_after_purchase": 1050,
        "daily_available_after_purchase": 70,
        "daily_available_reduction": 30,
        "status": "caution",
        "message": "..."
    }
    """
    amount = float(request.data.get('amount', 0))
    today = date.today()

    # Get budget
    budget = MonthlyBudget.objects.filter(
        user=request.user,
        year=today.year,
        month=today.month,
        deleted_at__isnull=True,
    ).first()

    if not budget:
        return Response({'error': '本月未设置预算'}, status=400)

    spending_budget = float(budget.spending_budget)
    saving_target = float(budget.saving_target)

    # Get spent
    spent = Expense.objects.filter(
        user=request.user,
        expense_time__year=today.year,
        expense_time__month=today.month,
        is_budgeted=True,
        deleted_at__isnull=True,
    ).aggregate(total=Sum('amount'))['total'] or 0
    spent = float(spent)

    # Calculate
    import calendar
    _, days_in_month = calendar.monthrange(today.year, today.month)
    remaining_days = days_in_month - today.day + 1

    current_remaining = spending_budget - spent
    current_daily = current_remaining / remaining_days if remaining_days > 0 else current_remaining

    after_remaining = current_remaining - amount
    after_daily = after_remaining / remaining_days if remaining_days > 0 else after_remaining
    reduction = current_daily - after_daily

    # 7-day avg
    seven_days_ago = today - timedelta(days=7)
    last7 = Expense.objects.filter(
        user=request.user,
        expense_time__date__gte=seven_days_ago,
        is_budgeted=True,
        deleted_at__isnull=True,
    ).aggregate(total=Sum('amount'))['total'] or 0
    recent_avg = float(last7) / 7

    # Status
    status_text = 'safe'
    if after_remaining < 0:
        status_text = 'over_budget'
    elif saving_target > 0 and after_remaining < saving_target:
        status_text = 'danger'
    elif after_daily < recent_avg:
        status_text = 'caution'

    return Response({
        'month': f'{today.year}-{today.month:02d}',
        'spending_budget': spending_budget,
        'spent_so_far': spent,
        'current_remaining_budget': current_remaining,
        'remaining_days': remaining_days,
        'current_daily_available': round(current_daily, 2),
        'purchase_amount': amount,
        'remaining_after_purchase': round(after_remaining, 2),
        'daily_available_after_purchase': round(after_daily, 2),
        'daily_available_reduction': round(reduction, 2),
        'status': status_text,
        'message': _build_message(status_text, amount, current_daily, after_daily, reduction),
    })


def _build_message(status, amount, before, after, reduction):
    messages = {
        'safe': f'购买后每天可花 {after:.0f} 元，预算健康，可以购买。',
        'caution': f'购买后每天可花 {after:.0f} 元（减少 {reduction:.0f} 元/天）。预算偏紧，建议谨慎。',
        'danger': f'购买后存钱目标可能无法完成。建议推迟或减少其他支出。',
        'over_budget': f'购买后将超支 {- (after):.2f} 元。不建议现在购买。',
    }
    return messages.get(status, '')
