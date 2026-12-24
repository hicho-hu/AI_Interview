# 微信支付接入与开通

普通商户 API v3 模式：Web 使用 Native 扫码，小程序使用 JSAPI 下单和 `wx.requestPayment`。套餐金额及权益来自订单创建时的服务端商品快照，不使用客户端传入的金额。没有自动续费。

## 开发联调金额

用户所称的test环境对应后端 `ENVIRONMENT=development`，不改环境名。微信支付渠道开启后，该环境的新订单净支付金额固定为1分（0.01元），商品标价及套餐权益不变；向微信下单、查单和回调核对均使用该实际金额。订单商品快照保留原价，并记录 `wechat_price_policy=WECHAT_DEVELOPMENT_ONE_CENT`；订单、购买账本和佣金计算使用实际收款金额，避免把标价计为收入。

`ENVIRONMENT=production` 和自动化测试所用的 `test` 环境不采用该联调价，按订单原价支付。规则由服务端控制，客户端不能通过金额或环境参数选择1分价格。生产环境拒绝支付或确认开发联调订单，应重新创建正式订单；开发与生产继续使用各自数据库。

已经向微信发起的原价订单不会被改写金额，也不会以相同商户订单号重新提交1分价格。开发联调时遇到此类订单，先查询确认状态，未支付的关闭后重新下单。尚未发起微信支付的开发待支付订单，可在发起时应用1分规则。

商户与AppID已完成绑定后，可运行 `python -m scripts.setup_wechat_pay --enable-development` 开启本地开发联调；命令拒绝在production环境执行。管台仍可管理渠道开关，但不能调整该固定价格规则。Compose须传入正确的 `ENVIRONMENT`，服务配置不再硬编码development；生产部署显式设置 `ENVIRONMENT=production`。

本次金额规则不新增表或字段，不需要新的DDL，仍沿用微信支付迁移 `r7bc630ea21`。

本次商户号为 `1012967665`，小程序 AppID 为 `wxcf56b54618a7bd96`。二者尚未绑定时只保存关闭状态的配置；本地密钥检查通过或只读查单成功均不代表微信已确认绑定。

## 微信平台准备

1. 商户平台由超级管理员发起 AppID 关联，并确认 Native、JSAPI/小程序支付产品权限；小程序管理员到公众平台确认商户授权。具体入口以微信后台当前显示为准。
2. 商户 API 证书的序列号及 `apiclient_key.pem` 配套使用。`apiclient_cert.pem` 是证书，不是签名私钥。微信支付公钥及 `PUB_KEY_ID_...` 来自商户平台。
3. API v3 密钥为独立的32字节商户密钥，不是小程序 AppSecret。小程序 AppSecret 只用于兑换所属AppID的微信身份。小程序项目、登录配置和支付AppID应一致。
4. 小程序 request 合法域名配置 `https://ai-ms.me`。回调使用 `https://ai-ms.me/api/v1/billing/wechat/notify`，须可由公网直接访问，不能要求登录、跳转或改写请求正文。

## 私有环境配置

```dotenv
WECHAT_APP_ID=wxcf56b54618a7bd96
WECHAT_APP_SECRET=<小程序AppSecret>
WECHAT_PAY_MCH_ID=1012967665
WECHAT_PAY_APP_ID=wxcf56b54618a7bd96
WECHAT_PAY_APP_SECRET=<同一小程序AppSecret>
WECHAT_PAY_MERCHANT_SERIAL=<商户API证书序列号>
WECHAT_PAY_PRIVATE_KEY_PATH=/run/secrets/wechat-pay/apiclient_key.pem
WECHAT_PAY_API_V3_KEY=<32字节API-v3密钥>
WECHAT_PAY_PUBLIC_KEY_ID=<PUB_KEY_ID开头的微信支付公钥ID>
WECHAT_PAY_PUBLIC_KEY_PATH=/run/secrets/wechat-pay/pub_key.pem
WECHAT_PAY_NOTIFY_URL=https://ai-ms.me/api/v1/billing/wechat/notify
MOCK_PAYMENT_ENABLED=false
```

实际密钥只写本机0600私有环境文件或部署系统Secret，不上传Git。开发环境已保存用户提供的参数，使用本机证书绝对路径；这些路径在云端容器中不可用。主网需要单独安装对应文件，再配置容器内路径。

