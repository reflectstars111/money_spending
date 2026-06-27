from rest_framework import viewsets
from django.utils import timezone
from .models import Account
from .serializers import AccountSerializer


class AccountViewSet(viewsets.ModelViewSet):
    serializer_class = AccountSerializer

    def get_queryset(self):
        return Account.objects.filter(
            user=self.request.user,
            deleted_at__isnull=True,
            enabled=True,
        ).order_by('name')

    def perform_destroy(self, instance):
        instance.deleted_at = timezone.now()
        instance.enabled = False
        instance.save()
