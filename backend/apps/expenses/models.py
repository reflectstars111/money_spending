from django.db import models
from apps.users.models import User


class Expense(models.Model):
    """支出记录 (spec section 11.2)"""

    id = models.CharField(max_length=64, primary_key=True)
    server_id = models.CharField(max_length=64, null=True, blank=True)
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='expenses')

    amount = models.DecimalField(max_digits=12, decimal_places=2)
    currency = models.CharField(max_length=10, default='CNY')
    expense_time = models.DateTimeField()

    category_id = models.CharField(max_length=64, null=True, blank=True)
    account_id = models.CharField(max_length=64, null=True, blank=True)
    merchant = models.CharField(max_length=255, null=True, blank=True)
    payment_method = models.CharField(max_length=50, null=True, blank=True)

    source_type = models.CharField(max_length=50, default='manual')
    source_app = models.CharField(max_length=100, null=True, blank=True)
    raw_summary = models.TextField(null=True, blank=True)
    confidence = models.DecimalField(max_digits=5, decimal_places=2, null=True)

    status = models.CharField(max_length=50, default='confirmed')
    is_budgeted = models.BooleanField(default=True)
    is_reimbursable = models.BooleanField(default=False)
    reimbursement_status = models.CharField(max_length=50, null=True, blank=True)

    dedup_hash = models.CharField(max_length=128, null=True, blank=True)
    remark = models.TextField(null=True, blank=True)

    version = models.IntegerField(default=1)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    deleted_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = 'expenses'
        indexes = [
            models.Index(fields=['user', 'expense_time']),
            models.Index(fields=['user', 'category_id']),
            models.Index(fields=['dedup_hash']),
        ]


class ExpenseAttachment(models.Model):
    """支出附件（小票、发票图片）"""
    expense = models.ForeignKey(Expense, on_delete=models.CASCADE, related_name='attachments')
    file_url = models.URLField()
    file_type = models.CharField(max_length=50)  # image, pdf
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'expense_attachments'
