from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from django.utils import timezone
from django.db.models import Sum, Q
from .models import Expense
from .serializers import ExpenseSerializer


class ExpenseViewSet(viewsets.ModelViewSet):
    serializer_class = ExpenseSerializer

    def get_queryset(self):
        qs = Expense.objects.filter(
            user=self.request.user,
            deleted_at__isnull=True,
        )
        # Filters
        year = self.request.query_params.get('year')
        month = self.request.query_params.get('month')
        category_id = self.request.query_params.get('category_id')
        account_id = self.request.query_params.get('account_id')
        min_amount = self.request.query_params.get('min_amount')
        max_amount = self.request.query_params.get('max_amount')
        keyword = self.request.query_params.get('keyword')

        if year and month:
            qs = qs.filter(
                expense_time__year=year,
                expense_time__month=month,
            )
        if category_id:
            qs = qs.filter(category_id=category_id)
        if account_id:
            qs = qs.filter(account_id=account_id)
        if min_amount:
            qs = qs.filter(amount__gte=min_amount)
        if max_amount:
            qs = qs.filter(amount__lte=max_amount)
        if keyword:
            qs = qs.filter(
                Q(merchant__icontains=keyword) | Q(remark__icontains=keyword)
            )

        return qs.order_by('-expense_time')

    def perform_destroy(self, instance):
        """Soft delete."""
        instance.deleted_at = timezone.now()
        instance.save()

    @action(detail=False, methods=['post'])
    def notification(self, request):
        """Batch create from notification data."""
        data = request.data
        if isinstance(data, list):
            serializer = self.get_serializer(data=data, many=True)
        else:
            serializer = self.get_serializer(data=data)

        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)
