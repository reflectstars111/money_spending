# 自动记账与 AI 预算规划 App 需求文档

版本：v0.2 架构整合版
项目名称：待定
产品类型：移动端自动记账与 AI 消费规划 App
目标平台：Android / iOS / 后期 Web 管理后台
核心定位：自动记录收入与支出，并通过 AI 帮助用户判断本月还能花多少钱、买某个东西是否会影响预算和存钱计划。

---

## 1. 项目背景

传统记账 App 最大的问题是用户需要手动录入每一笔消费，使用门槛较高，长期坚持困难。用户真正需要的不只是知道“已经花了多少钱”，而是希望系统能在正常消费过程中自动记录收入和支出，并进一步告诉用户：

* 本月还能花多少钱
* 接下来每天还能花多少钱
* 是否还能完成本月存钱计划
* 如果买某个价格的东西，会对本月预算产生什么影响
* 本月是否会超支
* 哪些开支需要节省
* 下个月预算是否需要调整

因此，本项目希望开发一款以 **自动记账 + AI 预算规划 + 买前测算** 为核心能力的移动端 App。

---

## 2. 产品定位

本 App 不是普通记账软件，而是一个 **自动记录 + AI 消费决策辅助工具**。

普通记账软件告诉用户：

```text
你花了多少钱。
```

本 App 告诉用户：

```text
你花完这笔钱后，接下来每天还能花多少钱。
你是否还能完成本月存钱目标。
这笔消费现在买是否合适。
```

---

## 3. 产品核心优势

### 3.1 便捷

用户正常使用微信、支付宝、银行卡、信用卡等方式消费，Android 端在用户授权后可以监听支付通知，自动识别支出和收入。

用户不需要每次消费后手动打开 App 记账。

### 3.2 AI 规划

系统不只是统计历史支出，还会根据预算、已支出、剩余天数、存钱目标和计划购买金额，动态计算：

* 当前剩余预算
* 当前日均可花金额
* 购买后剩余预算
* 购买后日均可花金额
* 是否影响本月存钱计划
* 是否建议购买、推迟购买或减少其他开支

### 3.3 本地优先

App 采用本地优先架构。支出、收入、预算计算优先在手机本地完成，即使没有网络，也可以正常记账、查看预算和进行买前测算。

有网络时再同步到服务器，实现云备份、多设备同步和 AI 规划。

---

## 4. 目标用户

### 4.1 个人用户

适合希望控制月度开支、减少冲动消费、完成存钱目标的个人用户。

### 4.2 家庭用户

适合家庭、情侣、夫妻共同管理生活支出、育儿支出、房租房贷、购物和旅游预算。

### 4.3 小团队 / 公司用户

后期可扩展为团队账本，用于统计项目支出、差旅支出、办公采购、员工报销等。

---

## 5. 平台能力说明

## 5.1 Android 端

Android 端支持：

* 手动记账
* 自动监听支付 / 收入通知
* 本地 SQLite 记账
* 本地预算计算
* 买前测算
* AI 消费建议
* 账单导入
* OCR 识别，后期支持
* 云端同步，后期增强

Android 自动监听依赖用户主动开启通知访问权限。

---

## 5.2 iOS 端

iOS 端支持：

* 手动记账
* 快捷录入
* 账单导入
* OCR 识别
* 本地预算计算
* 买前测算
* AI 消费建议
* 云端同步

iOS 端不设计读取其他 App 通知的功能，因为 iOS 不开放第三方 App 读取微信、支付宝、银行 App 通知内容的能力。

---

## 5.3 Web 管理后台

Web 管理后台作为后期功能，主要用于：

* 用户管理
* 账本管理
* 分类管理
* 预算规则配置
* 数据统计
* 团队账本管理
* 项目支出统计
* 报销管理
* 系统配置

---

## 6. 推荐技术架构

## 6.1 总体架构

项目推荐采用 **Flutter + Drift/SQLite + Android 原生通知监听 + Django 后端 + PostgreSQL + AI 规划服务** 的本地优先架构。

整体结构如下：

```text
Flutter App
│
├── UI 层
│   ├── 首页预算
│   ├── 支出收入列表
│   ├── 买前测算
│   ├── 计划购买
│   ├── 统计报表
│   └── 设置页面
│
├── 业务逻辑层
│   ├── Budget Engine 预算计算引擎
│   ├── Purchase Impact Engine 买前测算引擎
│   ├── Rule Engine 自动分类规则引擎
│   ├── Dedup Engine 去重引擎
│   └── Sync Engine 数据同步引擎
│
├── 本地数据层
│   └── Drift + SQLite
│
├── Android 原生模块
│   └── Kotlin + NotificationListenerService
│
└── 云端同步层
    └── API Sync Service
          ↓
Django 后端
│
├── 用户系统
├── 账本数据
├── 预算数据
├── AI 规划服务
├── 统计服务
├── OCR / 文件导入服务
└── PostgreSQL / Redis / Celery
```

---

## 6.2 架构选择原则

本项目不建议做成纯云端 App，而应采用 **Local-first 本地优先架构**。

原因：

1. 自动监听到支出后，需要立即写入本地账本。
2. 首页预算数据需要立即变化。
3. 买前测算需要即时反馈。
4. 用户离线时也要能记账和查看预算。
5. 本地 SQLite 查询速度快，适合移动端频繁统计。
6. 后端主要负责同步、备份、多设备、AI、导入和团队账本。

