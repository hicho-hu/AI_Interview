# 微信体验版连接排查

2026-12-25使用项目已配置的AppID `wxcf56b54618a7bd96`，通过微信 `getDomainInfo` 接口只读查询：`requestdomain`、`wsrequestdomain`、`uploaddomain`、`downloaddomain` 均为空。主网 `/api/v1/auth/methods` 返回HTTP 200及业务成功响应；TLS 1.2及证书主机名校验通过。

在微信公众平台对应小程序的「开发管理 → 开发设置 → 服务器域名」中保存：

| 配置项 | 域名 |
| --- | --- |
| request合法域名 | `https://ai-ms.me`；当前OSS上传使用 `https://ai-interview-storage.oss-cn-hangzhou.aliyuncs.com`，也需加入 |
| socket合法域名 | `wss://ai-ms.me` |
| uploadFile合法域名 | `https://ai-ms.me`、实际OSS上传域名 |
| downloadFile合法域名 | `https://ai-ms.me`、`https://ai-interview-storage.oss-cn-hangzhou.aliyuncs.com` |

填写域名部分，不附加 `/api` 或 `/api/v1`。OSS域名以主网实际签名URL为准。内嵌简历导入页另外使用Web业务域名配置。

项目的体验版、正式版API及Web地址已恢复为 `https://ai-ms.me`。配置层会去除误填的 `/api/`、`/api/v1/`，再由请求层统一追加一次 `/api/v1`。体验版不会读取开发版保存的局域网覆盖地址；域名校验和证书错误也有对应提示。

保存微信后台配置后，重新上传当前代码并设为体验版，关闭旧体验版后重新进入。HTTP 404与网络域名校验失败是不同故障，不能通过重复添加API前缀解决域名授权问题。

参考：[微信网络说明](https://developers.weixin.qq.com/miniprogram/dev/framework/ability/network.html)、[域名查询接口](https://developers.weixin.qq.com/apiExplorer?apiName=getDomainInfo&plat=miniprogram)。查询凭证不写入此文档或客户端代码。
