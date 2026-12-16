# 2026-12-16 文本模型配置

文本大模型改为 `qwen3.8-flash`，适用于岗位与简历分析、面试问题、追问、复盘报告和题目讲解。适配器显式传入 `enable_thinking=false`，沿用结构化输出校验及原有重试机制。

本机 `.env`、`.env.dev`、`.env.prod` 中仅修改模型配置：

```dotenv
PROVIDER_MODEL=qwen3.8-flash
```

语音识别和语音合成使用各自的模型配置。本次无数据库结构或数据迁移。

主网需要将上述配置合并到实际注入服务的私有环境文件，并重建、重启 API 及 Worker；题库采集 Worker 如也调用文本模型，应一并重载。本次不自动部署或修改运行中的云端服务。

验证命令：`.venv/bin/python -m scripts.verify_qwen`。脚本使用合成文本检查当前配置的文本模型和独立 TTS 服务，不读取用户简历、录音，也不输出密钥或模型正文；会产生少量实际模型调用用量。

模型和参数依据：[qwen3.8-flash](https://help.aliyun.com/zh/model-studio/qwen3-8-flash)、[思考模式配置](https://help.aliyun.com/zh/model-studio/deep-thinking/)。