---

## 6.3 架构方案对比

### 方案 A：纯本地版

```text
Flutter + SQLite / Drift + Android 通知监听
```

优点：

* 开发快
* 成本低
* 离线可用
* 适合 Demo 和早期原型

缺点：

* 数据不能自动云备份
* 换手机数据恢复困难
* 多设备同步困难
* 家庭账本和团队账本不好做
* AI 能力受限

适用阶段：

```text
原型验证 / Demo 阶段
```

---

### 方案 B：本地优先 + 云同步

```text
Flutter + Drift/SQLite
Android Kotlin 通知监听
Django REST Framework
PostgreSQL
Redis
Celery
AI Planning Service
```

优点：

* 本地体验快
* 离线可用
* 可云备份
* 可多设备同步
* 可扩展家庭账本
* 可扩展团队账本
* 可接入 AI 规划
* 可支持账单导入和 OCR

缺点：

* 开发复杂度高于纯本地版
* 需要设计同步逻辑
* 需要服务器成本

适用阶段：

```text
正式产品第一版 / MVP 正式版本
```

本项目推荐使用此方案。

---

### 方案 C：完全云端版

```text
Flutter + API + 后端数据库
```

优点：

* 服务端逻辑统一
* 多端同步简单

缺点：

* 没网不好用
* 每次记账都依赖网络
* 自动监听后无法立即完成预算变化
* 用户体验不如本地优先
* 不适合记账类高频操作

不推荐作为第一版架构。

---

## 7. 技术选型

## 7.1 移动端

推荐：

```text
Flutter
Dart
Riverpod / Bloc
Drift + SQLite
Android Kotlin 原生模块
```

说明：

* Flutter 负责 Android 和 iOS 主体界面。
* Drift 作为 SQLite ORM，负责本地数据库。
* Riverpod 或 Bloc 用于状态管理。
* Android 自动监听功能使用 Kotlin 原生实现。
* iOS 不做通知监听，只做手动记账、导入、OCR 和预算规划。

---

## 7.2 本地数据库

推荐使用：

```text
Drift + SQLite
```

不建议直接裸用 `sqflite` 作为正式项目主要数据层。

原因：

* Drift 支持类型安全查询。
* Drift 支持数据库迁移。
* Drift 适合复杂表结构。
* Drift 支持响应式数据流。
* Drift 更适合长期维护。

---

## 7.3 Android 原生监听模块

Android 自动记账模块使用：

```text
Kotlin + NotificationListenerService
```

数据流：

```text
支付通知出现
        ↓
NotificationListenerService 捕获通知
        ↓
Kotlin 解析通知标题和内容
        ↓
判断是否为支付、收入、退款、扣款通知
        ↓
生成结构化交易对象
        ↓
通过 EventChannel / MethodChannel 传给 Flutter
        ↓
Flutter 写入本地 SQLite
        ↓
首页预算立即更新
```

---

## 7.4 后端

推荐：

```text
Django
Django REST Framework
PostgreSQL
Redis
Celery
Nginx
Docker
```

后端职责：

* 用户注册登录
* 云端账本备份
* 多设备同步
* AI 规划接口
* 账单导入
* OCR 识别
* 团队账本
* 报销管理
* Web 管理后台
* 数据统计服务

---

## 7.5 AI 模块

AI 不建议直接写在 Flutter 端，而应作为后端服务提供。

流程：

```text
Flutter App
        ↓
提交预算摘要、支出摘要、购买计划
        ↓
Django 后端整理结构化数据
        ↓
调用 AI Planning Service
        ↓
返回消费建议
```

AI 输入示例：

```json
{
  "month_budget": 3000,
  "saving_target": 2000,
  "spent_so_far": 1500,
  "remaining_days": 15,
  "current_daily_available": 100,
  "purchase_amount": 450,
  "daily_after_purchase": 70,
  "recent_7_day_avg_spending": 92,
  "top_overspent_categories": ["餐饮", "购物"]
}
```

AI 输出示例：

```text
购买后每天可花金额会从 100 元下降到 70 元。
你最近 7 天平均每天支出 92 元，因此购买后预算会偏紧。
建议推迟购买，或接下来每天减少约 22 元开支。
```

---

## 7.6 文件与 OCR

后期推荐：

```text
MinIO / S3：存储小票、发票、账单文件
OCR 服务：第三方 OCR 或本地 OCR SDK
Celery：异步处理账单导入和 OCR 识别
```

---

## 8. 核心业务流程

## 8.1 自动记账流程

```text
用户完成支付或收到收入
        ↓
支付 App / 银行 App / 系统通知产生
        ↓
Android App 在用户授权后监听通知
        ↓
系统识别通知内容
        ↓
提取金额、时间、商户、来源、收入/支出类型
        ↓
本地去重
        ↓
自动分类
        ↓
写入本地 SQLite
        ↓
首页预算立即更新
        ↓
有网络时同步到服务器
        ↓
AI 生成消费影响提醒
```

---

## 8.2 手动记账流程

```text
用户打开 App
        ↓
点击新增支出 / 新增收入
        ↓
输入金额、分类、账户、备注等信息
        ↓
保存到本地 SQLite
        ↓
首页预算立即更新
        ↓
后台同步到服务器
```

---

## 8.3 买前测算流程

