from rest_framework import viewsets
from django.utils import timezone
from .models import Income
from .serializers import IncomeSerializer


class IncomeViewSet(viewsets.ModelViewSet):
    serializer_class = IncomeSerializer

    def get_queryset(self):
        return Income.objects.filter(
            user=self.request.user,
            deleted_at__isnull=True,
        ).order_by('-income_time')

    def perform_destroy(self, instance):
        instance.deleted_at = timezone.now()
        instance.save()
