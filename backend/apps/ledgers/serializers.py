from rest_framework import serializers
from .models import SharedLedger, LedgerMember, Project, Reimbursement


class LedgerMemberSerializer(serializers.ModelSerializer):
    username = serializers.CharField(source='user.username', read_only=True)

    class Meta:
        model = LedgerMember
        fields = ['id', 'user', 'username', 'role', 'joined_at']


class SharedLedgerSerializer(serializers.ModelSerializer):
    members = LedgerMemberSerializer(many=True, read_only=True)
    member_count = serializers.SerializerMethodField()
    owner_name = serializers.CharField(source='owner.username', read_only=True)

    class Meta:
        model = SharedLedger
        fields = ['id', 'name', 'description', 'ledger_type', 'owner', 'owner_name',
                  'invite_code', 'members', 'member_count', 'created_at']

    def get_member_count(self, obj):
        return obj.members.count()


class ProjectSerializer(serializers.ModelSerializer):
    class Meta:
        model = Project
        fields = '__all__'


class ReimbursementSerializer(serializers.ModelSerializer):
    applicant_name = serializers.CharField(source='applicant.username', read_only=True)

    class Meta:
        model = Reimbursement
        fields = ['id', 'ledger', 'applicant', 'applicant_name', 'amount',
                  'description', 'category', 'project', 'status',
                  'reviewer', 'reviewed_at', 'created_at']
        read_only_fields = ['applicant', 'reviewer', 'reviewed_at', 'created_at']