```text
用户输入想购买的商品名称和价格
        ↓
系统读取本月预算、已支出、存钱目标和剩余天数
        ↓
计算购买前日均可花金额
        ↓
计算购买后日均可花金额
        ↓
判断是否影响预算和存钱计划
        ↓
AI 输出购买建议
```

---

## 8.4 数据同步流程

```text
本地新增 / 修改 / 删除数据
        ↓
写入 SQLite
        ↓
标记 sync_status
        ↓
有网络时上传到服务器
        ↓
服务器保存并返回 server_id / version
        ↓
本地更新同步状态
```

---

## 9. 功能模块

## 9.1 用户与账户模块

### 功能说明

用户可以注册、登录并管理自己的账户信息。

### 功能点

* 手机号注册
* 邮箱注册
* 登录 / 退出登录
* 修改昵称
* 修改头像
* 修改密码
* 注销账户
* 数据导出
* 数据删除

### 优先级

P0

---

## 9.2 支出记录模块

### 功能说明

记录用户每一笔支出。

### 字段要求

每笔支出包含：

* 支出金额
* 支出时间
* 支出分类
* 支付账户
* 支付方式
* 商户名称
* 备注
* 来源类型
* 是否计入预算
* 是否报销
* 报销状态
* 附件 / 小票 / 发票图片
* 同步状态

### 来源类型

```text
manual：手动录入
notification：通知识别
import：账单导入
ocr：图片识别
email：邮箱账单
api：银行或第三方接口
```

### 功能点

* 新增支出
* 编辑支出
* 删除支出
* 查询支出
* 按日期筛选
* 按分类筛选
* 按支付方式筛选
* 按账户筛选
* 按金额范围筛选
* 按关键词搜索
* 支出详情查看
* 支出附件上传
* 支出是否计入预算设置

### 优先级

P0

---

## 9.3 收入记录模块

### 功能说明

记录用户每一笔收入。

### 收入类型

* 工资
* 奖金
* 副业收入
* 报销到账
* 退款
* 转账收入
* 利息收入
* 其他收入

### 特殊处理

系统需要区分：

```text
真实收入：工资、奖金、副业收入
退款：用于抵扣原支出
报销：可计入收入，也可作为支出冲抵
内部转账：不应计入真实收入
信用卡还款：不应计入真实支出
```

### 功能点

* 新增收入
* 编辑收入
* 删除收入
* 查询收入
* 收入分类
* 收入来源账户
* 是否计入本月总预算

### 优先级

P0

---

## 9.4 Android 通知监听模块

### 功能说明

Android 端在用户主动授权后，监听系统通知，识别支付、收入、退款、扣款等通知，并自动生成收入或支出记录。

### 权限要求

需要用户手动开启：

```text
通知访问权限 / Notification Access
```

### 监听对象

可配置监听以下类型 App：

* 微信
* 支付宝
* 银行 App
* 信用卡 App
* 其他支付类 App

### 识别内容

系统应从通知中提取：

* 金额
* 商户
* 时间
* 来源 App
* 支出 / 收入类型
* 通知摘要
* 识别置信度

### 通知分类规则

示例：

```text
包含“付款”“消费”“扣款”“支付成功” → 支出
包含“到账”“收款”“工资”“转入” → 收入
包含“退款”“退回” → 退款
包含“信用卡还款”“本人账户互转” → 内部转账或特殊记录
```

### 安全要求

* 不读取聊天内容。
* 不保存无关通知。
* 不上传完整原始通知内容，除非用户明确允许。
* 优先在本地完成通知解析。
* 仅上传结构化数据：金额、时间、商户、分类、来源等。
* 用户可以随时关闭自动监听。
* 用户可以查看自动识别记录来源。

### 识别结果状态

```text
pending：待确认
confirmed：已确认
ignored：已忽略
duplicate：疑似重复
error：识别失败
```

### 优先级

P0，仅 Android。

---

## 9.5 分类管理模块

### 功能说明

用户可以管理支出和收入分类。

### 默认支出分类

* 餐饮
* 交通
* 购物
* 居住
* 水电网
* 通讯
* 医疗
* 教育
* 娱乐
* 旅游
* 育儿
* 宠物
* 保险
* 订阅服务
* 其他

### 默认收入分类

* 工资
* 奖金
* 副业
* 报销
* 退款
* 投资收益
* 利息
* 其他

### 功能点

* 新增分类
* 编辑分类
* 删除分类
* 设置父级分类
* 设置分类图标
* 设置分类颜色
* 设置是否计入预算

### 优先级

P0

---

## 9.6 自动分类模块

### 功能说明

系统根据商户名称、通知内容、历史记录和规则自动为支出或收入分类。

### 分类规则示例

```text
商户包含“美团” → 餐饮
商户包含“饿了么” → 餐饮
商户包含“滴滴” → 交通
商户包含“加油站” → 交通 / 加油
商户包含“Apple” → 数码 / 订阅
商户包含“Netflix” → 订阅服务
```

### 分类方式

第一阶段：

* 关键词规则
* 商户规则
* 金额规则
* 时间规则

第二阶段：

* 历史习惯预测
* AI 分类建议

### 优先级

P0

---

## 9.7 月度预算模块

### 功能说明

用户可以设置每个月的总预算、计划存钱金额和本月可花预算。

### 核心公式

```text
本月可花预算 = 本月总预算 - 本月计划存钱金额
```

例如：

