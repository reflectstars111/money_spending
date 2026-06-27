from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from django.db.models import Sum
from django.utils import timezone
from datetime import date
from apps.expenses.models import Expense


@api_view(['GET'])
@permission_classes([IsAuthenticated])
def monthly_summary(request):
    """Monthly income/expense summary."""
    today = date.today()
    year = int(request.query_params.get('year', today.year))
    month = int(request.query_params.get('month', today.month))

    expenses = Expense.objects.filter(
        user=request.user,
        expense_time__year=year,
        expense_time__month=month,
        deleted_at__isnull=True,
    )

    total_expense = expenses.aggregate(total=Sum('amount'))['total'] or 0
    total_count = expenses.count()

    # By category
    by_category = list(
        expenses.values('category_id')
        .annotate(total=Sum('amount'))
        .order_by('-total')
    )

    return Response({
        'year': year,
        'month': month,
        'total_expense': float(total_expense),
        'total_count': total_count,
        'by_category': [
            {'category_id': c['category_id'], 'amount': float(c['total'])}
            for c in by_category
        ],
    })
