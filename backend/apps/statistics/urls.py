from django.urls import path
from . import views

urlpatterns = [
    path('monthly-summary', views.monthly_summary, name='monthly-summary'),
]