```text
本月总预算：5000
计划存钱：2000
本月可花预算：3000
```

系统所有消费规划都基于“本月可花预算”，而不是单纯基于收入。

### 字段要求

* 年份
* 月份
* 本月总预算
* 本月计划存钱金额
* 本月可花预算
* 安全结余金额
* 备注

### 功能点

* 设置本月总预算
* 设置本月计划存钱金额
* 自动计算本月可花预算
* 查看已支出金额
* 查看剩余可花金额
* 查看预算使用率
* 查看预计月底结余
* 查看是否能完成存钱目标

### 优先级

P0

---

## 9.8 当前日均可花模块

### 功能说明

系统根据当前剩余预算和本月剩余天数，计算用户接下来每天还能花多少钱。

### 核心公式

```text
当前剩余预算 = 本月可花预算 - 本月已支出

当前日均可花 = 当前剩余预算 ÷ 本月剩余天数
```

### 示例

```text
本月可花预算：3000
当前已支出：1500
当前剩余预算：1500
今天：15号
本月剩余天数：15天

当前日均可花 = 1500 ÷ 15 = 100 元/天
```

### 首页展示

首页需要突出显示：

```text
本月可花预算
本月已花
本月剩余
剩余日均可花
计划存钱
预计月底存钱
预算状态
```

### 优先级

P0

---

## 9.9 买前测算模块

### 功能说明

用户输入想购买的商品和价格后，系统计算这笔消费对本月预算的影响。

### 用户输入

* 商品名称
* 商品价格
* 计划购买日期
* 商品分类
* 是否必要
* 优先级
* 付款方式
* 是否分期

### 核心公式

```text
购买后剩余预算 = 当前剩余预算 - 商品价格

购买后日均可花 = 购买后剩余预算 ÷ 本月剩余天数

日均可花减少金额 = 当前日均可花 - 购买后日均可花
```

### 示例

```text
当前剩余预算：1500
剩余天数：15
当前日均可花：100 元/天

计划购买商品：耳机
价格：450

购买后剩余预算：1050
购买后日均可花：70 元/天
日均可花减少：30 元/天
```

### 系统提示

系统应该显示：

```text
购买这个商品后，本月剩余预算将从 1500 元变为 1050 元。
接下来每天可花金额将从 100 元/天变为 70 元/天。
这笔消费会让你接下来每天少花 30 元。
```

### 判断状态

```text
safe：可以购买
caution：谨慎购买
danger：不建议购买
over_budget：购买后超支
```

### 判断规则

1. 购买后剩余预算大于 0，且购买后日均可花高于用户最低日常开销，状态为 safe。
2. 购买后剩余预算大于 0，但购买后日均可花低于最近 7 天平均日支出，状态为 caution。
3. 购买后剩余预算大于 0，但影响计划存钱目标，状态为 danger。
4. 购买后剩余预算小于 0，状态为 over_budget。

### 优先级

P0

---

## 9.10 AI 规划模块

### 功能说明

AI 根据用户预算、已支出、历史支出、剩余天数和计划购买，生成消费建议。

### AI 能力

1. 预算状态分析

   * 本月预算是否健康
   * 当前消费速度是否过快
   * 是否会影响存钱目标

2. 买前建议

   * 是否可以买
   * 买完后每天还能花多少钱
   * 是否建议推迟购买
   * 是否建议分期
   * 是否建议降低购买价格

3. 节省建议

   * 哪些分类超支
   * 哪些消费可以减少
   * 接下来每天建议控制在多少钱以内

4. 月度总结

   * 本月总支出
   * 本月收入
   * 本月实际存钱
   * 超支分类
   * 节省效果
   * 下月预算建议

### AI 输出示例

```text
你本月可花预算为 3000 元，目前已花 1500 元，还剩 1500 元。
按照当前进度，接下来每天可以花 100 元。

如果购买 450 元的耳机，剩余预算将变为 1050 元，
接下来每天只能花 70 元。

你最近 7 天平均每天支出 92 元，因此购买后预算会偏紧。
建议本月推迟购买，或者将餐饮和娱乐支出每天减少 22 元。
```

### 优先级

P0

---

## 9.11 账单导入模块

### 功能说明

用户可以导入微信、支付宝、银行、信用卡等平台导出的账单文件。

### 支持格式

* CSV
* Excel
* PDF，后期支持
* 图片，后期 OCR 支持

### 功能点

* 上传账单文件
* 自动识别账单来源
* 字段映射
* 数据预览
* 重复检测
* 批量导入
* 导入失败提示
* 导入记录查看

### 优先级

P1

---

## 9.12 OCR 识别模块

### 功能说明

用户可以拍摄小票、发票、收据，系统通过 OCR 自动识别支出信息。

### 可识别内容

* 金额
* 日期
* 商户
* 商品名称
* 发票号码
* 税额
* 支付方式

### 优先级

P1

---

## 9.13 计划购买模块

### 功能说明

用户可以添加未来想购买的商品，系统将其纳入预算预测。

### 字段要求

* 商品名称
* 总价
* 计划购买日期
* 分类
* 优先级
* 是否必须购买
* 付款方式
* 是否分期
* 分期期数
* 每期金额
* 首付金额
* 状态

### 状态

```text
planned：计划中
approved：决定购买
purchased：已购买
cancelled：已取消
postponed：已推迟
```

### 分期处理

