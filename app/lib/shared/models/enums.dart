/// 预算状态
enum BudgetStatus {
  healthy,    // 正常：预算健康
  tight,      // 偏紧：日均可花低于最近平均支出
  danger,     // 危险：预计影响存钱目标
  overBudget, // 超支：当前预算已为负数
}

/// 购买影响状态
enum PurchaseImpactStatus {
  safe,        // 可以购买
  caution,     // 谨慎购买
  danger,      // 不建议购买
  overBudget,  // 购买后超支
}

/// 同步状态
enum SyncStatus {
  pendingCreate, // 待上传新增
  pendingUpdate, // 待上传修改
  pendingDelete, // 待上传删除
  synced,        // 已同步
  conflict,      // 同步冲突
  failed,        // 同步失败
}

/// 支出来源类型
enum ExpenseSourceType {
  manual,        // 手动录入
  notification,  // 通知识别
  import_,       // 账单导入
  ocr,           // 图片识别
  email,         // 邮箱账单
  api,           // 银行或第三方接口
}

/// 支出记录状态
enum ExpenseStatus {
  pending,     // 待确认
  confirmed,   // 已确认
  ignored,     // 已忽略
  duplicate,   // 疑似重复
}

/// 报销状态
enum ReimbursementStatus {
  none,         // 不可报销
  submitted,    // 已提交
  approved,     // 已批准
  reimbursed,   // 已报销
  rejected,     // 已拒绝
}

/// 收入来源类型
enum IncomeSourceType {
  manual,        // 手动录入
  notification,  // 通知识别
  import_,       // 账单导入
  api,           // 第三方接口
}

/// 收入类型（业务分类）
enum IncomeCategory {
  salary,       // 工资
  bonus,        // 奖金
  sideJob,      // 副业收入
  reimbursement, // 报销到账
  refund,        // 退款
  transfer,      // 转账收入
  interest,      // 利息收入
  other,         // 其他收入
}

/// 去重状态
enum DedupStatus {
  normal,            // 正常
  possibleDuplicate, // 疑似重复
  duplicate,         // 确认重复
  ignored,           // 已忽略
}

/// 计划购买状态
enum PlannedPurchaseStatus {
  planned,    // 计划中
  approved,   // 决定购买
  purchased,  // 已购买
  cancelled,  // 已取消
  postponed,  // 已推迟
}

/// 计划购买优先级
enum PurchasePriority {
  high,    // 高
  medium,  // 中
  low,     // 低
}

/// 必要性等级
enum NecessityLevel {
  must,      // 必须
  needed,    // 需要
  optional,  // 可选
  luxury,    // 奢侈
}

/// 付款方式
enum PaymentType {
  full,         // 全款
  installment,  // 分期
}

/// 固定支出发送频率
enum RecurringFrequency {
  daily,
  weekly,
  monthly,
  quarterly,
  yearly,
}

/// 账户类型
enum AccountType {
  wechat,      // 微信
  alipay,      // 支付宝
  bankCard,    // 银行卡
  creditCard,  // 信用卡
  cash,        // 现金
  other,       // 其他
}

/// 分类类型
enum CategoryType {
  expense, // 支出
  income,  // 收入
}

/// 账本成员角色
enum LedgerRole {
  owner,   // 账本拥有者
  admin,   // 管理员
  member,  // 普通成员
  viewer,  // 只读成员
}
