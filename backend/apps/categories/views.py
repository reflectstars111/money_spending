from rest_framework import viewsets
from django.utils import timezone
from django.db.models import Q
from .models import Category
from .serializers import CategorySerializer


class CategoryViewSet(viewsets.ModelViewSet):
    serializer_class = CategorySerializer

    def get_queryset(self):
        qs = Category.objects.filter(deleted_at__isnull=True)
        type_filter = self.request.query_params.get('type')
        if type_filter:
            qs = qs.filter(type=type_filter)
        return qs.filter(
            Q(user=self.request.user) | Q(is_system=True)
        ).order_by('type', 'name')

    def perform_destroy(self, instance):
        if instance.is_system:
            return  # Cannot delete system categories
        instance.deleted_at = timezone.now()
        instance.save()
