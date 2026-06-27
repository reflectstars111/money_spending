from django.db import models
from apps.users.models import User


class Income(models.Model):
    id = models.CharField(max_length=64, primary_key=True)
    server_id = models.CharField(max_length=64, null=True, blank=True)
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='incomes')

    amount = models.DecimalField(max_digits=12, decimal_places=2)
    currency = models.CharField(max_length=10, default='CNY')
    income_time = models.DateTimeField()

    category_id = models.CharField(max_length=64, null=True, blank=True)
    account_id = models.CharField(max_length=64, null=True, blank=True)
    source_type = models.CharField(max_length=50, default='manual')
    source_app = models.CharField(max_length=100, null=True, blank=True)
    payer = models.CharField(max_length=255, null=True, blank=True)

    status = models.CharField(max_length=50, default='confirmed')
    is_budget_income = models.BooleanField(default=True)

    dedup_hash = models.CharField(max_length=128, null=True, blank=True)
    remark = models.TextField(null=True, blank=True)

    version = models.IntegerField(default=1)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    deleted_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = 'incomes'
