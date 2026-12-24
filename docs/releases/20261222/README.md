# 2026-12-22 微信支付

接入Web微信扫码、小程序JSAPI原生支付及管台配置。商户签名、微信公钥验签、API v3回调解密、服务端支付核验和权益幂等到账均使用既有订单体系；待确认订单由Beat/Worker周期查单补偿。

新增迁移 `r7bc630ea21`，增量文件：[update_20261222_wechat_pay_mysql.sql](../../sql/update_20261222_wechat_pay_mysql.sql)。运行 `alembic upgrade head` 或执行增量SQL，二选一；保留现有用户、订单及套餐。

配置需要合并本次 `.env.example` 中 `WECHAT_PAY_` 参数。密钥不在提交中；云端必须单独安装支付文件，使用容器内路径，不能直接使用Mac本机绝对路径。生产显式设置 `MOCK_PAYMENT_ENABLED=false`。可选Compose只读挂载文件为 `docker-compose.wechat-pay.yml`。

商户号和AppID需在微信平台完成关联；初始草稿保持关闭。完成绑定、参数就绪、正式回调可达并更新API/Worker/Beat及三个前端后，再从管台开启真实支付。详见 [接入及验证说明](../../wechat-pay.md)。本次未自动部署主网或执行真实扣款。
