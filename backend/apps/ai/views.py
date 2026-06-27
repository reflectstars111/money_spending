"""
AI planning API endpoints.

POST /api/ai/planning-advice   — Budget analysis and advice
POST /api/ai/purchase-advice    — Purchase impact advice
POST /api/ai/saving-advice      — Spending reduction advice
POST /api/ai/monthly-summary    — Monthly financial summary
"""
import logging
from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response

from .deepseek_client import DeepSeekClient
from .prompt_builder import (
    build_planning_advice_prompt,
    build_purchase_advice_prompt,
    build_saving_advice_prompt,
    build_monthly_summary_prompt,
)

logger = logging.getLogger(__name__)
_client = DeepSeekClient()


def _get_ai_response(prompt_builder, data: dict) -> Response:
    """Helper: call DeepSeek and return JSON response."""
    try:
        user_message = prompt_builder(data)
        reply = _client.chat(
            system_prompt=DeepSeekClient.SYSTEM_PROMPT,
            user_message=user_message,
        )
        return Response({
            "success": True,
            "advice": reply,
        })
    except Exception as e:
        logger.error(f"AI request failed: {e}")
        return Response({
            "success": False,
            "error": str(e),
            "advice": _client._fallback_response(""),
        }, status=status.HTTP_500_INTERNAL_SERVER_ERROR)


@api_view(["POST"])
@permission_classes([IsAuthenticated])
def planning_advice(request):
    """Budget planning advice.

    Request body (spec section 7.5):
    {
        "month_budget": 3000,
        "saving_target": 2000,
        "spent_so_far": 1500,
        "remaining_days": 15,
        "current_daily_available": 100,
        "recent_7_day_avg_spending": 92,
        "top_overspent_categories": ["餐饮", "购物"]
    }
    """
    return _get_ai_response(build_planning_advice_prompt, request.data)


@api_view(["POST"])
@permission_classes([IsAuthenticated])
def purchase_advice(request):
    """Purchase impact advice.

    Request body:
    {
        "purchase_name": "耳机",
        "purchase_amount": 450,
        "month_budget": 3000,
        "spent_so_far": 1500,
        "current_remaining_budget": 1500,
        "remaining_days": 15,
        "current_daily_available": 100,
        "remaining_after_purchase": 1050,
        "daily_available_after_purchase": 70,
        "daily_available_reduction": 30,
        "recent_7_day_avg_spending": 92
    }
    """
    return _get_ai_response(build_purchase_advice_prompt, request.data)


@api_view(["POST"])
@permission_classes([IsAuthenticated])
def saving_advice(request):
    """Spending reduction / saving advice.

    Request body:
    {
        "month_budget": 3000,
        "spent_so_far": 1500,
        "remaining_days": 15,
        "current_daily_available": 100,
        "recent_7_day_avg_spending": 92,
        "saving_target": 2000,
        "category_breakdown": "餐饮: 600, 交通: 300, 购物: 400"
    }
    """
    return _get_ai_response(build_saving_advice_prompt, request.data)


@api_view(["POST"])
@permission_classes([IsAuthenticated])
def monthly_summary(request):
    """Monthly financial summary with AI insights.

    Request body:
    {
        "total_income": 12000,
        "total_expense": 3500,
        "balance": 8500,
        "saving_target": 2000,
        "actual_saving": 1800,
        "month_budget": 3000,
        "budget_usage_rate": 116,
        "overspent_categories": ["餐饮"],
        "underspent_categories": ["交通"]
    }
    """
    return _get_ai_response(build_monthly_summary_prompt, request.data)
