"""Shared ledgers — family, couple, team, and project accounting.

Spec section 9.17: 家庭/团队账本模块
"""
from django.db import models
from apps.users.models import User


class SharedLedger(models.Model):
    """A shared ledger for multi-user accounting."""
    id = models.CharField(max_length=64, primary_key=True)
    name = models.CharField(max_length=100)
    description = models.TextField(null=True, blank=True)
    ledger_type = models.CharField(
        max_length=50,
        choices=[
            ('personal', '个人'),
            ('family', '家庭'),
            ('couple', '情侣'),
            ('team', '团队'),
            ('project', '项目'),
        ],
        default='family',
    )
    owner = models.ForeignKey(User, on_delete=models.CASCADE, related_name='owned_ledgers')
    invite_code = models.CharField(max_length=20, unique=True, null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    deleted_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = 'shared_ledgers'


class LedgerMember(models.Model):
    """Membership in a shared ledger."""
    ROLE_CHOICES = [
        ('owner', '拥有者'),
        ('admin', '管理员'),
        ('member', '普通成员'),
        ('viewer', '只读'),
    ]

    id = models.CharField(max_length=64, primary_key=True)
    ledger = models.ForeignKey(SharedLedger, on_delete=models.CASCADE, related_name='members')
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='ledger_memberships')
    role = models.CharField(max_length=20, choices=ROLE_CHOICES, default='member')
    joined_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'ledger_members'
        unique_together = ('ledger', 'user')


class Project(models.Model):
    """Project within a team ledger for project expense tracking."""
    id = models.CharField(max_length=64, primary_key=True)
    ledger = models.ForeignKey(SharedLedger, on_delete=models.CASCADE, related_name='projects')
    name = models.CharField(max_length=100)
    budget = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    description = models.TextField(null=True, blank=True)
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'ledger_projects'


class Reimbursement(models.Model):
    """Reimbursement request for a team expense."""
    STATUS_CHOICES = [
        ('submitted', '已提交'),
        ('approved', '已批准'),
        ('reimbursed', '已报销'),
        ('rejected', '已拒绝'),
    ]

    id = models.CharField(max_length=64, primary_key=True)
    ledger = models.ForeignKey(SharedLedger, on_delete=models.CASCADE, related_name='reimbursements')
    applicant = models.ForeignKey(User, on_delete=models.CASCADE, related_name='reimbursements')
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    description = models.TextField()
    category = models.CharField(max_length=64, null=True, blank=True)
    project = models.ForeignKey(Project, on_delete=models.SET_NULL, null=True, blank=True)
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='submitted')
    reviewer = models.ForeignKey(User, on_delete=models.SET_NULL, null=True, blank=True, related_name='reviewed_reimbursements')
    reviewed_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'reimbursements'