如果用户选择分期付款，则本月预算只计算本月应付款。

示例：

```text
商品总价：6000
分期：12个月
每月还款：500

本月预算影响：500
未来 11 个月每月预算影响：500
```

### 优先级

P1

---

## 9.14 固定支出模块

### 功能说明

用户可以设置每月固定支出，系统自动纳入预算预测。

### 固定支出示例

* 房租
* 房贷
* 车贷
* 水电费
* 燃气费
* 手机费
* 网络费
* 保险
* 订阅服务
* 学费
* 托管费

### 字段要求

* 支出名称
* 金额
* 分类
* 扣款日期
* 频率
* 是否自动生成支出记录
* 是否启用

### 优先级

P1

---

## 9.15 统计报表模块

### 功能说明

为用户提供月度、年度、分类、账户维度的统计分析。

### 统计维度

* 按月统计
* 按年统计
* 按分类统计
* 按账户统计
* 按支付方式统计
* 按商户统计
* 按人员统计，团队版
* 按项目统计，团队版

### 图表类型

* 月度收支柱状图
* 分类支出饼图
* 支出趋势折线图
* 预算使用进度条
* 日均可花变化趋势
* 计划存钱完成率

### 优先级

P1

---

## 9.16 提醒模块

### 功能说明

系统根据预算状态向用户发送提醒。

### 提醒类型

* 本月预算已使用 80%
* 某分类预算已超支
* 今日支出超过建议日均
* 买前测算结果为风险
* 固定支出即将扣款
* 本月预计无法完成存钱目标
* 本月预计亏钱
* 发现疑似重复账单
* 发现异常大额支出

### 优先级

P1

---

## 9.17 家庭 / 团队账本模块

### 功能说明

支持多人共同管理一个账本。

### 使用场景

* 家庭账本
* 情侣账本
* 公司项目账本
* 团队报销账本

### 功能点

* 创建共享账本
* 邀请成员
* 设置成员权限
* 成员支出统计
* 成员收入统计
* 项目支出统计
* 报销状态管理

### 权限角色

```text
owner：账本拥有者
admin：管理员
member：普通成员
viewer：只读成员
```

### 优先级

P2

---

## 10. 首页需求

首页是用户最核心的页面，应突出“本月还能怎么花”。

### 10.1 首页核心指标

首页展示：

```text
本月可花预算
本月已支出
本月剩余预算
剩余日均可花
计划存钱金额
预计月底存钱
预算状态
```

### 10.2 首页状态

状态分为：

```text
正常：预算健康
偏紧：日均可花低于最近平均支出
危险：预计影响存钱目标
超支：当前预算已为负数
```

### 10.3 首页快捷操作

* 新增支出
* 新增收入
* 买前测算
* 查看明细
* 查看统计
* 设置预算

---

## 11. 本地数据库设计

## 11.1 本地数据通用字段

所有需要同步的本地表建议包含以下字段：

```sql
id TEXT PRIMARY KEY,
server_id TEXT,
user_id TEXT,
sync_status TEXT,
created_at DATETIME,
updated_at DATETIME,
deleted_at DATETIME,
version INTEGER DEFAULT 1
```

### sync_status 枚举

```text
pending_create：待上传新增
pending_update：待上传修改
pending_delete：待上传删除
synced：已同步
conflict：同步冲突
failed：同步失败
```

---

## 11.2 支出表 expense

```sql
CREATE TABLE expense (
    id TEXT PRIMARY KEY,
    server_id TEXT,
    user_id TEXT NOT NULL,

    amount DECIMAL(12,2) NOT NULL,
    currency VARCHAR(10) DEFAULT 'CNY',
    expense_time DATETIME NOT NULL,

    category_id TEXT,
    account_id TEXT,
    merchant VARCHAR(255),
    payment_method VARCHAR(50),

    source_type VARCHAR(50),
    source_app VARCHAR(100),
    raw_summary TEXT,
    confidence DECIMAL(5,2),

    status VARCHAR(50) DEFAULT 'confirmed',
    is_budgeted BOOLEAN DEFAULT TRUE,
    is_reimbursable BOOLEAN DEFAULT FALSE,
    reimbursement_status VARCHAR(50),

    dedup_hash VARCHAR(128),
    remark TEXT,

    sync_status TEXT DEFAULT 'pending_create',
    version INTEGER DEFAULT 1,
    created_at DATETIME,
    updated_at DATETIME,
    deleted_at DATETIME
);
```

---

## 11.3 收入表 income

```sql
CREATE TABLE income (
    id TEXT PRIMARY KEY,
    server_id TEXT,
    user_id TEXT NOT NULL,

    amount DECIMAL(12,2) NOT NULL,
    currency VARCHAR(10) DEFAULT 'CNY',
    income_time DATETIME NOT NULL,

    category_id TEXT,
    account_id TEXT,
    source_type VARCHAR(50),
    source_app VARCHAR(100),
    payer VARCHAR(255),

    status VARCHAR(50) DEFAULT 'confirmed',
    is_budget_income BOOLEAN DEFAULT TRUE,

    dedup_hash VARCHAR(128),
    remark TEXT,

    sync_status TEXT DEFAULT 'pending_create',
    version INTEGER DEFAULT 1,
    created_at DATETIME,
    updated_at DATETIME,
    deleted_at DATETIME
);
```

---

## 11.4 分类表 category

