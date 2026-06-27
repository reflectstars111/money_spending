from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from django.shortcuts import get_object_or_404
import secrets

from .models import SharedLedger, LedgerMember, Project, Reimbursement
from .serializers import (
    SharedLedgerSerializer, LedgerMemberSerializer,
    ProjectSerializer, ReimbursementSerializer,
)


class LedgerViewSet(viewsets.ModelViewSet):
    """Shared ledger CRUD — family, couple, team, project ledgers."""
    serializer_class = SharedLedgerSerializer

    def get_queryset(self):
        return SharedLedger.objects.filter(
            members__user=self.request.user,
            deleted_at__isnull=True,
        ).distinct()

    def perform_create(self, serializer):
        ledger = serializer.save(
            owner=self.request.user,
            invite_code=secrets.token_hex(4).upper(),
        )
        # Creator becomes owner member
        LedgerMember.objects.create(
            id=secrets.token_hex(16),
            ledger=ledger,
            user=self.request.user,
            role='owner',
        )

    @action(detail=True, methods=['post'])
    def join(self, request, pk=None):
        """Join a ledger by invite code."""
        code = request.data.get('invite_code', '').strip().upper()
        ledger = self.get_object()

        if ledger.invite_code != code:
            return Response({'error': '邀请码错误'}, status=400)

        if LedgerMember.objects.filter(ledger=ledger, user=request.user).exists():
            return Response({'error': '你已经是该账本成员'}, status=400)

        member = LedgerMember.objects.create(
            id=secrets.token_hex(16),
            ledger=ledger,
            user=request.user,
            role='member',
        )
        return Response(LedgerMemberSerializer(member).data, status=201)

    @action(detail=True, methods=['post'])
    def leave(self, request, pk=None):
        """Leave a ledger."""
        ledger = self.get_object()
        if ledger.owner == request.user:
            return Response({'error': '账本拥有者不能退出，请先转让或删除账本'}, status=400)
        LedgerMember.objects.filter(ledger=ledger, user=request.user).delete()
        return Response({'message': '已退出账本'})

    @action(detail=True, methods=['put'])
    def update_member_role(self, request, pk=None):
        """Update a member's role (owner/admin only)."""
        ledger = self.get_object()
        membership = get_object_or_404(LedgerMember, ledger=ledger, user=request.user)
        if membership.role not in ['owner', 'admin']:
            return Response({'error': '无权限'}, status=403)

        target_user_id = request.data.get('user_id')
        new_role = request.data.get('role')
        target = get_object_or_404(LedgerMember, ledger=ledger, user_id=target_user_id)
        target.role = new_role
        target.save()
        return Response(LedgerMemberSerializer(target).data)

    @action(detail=True, methods=['delete'])
    def remove_member(self, request, pk=None):
        """Remove a member from the ledger."""
        ledger = self.get_object()
        membership = get_object_or_404(LedgerMember, ledger=ledger, user=request.user)
        if membership.role not in ['owner', 'admin']:
            return Response({'error': '无权限'}, status=403)

        target_user_id = request.data.get('user_id')
        LedgerMember.objects.filter(ledger=ledger, user_id=target_user_id).delete()
        return Response({'message': '成员已移除'})


class ProjectViewSet(viewsets.ModelViewSet):
    """Project CRUD within a team ledger."""
    serializer_class = ProjectSerializer

    def get_queryset(self):
        ledger_id = self.request.query_params.get('ledger_id')
        qs = Project.objects.filter(is_active=True)
        if ledger_id:
            qs = qs.filter(ledger_id=ledger_id)
        return qs


class ReimbursementViewSet(viewsets.ModelViewSet):
    """Reimbursement CRUD."""
    serializer_class = ReimbursementSerializer

    def get_queryset(self):
        user = self.request.user
        ledger_id = self.request.query_params.get('ledger_id')
        qs = Reimbursement.objects.filter(ledger__members__user=user)
        if ledger_id:
            qs = qs.filter(ledger_id=ledger_id)
        return qs.order_by('-created_at')

    def perform_create(self, serializer):
        serializer.save(applicant=self.request.user)

    @action(detail=True, methods=['post'])
    def review(self, request, pk=None):
        """Approve or reject a reimbursement (admin/owner only)."""
        reimbursement = self.get_object()
        membership = get_object_or_404(
            LedgerMember, ledger=reimbursement.ledger, user=request.user
        )
        if membership.role not in ['owner', 'admin']:
            return Response({'error': '无审批权限'}, status=403)

        action_type = request.data.get('action')
        if action_type == 'approve':
            reimbursement.status = 'approved'
        elif action_type == 'reject':
            reimbursement.status = 'rejected'
        elif action_type == 'reimburse':
            reimbursement.status = 'reimbursed'
        else:
            return Response({'error': '无效操作'}, status=400)

        reimbursement.reviewer = request.user
        reimbursement.save()
        return Response(ReimbursementSerializer(reimbursement).data)
