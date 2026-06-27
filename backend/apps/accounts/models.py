from django.db import models
from apps.users.models import User


class Account(models.Model):
    id = models.CharField(max_length=64, primary_key=True)
    server_id = models.CharField(max_length=64, null=True, blank=True)
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='accounts')

    name = models.CharField(max_length=100)
    type = models.CharField(max_length=50, null=True, blank=True)
    institution = models.CharField(max_length=100, null=True, blank=True)
    balance = models.DecimalField(max_digits=12, decimal_places=2, null=True)
    currency = models.CharField(max_length=10, default='CNY')
    enabled = models.BooleanField(default=True)

    version = models.IntegerField(default=1)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    deleted_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = 'accounts'