```sql
CREATE TABLE category (
    id TEXT PRIMARY KEY,
    server_id TEXT,
    user_id TEXT,

    name VARCHAR(100) NOT NULL,
    type VARCHAR(50) NOT NULL,
    parent_id TEXT,
    icon VARCHAR(100),
    color VARCHAR(50),
    is_system BOOLEAN DEFAULT FALSE,
    is_budgeted BOOLEAN DEFAULT TRUE,

    sync_status TEXT DEFAULT 'pending_create',
    version INTEGER DEFAULT 1,
    created_at DATETIME,
    updated_at DATETIME,
    deleted_at DATETIME
);
```

---

## 11.5 账户表 account

```sql
CREATE TABLE account (
    id TEXT PRIMARY KEY,
    server_id TEXT,
    user_id TEXT NOT NULL,

    name VARCHAR(100) NOT NULL,
    type VARCHAR(50),
    institution VARCHAR(100),
    balance DECIMAL(12,2),
    currency VARCHAR(10) DEFAULT 'CNY',
    enabled BOOLEAN DEFAULT TRUE,

    sync_status TEXT DEFAULT 'pending_create',
    version INTEGER DEFAULT 1,
    created_at DATETIME,
    updated_at DATETIME,
    deleted_at DATETIME
);
```

---

## 11.6 月度预算表 monthly_budget

```sql
CREATE TABLE monthly_budget (
    id TEXT PRIMARY KEY,
    server_id TEXT,
    user_id TEXT NOT NULL,

    year INT NOT NULL,
    month INT NOT NULL,

    total_budget DECIMAL(12,2) NOT NULL,
    saving_target DECIMAL(12,2) DEFAULT 0,
    spending_budget DECIMAL(12,2) NOT NULL,
    safety_balance DECIMAL(12,2) DEFAULT 0,
    remark TEXT,

    sync_status TEXT DEFAULT 'pending_create',
    version INTEGER DEFAULT 1,
    created_at DATETIME,
    updated_at DATETIME,
    deleted_at DATETIME
);
```

说明：

```text
spending_budget = total_budget - saving_target
```

---

## 11.7 计划购买表 planned_purchase

```sql
CREATE TABLE planned_purchase (
    id TEXT PRIMARY KEY,
    server_id TEXT,
    user_id TEXT NOT NULL,

    name VARCHAR(255) NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    planned_date DATE,
    category_id TEXT,

    priority VARCHAR(50),
    necessity_level VARCHAR(50),
    payment_type VARCHAR(50),

    installment_months INT DEFAULT 1,
    monthly_payment DECIMAL(12,2) DEFAULT 0,
    down_payment DECIMAL(12,2) DEFAULT 0,

    status VARCHAR(50) DEFAULT 'planned',
    remark TEXT,

    sync_status TEXT DEFAULT 'pending_create',
    version INTEGER DEFAULT 1,
    created_at DATETIME,
    updated_at DATETIME,
    deleted_at DATETIME
);
```

---

## 11.8 固定支出表 recurring_expense

```sql
CREATE TABLE recurring_expense (
    id TEXT PRIMARY KEY,
    server_id TEXT,
    user_id TEXT NOT NULL,

    name VARCHAR(100) NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    category_id TEXT,
    account_id TEXT,
    due_day INT,
    frequency VARCHAR(50) DEFAULT 'monthly',
    auto_create BOOLEAN DEFAULT FALSE,
    enabled BOOLEAN DEFAULT TRUE,

    sync_status TEXT DEFAULT 'pending_create',
    version INTEGER DEFAULT 1,
    created_at DATETIME,
    updated_at DATETIME,
    deleted_at DATETIME
);
```

---

## 11.9 自动分类规则表 category_rule

```sql
CREATE TABLE category_rule (
    id TEXT PRIMARY KEY,
    server_id TEXT,
    user_id TEXT,

    keyword VARCHAR(255) NOT NULL,
    match_field VARCHAR(50),
    category_id TEXT NOT NULL,
    source_app VARCHAR(100),
    priority INT DEFAULT 0,
    enabled BOOLEAN DEFAULT TRUE,

    sync_status TEXT DEFAULT 'pending_create',
    version INTEGER DEFAULT 1,
    created_at DATETIME,
    updated_at DATETIME,
    deleted_at DATETIME
);
```

---

## 12. 后端 API 草案

## 12.1 用户接口

```text
POST   /api/auth/register
POST   /api/auth/login
POST   /api/auth/logout
GET    /api/user/profile
PUT    /api/user/profile
DELETE /api/user/account
```

---

## 12.2 支出接口

```text
GET    /api/expenses
POST   /api/expenses
GET    /api/expenses/{id}
PUT    /api/expenses/{id}
DELETE /api/expenses/{id}
POST   /api/expenses/import
POST   /api/expenses/notification
```

---

## 12.3 收入接口

```text
GET    /api/incomes
POST   /api/incomes
GET    /api/incomes/{id}
PUT    /api/incomes/{id}
DELETE /api/incomes/{id}
```

---

## 12.4 预算接口

```text
GET    /api/budget/monthly
POST   /api/budget/monthly
PUT    /api/budget/monthly/{id}
GET    /api/budget/summary
GET    /api/budget/daily-available
```

---

## 12.5 买前测算接口

```text
POST   /api/planning/purchase-impact
GET    /api/planned-purchases
POST   /api/planned-purchases
PUT    /api/planned-purchases/{id}
DELETE /api/planned-purchases/{id}
```

