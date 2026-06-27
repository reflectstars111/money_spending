from django.db import models
from apps.users.models import User


class MonthlyBudget(models.Model):
    id = models.CharField(max_length=64, primary_key=True)
    server_id = models.CharField(max_length=64, null=True, blank=True)
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='budgets')

    year = models.IntegerField()
    month = models.IntegerField()

    total_budget = models.DecimalField(max_digits=12, decimal_places=2)
    saving_target = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    spending_budget = models.DecimalField(max_digits=12, decimal_places=2)
    safety_balance = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    remark = models.TextField(null=True, blank=True)

    version = models.IntegerField(default=1)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    deleted_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = 'monthly_budgets'
        unique_together = ('user', 'year', 'month')
