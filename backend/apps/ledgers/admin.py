"""Django admin customization for shared ledgers."""
from django.contrib import admin
from .models import SharedLedger, LedgerMember, Project, Reimbursement


@admin.register(SharedLedger)
class SharedLedgerAdmin(admin.ModelAdmin):
    list_display = ['name', 'ledger_type', 'owner', 'member_count', 'created_at']
    list_filter = ['ledger_type', 'created_at']
    search_fields = ['name', 'owner__username']
    readonly_fields = ['invite_code', 'created_at']

    def member_count(self, obj):
        return obj.members.count()
    member_count.short_description = '成员数'


@admin.register(LedgerMember)
class LedgerMemberAdmin(admin.ModelAdmin):
    list_display = ['ledger', 'user', 'role', 'joined_at']
    list_filter = ['role']


@admin.register(Project)
class ProjectAdmin(admin.ModelAdmin):
    list_display = ['name', 'ledger', 'budget', 'is_active']


@admin.register(Reimbursement)
class ReimbursementAdmin(admin.ModelAdmin):
    list_display = ['description', 'applicant', 'amount', 'status', 'ledger', 'created_at']
    list_filter = ['status', 'ledger']
    search_fields = ['description', 'applicant__username']
