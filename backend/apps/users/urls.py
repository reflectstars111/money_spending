from django.urls import path
from . import views

urlpatterns = [
    path('register', views.register, name='auth-register'),
    path('login', views.login, name='auth-login'),
    path('logout', views.logout, name='auth-logout'),
    path('profile', views.profile, name='user-profile'),
    path('change-password', views.change_password, name='change-password'),
    path('delete-account', views.delete_account, name='delete-account'),
]
