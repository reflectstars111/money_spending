"""
DeepSeek API client.

DeepSeek uses an OpenAI-compatible Chat Completions API:
- Base URL: https://api.deepseek.com/v1
- Model: deepseek-chat
- Auth: Bearer <api_key>
"""
import logging
from django.conf import settings
from openai import OpenAI

logger = logging.getLogger(__name__)


class DeepSeekClient:
    """Wrapper around OpenAI client configured for DeepSeek API."""

    def __init__(self, api_key: str | None = None):
        self.api_key = api_key or settings.DEEPSEEK_API_KEY
        self.client = OpenAI(
            api_key=self.api_key,
            base_url=settings.DEEPSEEK_BASE_URL,
        )
        self.model = settings.DEEPSEEK_MODEL

    def chat(
        self,
        system_prompt: str,
        user_message: str,
        temperature: float = 0.7,
        max_tokens: int = 600,
    ) -> str:
        """Send a chat completion request to DeepSeek.

        Args:
            system_prompt: System role message (persona/instructions).
            user_message: User role message (the actual data).
            temperature: Response randomness (0.0-2.0).
            max_tokens: Maximum tokens in the response.

        Returns:
            The assistant's reply text, or empty string on error.
        """
        if not self.api_key:
            logger.warning("DeepSeek API key not configured")
            return self._fallback_response(user_message)

        try:
            response = self.client.chat.completions.create(
                model=self.model,
                messages=[
                    {"role": "system", "content": system_prompt},
                    {"role": "user", "content": user_message},
                ],
                temperature=temperature,
                max_tokens=max_tokens,
                stream=False,
            )
            return response.choices[0].message.content or ""

        except Exception as e:
            logger.error(f"DeepSeek API error: {e}")
            return self._fallback_response(user_message)

    SYSTEM_PROMPT = (
        "你是一位专业的个人理财顾问，名字叫「花小呗」。"
        "你的回答应该简洁、友好、实用，像朋友给建议一样。"
        "使用中文回复，每次回答控制在200-300字以内。"
        "给出具体的数字和建议，不要泛泛而谈。"
    )

    def _fallback_response(self, user_message: str) -> str:
        """Return a generic fallback when API is unavailable."""
        return (
            "AI 助手暂时不可用。\n\n"
            "请根据页面显示的数据自行判断：\n"
            "• 如果购买后日均可花高于日常支出，可以购买\n"
            "• 如果购买后影响存钱目标，建议推迟\n"
            "• 关注超支分类，适当控制相关支出"
        )
