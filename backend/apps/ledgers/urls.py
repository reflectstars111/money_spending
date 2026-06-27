from rest_framework.routers import DefaultRouter
from .views import LedgerViewSet, ProjectViewSet, ReimbursementViewSet

router = DefaultRouter()
router.register(r'ledgers', LedgerViewSet, basename='ledger')
router.register(r'projects', ProjectViewSet, basename='project')
router.register(r'reimbursements', ReimbursementViewSet, basename='reimbursement')
urlpatterns = router.urls
