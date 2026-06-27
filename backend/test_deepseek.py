"""Test DeepSeek API connectivity."""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'config.settings')
import django; django.setup()

from apps.ai.deepseek_client import DeepSeekClient

c = DeepSeekClient()
r = c.chat(
    system_prompt=c.SYSTEM_PROMPT,
    user_message='本月可花预算3000元，已花1500元，剩余15天，当前日均可花100元。请给一句简短建议。'
)
print('[OK] DeepSeek API')
print('---')
print(r)
