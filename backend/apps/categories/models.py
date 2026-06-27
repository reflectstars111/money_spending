from django.db import models
from apps.users.models import User


class Category(models.Model):
    id = models.CharField(max_length=64, primary_key=True)
    server_id = models.CharField(max_length=64, null=True, blank=True)
    user = models.ForeignKey(User, on_delete=models.CASCADE, null=True, blank=True,
                             related_name='categories')

    name = models.CharField(max_length=100)
    type = models.CharField(max_length=50)  # 'expense' or 'income'
    parent_id = models.CharField(max_length=64, null=True, blank=True)
    icon = models.CharField(max_length=100, null=True, blank=True)
    color = models.CharField(max_length=50, null=True, blank=True)
    is_system = models.BooleanField(default=False)
    is_budgeted = models.BooleanField(default=True)

    version = models.IntegerField(default=1)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    deleted_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = 'categories'
