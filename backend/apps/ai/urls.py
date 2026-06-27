from django.urls import path
from . import views

urlpatterns = [
    path('planning-advice', views.planning_advice, name='ai-planning-advice'),
    path('purchase-advice', views.purchase_advice, name='ai-purchase-advice'),
    path('saving-advice', views.saving_advice, name='ai-saving-advice'),
    path('monthly-summary', views.monthly_summary, name='ai-monthly-summary'),
]
