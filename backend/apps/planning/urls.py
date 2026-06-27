from django.urls import path
from . import views

urlpatterns = [
    path('purchase-impact', views.purchase_impact, name='purchase-impact'),
]