### 请求示例

```json
{
  "name": "耳机",
  "amount": 450,
  "planned_date": "2026-06-15"
}
```

### 返回示例

```json
{
  "month": "2026-06",
  "spending_budget": 3000,
  "spent_so_far": 1500,
  "current_remaining_budget": 1500,
  "remaining_days": 15,
  "current_daily_available": 100,
  "purchase_amount": 450,
  "remaining_after_purchase": 1050,
  "daily_available_after_purchase": 70,
  "daily_available_reduction": 30,
  "status": "caution",
  "message": "购买后接下来每天可花金额将从 100 元下降到 70 元。"
}
```

---

## 12.6 同步接口

```text
POST   /api/sync/push
GET    /api/sync/pull
POST   /api/sync/resolve-conflict
```

### push 请求示例

```json
{
  "device_id": "device_001",
  "last_sync_time": "2026-06-15T10:00:00",
  "changes": {
    "expenses": [],
    "incomes": [],
    "budgets": [],
    "categories": [],
    "accounts": []
  }
}
```

### pull 返回示例

```json
{
  "server_time": "2026-06-15T10:05:00",
  "changes": {
    "expenses": [],
    "incomes": [],
    "budgets": [],
    "categories": [],
    "accounts": []
  }
}
```

---

## 12.7 AI 规划接口

```text
POST   /api/ai/planning-advice
POST   /api/ai/monthly-summary
POST   /api/ai/saving-advice
POST   /api/ai/purchase-advice
```

---

## 13. 去重规则

自动记账、账单导入和手动录入可能产生重复数据，因此必须设计去重逻辑。

### 13.1 去重字段

建议使用以下字段生成去重指纹：

```text
金额
交易时间
商户名称
支付来源
收入/支出方向
账户
```

### 13.2 时间容错

通知识别和账单导入的时间可能不完全一致，需要允许时间误差。

建议：

```text
同一金额
同一商户或相似商户
同一支付来源
时间相差不超过 5 分钟
则判断为疑似重复
```

### 13.3 重复状态

```text
normal：正常
possible_duplicate：疑似重复
duplicate：确认重复
ignored：已忽略
```

---

## 14. 同步设计

### 14.1 同步原则

* 本地数据优先写入 SQLite。
* 有网络时异步同步到服务器。
* 服务端返回 server_id 和 version。
* 删除使用软删除，不直接物理删除。
* 冲突时保留本地版本和服务端版本，必要时提示用户选择。

### 14.2 同步状态

```text
pending_create：本地新增，待上传
pending_update：本地修改，待上传
pending_delete：本地删除，待上传
synced：已同步
conflict：同步冲突
failed：同步失败
```

### 14.3 冲突处理

默认规则：

```text
同一条数据本地和服务器都被修改时，以 updated_at 较新的版本为准。
金额、时间、分类等关键字段冲突时，标记为 conflict。
用户可以在冲突列表中手动确认。
```

---

## 15. 权限与隐私需求

### 15.1 用户授权

所有敏感权限必须由用户主动授权，包括：

* 通知访问权限
* 相机权限
* 文件读取权限
* 相册权限
* 邮箱授权，后期支持

### 15.2 隐私原则

系统必须遵守以下原则：

1. 最小化收集数据。
2. 不读取无关通知。
3. 不读取聊天内容。
4. 不上传完整原始通知内容，除非用户明确授权。
5. 只保存记账所需的结构化数据。
6. 用户可以关闭自动识别。
7. 用户可以删除单条记录。
8. 用户可以导出全部数据。
9. 用户可以注销账户并删除数据。
10. 服务端必须使用 HTTPS。
11. 敏感字段需要加密存储。
12. 后台管理员不能随意查看用户完整明细。

---

## 16. 非功能性需求

### 16.1 性能要求

* 首页数据加载时间小于 2 秒。
* 本地新增支出保存时间小于 1 秒。
* 通知识别生成记录时间小于 3 秒。
* 买前测算响应时间小于 1 秒。
* 月度统计查询时间小于 3 秒。
* 支持单用户至少 10 万条交易记录。

### 16.2 稳定性要求

* App 崩溃率低于 1%。
* 通知监听服务异常后应自动恢复或提醒用户。
* 导入账单失败时不得产生脏数据。
* 网络异常时支持本地缓存，恢复网络后自动同步。
* 数据同步失败时应保留本地数据，不得丢失。

### 16.3 安全要求

* 登录使用 token 鉴权。
* 密码不可明文存储。
* 接口必须校验用户权限。
* 用户只能访问自己的账本数据。
* 团队账本必须校验成员角色。
* 服务端日志不得记录完整敏感交易内容。
* 本地敏感数据可考虑加密存储。

### 16.4 兼容性要求

Android：

* 支持 Android 10 及以上。
* 通知监听服务需要适配主流国产系统。
* 需要处理后台保活和权限被系统关闭的问题。

iOS：

* 支持 iOS 15 及以上。
* 不依赖第三方通知监听。

---

## 17. MVP 第一版范围

第一版建议采用：

```text
Flutter + Drift/SQLite + Android Kotlin 通知监听 + 本地预算计算 + Django 基础同步接口
```

### P0 功能

