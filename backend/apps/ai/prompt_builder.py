"""
Prompt builder for DeepSeek AI.

Constructs structured prompts from budget and spending data.
DeepSeek uses an OpenAI-compatible Chat Completions API.
"""


def build_planning_advice_prompt(data: dict) -> str:
    """Build prompt for general budget planning advice.

    Input schema (spec section 7.5):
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
    return f"""你是一位个人理财顾问。请根据以下用户数据给出预算分析：

本月可花预算：{data['month_budget']} 元
本月计划存钱：{data['saving_target']} 元
本月已支出：{data['spent_so_far']} 元
本月剩余天数：{data['remaining_days']} 天
当前日均可花：{data['current_daily_available']} 元
最近7天日均支出：{data['recent_7_day_avg_spending']} 元
超支分类：{', '.join(data.get('top_overspent_categories', [])) or '无'}

请给出：
1. 当前预算状态是否健康（一句话）
2. 接下来每天建议控制在多少元以内
3. 是否还能完成本月存钱目标
4. 1-2条具体的节省建议

请用简洁友好的语气，回复不超过200字。"""


def build_purchase_advice_prompt(data: dict) -> str:
    """Build prompt for purchase impact advice.

    Input includes purchase details and budget status.
    """
    return f"""你是一位个人理财顾问。用户想买一件商品，请根据以下数据给出购买建议：

【商品信息】
商品名称：{data.get('purchase_name', '未指定')}
商品价格：{data['purchase_amount']} 元

【当前预算】
本月可花预算：{data['month_budget']} 元
当前已支出：{data['spent_so_far']} 元
当前剩余：{data['current_remaining_budget']} 元
剩余天数：{data['remaining_days']} 天
当前日均可花：{data['current_daily_available']} 元

【购买后】
购买后剩余：{data['remaining_after_purchase']} 元
购买后日均可花：{data['daily_available_after_purchase']} 元
日均可花减少：{data['daily_available_reduction']} 元

最近7天日均支出：{data.get('recent_7_day_avg_spending', 0)} 元

请给出：
1. 是否建议现在购买（推荐/谨慎/不推荐）
2. 购买后的预算状态预判
3. 如果不建议现在买，建议什么时候买
4. 是否有其他支付建议（如分期）

请用简洁友好的语气，回复不超过200字。"""


def build_saving_advice_prompt(data: dict) -> str:
    """Build prompt for saving/spending reduction advice."""
    return f"""你是一位个人理财顾问。请分析以下用户的消费数据，给出节省建议：

本月可花预算：{data['month_budget']} 元
本月已支出：{data['spent_so_far']} 元
剩余天数：{data['remaining_days']} 天
当前日均可花：{data['current_daily_available']} 元
最近7天日均支出：{data['recent_7_day_avg_spending']} 元
存钱目标：{data['saving_target']} 元

各分类支出：
{data.get('category_breakdown', '暂无数据')}

请提供：
1. 哪些分类可以削减开支
2. 接下来每天建议预算调整到多少
3. 1-2条具体的省钱建议

请用简洁友好的语气，回复不超过200字。"""


def build_monthly_summary_prompt(data: dict) -> str:
    """Build prompt for monthly financial summary."""
    return f"""你是一位个人理财顾问。请根据以下月度数据生成总结：

【收支概况】
本月总收入：{data['total_income']} 元
本月总支出：{data['total_expense']} 元
本月结余：{data['balance']} 元
计划存钱：{data['saving_target']} 元
实际存钱：{data['actual_saving']} 元

【预算执行】
本月预算：{data['month_budget']} 元
预算使用率：{data.get('budget_usage_rate', 0)}%
超支分类：{', '.join(data.get('overspent_categories', [])) or '无'}
节省最多分类：{', '.join(data.get('underspent_categories', [])) or '无'}

【下月建议】
请给出下月预算调整建议和存钱目标建议。

请用友好的语气，回复在300字以内。"""
