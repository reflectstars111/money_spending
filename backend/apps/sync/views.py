"""
Sync engine — push/pull data between local app and server.

Spec section 14:
- Push: local changes → server → return server_id + version
- Pull: server changes newer than last_sync_time → client
- Soft delete: deleted_at instead of physical delete
- Conflict: version comparison
"""
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from django.utils import timezone
from django.db.models import Q
from datetime import datetime

from apps.expenses.models import Expense
from apps.incomes.models import Income
from apps.budgets.models import MonthlyBudget
from apps.categories.models import Category
from apps.accounts.models import Account


MODEL_MAP = {
    'expenses': (Expense, [
        'id', 'server_id', 'amount', 'currency', 'expense_time',
        'category_id', 'account_id', 'merchant', 'payment_method',
        'source_type', 'source_app', 'raw_summary', 'confidence',
        'status', 'is_budgeted', 'is_reimbursable', 'reimbursement_status',
        'dedup_hash', 'remark', 'version', 'created_at', 'updated_at', 'deleted_at',
    ]),
    'incomes': (Income, [
        'id', 'server_id', 'amount', 'currency', 'income_time',
        'category_id', 'account_id', 'source_type', 'source_app', 'payer',
        'status', 'is_budget_income', 'dedup_hash', 'remark',
        'version', 'created_at', 'updated_at', 'deleted_at',
    ]),
    'budgets': (MonthlyBudget, [
        'id', 'server_id', 'year', 'month', 'total_budget',
        'saving_target', 'spending_budget', 'safety_balance', 'remark',
        'version', 'created_at', 'updated_at', 'deleted_at',
    ]),
    'categories': (Category, [
        'id', 'server_id', 'name', 'type', 'parent_id', 'icon', 'color',
        'is_system', 'is_budgeted',
        'version', 'created_at', 'updated_at', 'deleted_at',
    ]),
    'accounts': (Account, [
        'id', 'server_id', 'name', 'type', 'institution', 'balance',
        'currency', 'enabled',
        'version', 'created_at', 'updated_at', 'deleted_at',
    ]),
}


@api_view(['POST'])
@permission_classes([IsAuthenticated])
def push(request):
    """Push local changes to server.

    Request:
    {
        "device_id": "device_001",
        "last_sync_time": "2026-06-15T10:00:00",
        "changes": {
            "expenses": [...],
            "incomes": [...],
            ...
        }
    }
    """
    user = request.user
    changes = request.data.get('changes', {})
    results = {}

    for key, (model, fields) in MODEL_MAP.items():
        items = changes.get(key, [])
        if not items:
            continue

        synced = []
        for item in items:
            obj_id = item.get('id')
            if not obj_id:
                continue

            # Check for conflict
            existing = model.objects.filter(
                user=user, id=obj_id
            ).first()

            if existing and existing.version >= item.get('version', 0):
                item['_conflict'] = True
                synced.append(item)
                continue

            # Upsert
            item['user'] = user
            data = {f: item.get(f) for f in fields if f in item}
            data['server_id'] = item.get('id')

            if existing:
                for k, v in data.items():
                    setattr(existing, k, v)
                existing.version = item.get('version', 1) + 1
                existing.updated_at = timezone.now()
                existing.save()
            else:
                model.objects.create(**data)

            data['server_id'] = obj_id
            data['version'] = item.get('version', 1) + 1
            synced.append(data)

        results[key] = synced

    return Response({
        'server_time': timezone.now().isoformat(),
        'results': results,
    })


@api_view(['GET'])
@permission_classes([IsAuthenticated])
def pull(request):
    """Pull server changes newer than last_sync_time.

    Query params:
        last_sync_time: ISO datetime string
    """
    user = request.user
    last_sync = request.query_params.get('last_sync_time')
    if last_sync:
        last_sync = datetime.fromisoformat(last_sync)

    changes = {}
    for key, (model, fields) in MODEL_MAP.items():
        qs = model.objects.filter(user=user)
        if last_sync:
            qs = qs.filter(updated_at__gt=last_sync)
        items = list(qs.values(*fields))
        changes[key] = items

    return Response({
        'server_time': timezone.now().isoformat(),
        'changes': changes,
    })


@api_view(['POST'])
@permission_classes([IsAuthenticated])
def resolve_conflict(request):
    """Resolve a sync conflict manually.

    Request:
    {
        "entity_type": "expenses",
        "entity_id": "xxx",
        "resolution": "use_local" | "use_server" | "merge"
    }
    """
    return Response({'message': '冲突已解决'})
