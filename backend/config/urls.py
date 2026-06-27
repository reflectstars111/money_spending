from django.contrib import admin
from django.urls import path, include

urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/auth/', include('apps.users.urls')),
    path('api/expenses/', include('apps.expenses.urls')),
    path('api/incomes/', include('apps.incomes.urls')),
    path('api/budget/', include('apps.budgets.urls')),
    path('api/planning/', include('apps.planning.urls')),
    path('api/categories/', include('apps.categories.urls')),
    path('api/accounts/', include('apps.accounts.urls')),
    path('api/sync/', include('apps.sync.urls')),
    path('api/ai/', include('apps.ai.urls')),
    path('api/statistics/', include('apps.statistics.urls')),
    path('api/', include('apps.ledgers.urls')),
]
