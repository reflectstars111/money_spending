# 花哪儿了 — 部署指南

## 一、总体架构部署方案

```
┌─────────────────────────────────────────────────────┐
│  用户手机 (Android/iOS)                              │
│  └── Flutter App (APK/IPA)                          │
└──────────────┬──────────────────────────────────────┘
               │ HTTPS
┌──────────────▼──────────────────────────────────────┐
│  云服务器 (VPS)                                      │
│  ├── Nginx (反向代理 + 静态文件)                      │
│  ├── Django + Gunicorn (REST API)                   │
│  ├── PostgreSQL (主数据库)                           │
│  ├── Redis (缓存 + Celery 消息队列)                   │
│  └── Celery Worker (异步任务: AI/OCR/导入)           │
└─────────────────────────────────────────────────────┘
               │
┌──────────────▼──────────────────────────────────────┐
│  DeepSeek API (AI 建议)                              │
└─────────────────────────────────────────────────────┘
```

---

## 二、方案选择

### 方案 A：Docker Compose 单机部署（推荐个人开发者）

**适用**：1 台 VPS，月费 ¥50-100（2核4G）

**步骤**：

```bash
# 1. 在 VPS 上安装 Docker
curl -fsSL https://get.docker.com | sh

# 2. 上传代码
scp -r backend/ user@your-server:/app/

# 3. 配置环境变量
cd /app/backend
cp .env.example .env
nano .env  # 填入 DJANGO_SECRET_KEY、DEEPSEEK_API_KEY、数据库密码等

# 4. 生成 Django SECRET_KEY
python3 -c "import secrets; print(secrets.token_urlsafe(50))"
# 把输出填入 .env 的 DJANGO_SECRET_KEY

# 5. 启动所有服务
docker-compose up -d

# 6. 运行数据库迁移
docker-compose exec web python manage.py migrate

# 7. 创建管理员
docker-compose exec web python manage.py createsuperuser
```

docker-compose.yml 已包含：PostgreSQL + Redis + Django + Celery，开箱即用。

### 方案 B：简易部署（无 Docker，SQLite）

**适用**：低配置 VPS / 快速测试

```bash
# 1. 安装依赖
pip install -r requirements.txt

# 2. 确保 settings.py 中 DEBUG=True 且未设置 USE_POSTGRES
# （自动使用 SQLite）

# 3. 迁移 + 启动
python manage.py migrate
gunicorn config.wsgi:application --bind 0.0.0.0:8000 --workers 2
```

> 注意：SQLite 不适合多用户并发，正式上线建议用方案 A。

---

## 三、生产环境配置

### 3.1 创建生产环境 settings

```bash
# 在 backend/ 目录下创建 .env.production
```

关键配置：

```ini
DEBUG=False
DJANGO_SECRET_KEY=<随机生成的50位密钥>
ALLOWED_HOSTS=your-domain.com,你的服务器IP
USE_POSTGRES=True
DB_NAME=money_spending
DB_USER=postgres
DB_PASSWORD=<强密码>
DB_HOST=db
REDIS_URL=redis://redis:6379/0
DEEPSEEK_API_KEY=sk-xxx
```

### 3.2 Nginx 配置

在服务器上创建 `/etc/nginx/sites-available/money`：

```nginx
server {
    listen 80;
    server_name your-domain.com;

    client_max_body_size 20M;  # 支持账单文件上传

    location /static/ {
        alias /app/backend/staticfiles/;
    }

    location /media/ {
        alias /app/backend/media/;
    }

    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

启用并配置 HTTPS：

```bash
sudo ln -s /etc/nginx/sites-available/money /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx

# 安装 HTTPS 证书（Let's Encrypt 免费）
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d your-domain.com
```

---

## 四、Flutter App 打包发布

### 4.1 Android APK

```bash
cd app

# 生成签名密钥（仅首次）
keytool -genkey -v -keystore ~/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# 创建 android/key.properties
cat > android/key.properties << EOF
storePassword=<密码>
keyPassword=<密码>
keyAlias=upload
storeFile=/path/to/upload-keystore.jks
EOF

# 修改 android/app/build.gradle 读取签名配置（见下方）

# 构建 release APK
flutter build apk --release
# 输出：build/app/outputs/flutter-apk/app-release.apk
```

### 4.2 修改 `android/app/build.gradle`

在 `android {` 块之前添加：

```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

### 4.3 修改 API 地址指向生产服务器

在 `app/lib/core/network/api_client.dart` 中：

```dart
ApiClient({String? baseUrl}) {
  dio = Dio(BaseOptions(
    // 生产环境：改为你的服务器域名
    baseUrl: baseUrl ?? 'https://your-domain.com/api',
    // 本地开发：Android 模拟器用 10.0.2.2，真机用局域网 IP
    // baseUrl: baseUrl ?? 'http://192.168.1.100:8000/api',
    ...
  ));
}
```

### 4.4 发布到应用商店

- **Google Play**：上传 AAB（`flutter build appbundle`），一次性费用 $25
- **国内应用商店**：华为/小米/OPPO/VIVO/应用宝，各需开发者账号
- **iOS App Store**：需要 Mac + 开发者账号 ¥688/年

---

## 五、日常运维命令

```bash
# 查看服务状态
docker-compose ps

# 查看日志
docker-compose logs -f web
docker-compose logs -f celery

# 重启服务
docker-compose restart web

# 更新代码后
git pull
docker-compose build web
docker-compose up -d
docker-compose exec web python manage.py migrate

# 数据库备份
docker-compose exec db pg_dump -U postgres money_spending > backup.sql

# 数据库恢复
docker-compose exec -T db psql -U postgres money_spending < backup.sql

# 查看 Celery 任务
docker-compose exec redis redis-cli
> KEYS *
```

---

## 六、推荐 VPS 供应商

| 供应商 | 最低配置 | 月费 | 备注 |
|--------|---------|------|------|
| 阿里云 ECS | 2核4G | ¥68起 | 国内访问快，需备案 |
| 腾讯云轻量 | 2核4G | ¥67起 | 国内首选 |
| AWS Lightsail | 2核4G | $20 | 海外用户 |
| DigitalOcean | 2核4G | $24 | 海外简单易用 |
| Vultr | 2核4G | $24 | 全球多机房 |

> 如果用 SQLite + 简易部署，1核2G 即可（¥35/月）。

---

## 七、快速启动检查清单

- [ ] VPS 已购买并 SSH 可登录
- [ ] 域名已解析到 VPS IP
- [ ] `.env` 文件已配置（SECRET_KEY, API_KEY, DB密码）
- [ ] `docker-compose up -d` 全部启动正常
- [ ] `python manage.py migrate` 迁移完成
- [ ] Nginx + HTTPS 配置完成
- [ ] 浏览器访问 `https://your-domain.com/api/auth/login` 返回 JSON
- [ ] Flutter App API 地址已改为生产域名
- [ ] APK 已签名构建
- [ ] 用户注册 → 记账 → AI 建议全流程测试通过