Docker部署可将私钥及公钥放入专用目录，以只读方式挂载。仓库提供可选 `docker-compose.wechat-pay.yml` 叠加文件，设置 `WECHAT_PAY_CERT_DIR` 为服务器上包含 `apiclient_key.pem`、`pub_key.pem` 的目录，然后与**实际部署的Compose文件**组合；不替换已有生产数据库、Redis、业务加密密钥或其他配置。该叠加文件只向API和Worker挂载文件，普通开发启动无需使用。

数据库迁移：`alembic upgrade head`，本次版本 `r7bc630ea21`，前置版本 `q6fa829ce15`。手工方式可执行 [微信支付增量SQL](sql/update_20261222_wechat_pay_mysql.sql)，与Alembic二选一。已有库不执行全量建表SQL。已有支付记录时迁移拒绝直接降级删除。

运行 `python -m scripts.setup_wechat_pay` 可在没有正式微信配置时初始化关闭状态的草稿，已有配置不覆盖。随后在管台「支付渠道」维护商户号、AppID、回调地址、场景、绑定完成声明和开关。密钥引用固定使用 `env://wechat-pay`；后台不输入、回显私钥或API v3密钥。只有参数完整、绑定声明完成的正式配置可以开启。

API、Worker、Beat均需更新；启动Worker与Beat后，每分钟最多主动核对10笔待确认支付，用于回调丢失时补偿到账。生产环境应显式关闭模拟支付，即使真实渠道暂时关闭也不发放模拟购买权益。真实微信渠道开启时，产品接口和模拟支付接口自动关闭模拟购买入口。

## 支付与确认

- `POST /billing/orders/{id}/wechat-pay`：登录且为订单owner；body为 `{"method":"NATIVE"}` 或 `{"method":"JSAPI","code":"本次wx.login返回值"}`，要求幂等键。小程序还核对微信身份已关联当前UID，不能代用其他人的openid。
- `POST /billing/orders/{id}/wechat-pay/query`：向微信主动查单，验签并核对商户、AppID、订单号、金额与币种后才确认到账。
- `POST /billing/orders/{id}/wechat-pay/close`：先查单、调用微信关单，再以微信签名查单结果确认关闭。超时不当作关闭；已付款订单不可被本地按钮取消。
- `POST /billing/wechat/notify`：公开回调，校验微信公钥ID、签名和时间戳，再解密API v3资源，校验完整业务字段，事务提交后返回204。

下单请求在外部调用前持久化。同一订单固定商户、AppID、方式、金额和商户订单号，网络超时、不同HTTP重试键均复用原交易。重复回调、前端轮询和后台补偿并发执行，只发放一次类型面试额度、VIP及推广权益。新手套餐发起时核对首单资格，并阻止与其他订单并行支付，以保护首单资格；付款已被微信确认后不会因回调延迟超出注册窗口而拒绝到账。

微信支付结果不由 `wx.requestPayment` 的客户端success决定；小程序成功提示和Web成功页等待服务端确认。支付到期不直接当作支付失败；先查询微信，成功则补发，确认未支付并关闭后才允许新订单。存在未确认微信支付时，需要先确认或关闭交易，再注销账号；注销清除加密付款人openid，保留财务核对所需的订单事实。

一笔订单的支付方式固定；跨Web与小程序续付不转换交易类型，可以查询或关闭原订单后重新选择。此版本未实现H5、公众号OAuth、真实自动退款、退款回调或自动拉取对账账单。模拟退款不会作用于微信真实订单；真实退款应人工核对并在微信商户平台处理，同时在系统管理对应权益，不应将微信 `REFUND` 查单状态直接视为已完成全额退款。

## 验证

`python -m scripts.verify_wechat_pay` 只检查本地参数和密钥文件。加 `--remote` 使用随机订单号进行只读查单，在已验签的“订单不存在”响应下确认商户请求签名、微信响应验签及网络连通；不创建订单、不扣款，也不证明AppID绑定或API v3密钥与微信平台设置一致。API v3通知解密需在真实支付联调中最终验证。

官方依据：[Native下单](https://pay.wechatpay.cn/doc/v3/merchant/4012791877)、[小程序下单](https://pay.wechatpay.cn/doc/v3/merchant/4012791897)、[接入及绑定易错点](https://pay.wechatpay.cn/doc/v3/merchant/4054257695)。