1. 用户注册登录
2. 手动新增支出
3. 手动新增收入
4. 支出 / 收入列表
5. 分类管理
6. Android 通知监听识别
7. 自动分类规则
8. 本地 SQLite 存储
9. 月度预算设置
10. 计划存钱设置
11. 本月可花预算计算
12. 当前日均可花计算
13. 买前测算
14. AI 简单消费建议
15. 月度基础统计
16. 基础云同步

---

## 18. 第二版功能范围

### P1 功能

1. 账单导入
2. OCR 识别
3. 固定支出管理
4. 计划购买管理
5. 分类预算
6. 预算提醒
7. 月度总结
8. 更完整的 AI 规划建议
9. 数据导出
10. 多设备同步增强
11. 同步冲突处理页面

---

## 19. 第三版功能范围

### P2 功能

1. 家庭账本
2. 团队账本
3. 项目支出统计
4. 报销管理
5. 邮箱账单识别
6. 银行开放接口，视地区和合规条件决定
7. AI 自动预算优化
8. 异常消费检测
9. Web 管理后台
10. 企业版本

---

## 20. 验收标准

### 20.1 自动记账验收

* Android 用户开启通知访问权限后，支付通知可以被识别。
* 系统可以提取金额、来源、时间和商户。
* 支出通知不会被识别为收入。
* 收入通知不会被识别为支出。
* 重复通知不会重复入账。
* 用户可以关闭自动识别。

### 20.2 本地存储验收

* 无网络状态下可以新增支出。
* 无网络状态下可以新增收入。
* 无网络状态下可以买前测算。
* 无网络状态下首页预算正常更新。
* 恢复网络后数据可以同步到服务器。

### 20.3 预算验收

* 用户设置总预算和存钱目标后，系统能正确计算本月可花预算。
* 系统能正确计算当前剩余预算。
* 系统能正确计算剩余日均可花。
* 支出新增后，首页预算数据实时更新。

### 20.4 买前测算验收

给定：

```text
本月可花预算：3000
当前已支出：1500
剩余天数：15
计划购买金额：450
```

系统必须返回：

```text
当前剩余预算：1500
当前日均可花：100
购买后剩余预算：1050
购买后日均可花：70
日均减少：30
```

### 20.5 AI 建议验收

AI 至少能根据以下信息生成建议：

* 本月预算
* 当前已支出
* 剩余天数
* 当前日均可花
* 计划购买金额
* 买后日均可花
* 最近 7 天平均支出
* 存钱目标是否受影响

---

## 21. 风险说明

### 21.1 权限风险

Android 通知监听需要用户主动授权，部分手机系统可能会限制后台服务。

### 21.2 iOS 限制

iOS 无法实现读取其他 App 支付通知，因此 iOS 端不能承诺自动监听微信、支付宝、银行 App 通知。

### 21.3 识别准确率风险

不同支付 App 和银行 App 的通知格式不同，通知文案可能变化，可能导致识别错误。

### 21.4 同步风险

本地优先架构需要处理多设备同步、版本冲突、重复上传和离线删除等问题。

### 21.5 合规风险

支出、收入、通知内容属于敏感数据，必须重视用户授权、隐私说明、数据加密、数据删除和权限控制。

---

## 22. 推荐项目目录结构

### 22.1 Flutter 端

```text
lib/
├── app/
│   ├── app.dart
│   └── router.dart
│
├── core/
│   ├── database/
│   ├── network/
│   ├── sync/
│   ├── utils/
│   └── constants/
│
├── features/
│   ├── auth/
│   ├── expense/
│   ├── income/
│   ├── budget/
│   ├── planning/
│   ├── statistics/
│   ├── category/
│   ├── account/
│   └── notification_listener/
│
├── shared/
│   ├── widgets/
│   ├── models/
│   └── theme/
│
└── main.dart
```

---

### 22.2 Android 原生模块

```text
android/app/src/main/kotlin/
└── notification/
    ├── ExpenseNotificationListenerService.kt
    ├── NotificationParser.kt
    ├── NotificationEventChannel.kt
    └── NotificationPermissionHelper.kt
```

---

### 22.3 Django 后端

```text
backend/
├── apps/
│   ├── users/
│   ├── expenses/
│   ├── incomes/
│   ├── budgets/
│   ├── planning/
│   ├── categories/
│   ├── accounts/
│   ├── sync/
│   ├── ai/
│   └── statistics/
│
├── config/
├── requirements.txt
├── manage.py
└── Dockerfile
```

---

## 23. 产品一句话描述

本 App 是一款自动记账与 AI 预算规划工具。用户正常消费后，系统自动识别收入和支出，并实时计算本月剩余预算、剩余日均可花金额和存钱目标完成情况。用户在购买前可以输入商品价格，系统会告诉用户买完后每天还能花多少钱，以及是否会导致预算紧张或影响存钱计划。

---

## 24. 最终推荐架构结论

本项目第一版推荐架构为：

```text
Flutter + Drift/SQLite + Android Kotlin 通知监听 + Django REST Framework + PostgreSQL + AI 规划服务
```

第一阶段重点不是做很多复杂图表，而是跑通核心闭环：

```text
自动识别一笔支出
        ↓
自动写入本地账本
        ↓
首页预算立即变化
        ↓
显示新的剩余日均可花
        ↓
用户输入想买的东西
        ↓
系统计算买后每天还能花多少钱
        ↓
AI 给出是否建议购买
```

这个闭环跑通后，产品就具备核心差异化。
