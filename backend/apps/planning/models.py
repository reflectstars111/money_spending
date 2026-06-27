from django.db import models
from apps.users.models import User


class PlannedPurchase(models.Model):
    """计划购买 (spec section 11.7)"""
    id = models.CharField(max_length=64, primary_key=True)
    server_id = models.CharField(max_length=64, null=True, blank=True)
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='planned_purchases')

    name = models.CharField(max_length=255)
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    planned_date = models.DateField(null=True, blank=True)
    category_id = models.CharField(max_length=64, null=True, blank=True)

    priority = models.CharField(max_length=50, null=True, blank=True)
    necessity_level = models.CharField(max_length=50, null=True, blank=True)
    payment_type = models.CharField(max_length=50, null=True, blank=True)

    installment_months = models.IntegerField(default=1)
    monthly_payment = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    down_payment = models.DecimalField(max_digits=12, decimal_places=2, default=0)

    status = models.CharField(max_length=50, default='planned')
    remark = models.TextField(null=True, blank=True)

    version = models.IntegerField(default=1)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    deleted_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = 'planned_purchases'
