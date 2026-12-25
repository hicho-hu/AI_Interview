from pathlib import Path
from typing import Literal, Optional

from pydantic import AliasChoices, Field, field_validator, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore", hide_input_in_errors=True)
    environment: Literal["development", "test", "production"] = "development"
    database_url: str = "mysql+pymysql://interview:interview-local@127.0.0.1:3306/interview?charset=utf8mb4"
    redis_url: Optional[str] = "redis://127.0.0.1:6379/0"
    task_mode: Literal["eager", "worker"] = "worker"
    task_fallback_enabled: bool = True
    task_poll_seconds: float = Field(1, ge=0.1, le=60)
    storage_backend: Literal["local", "s3", "oss"] = "local"
    storage_path: Path = Path("var/objects")
    # 本地对象访问链接的对外 API 根地址；留空时生成同源相对链接。
    public_base_url: str = "http://localhost:8000"
    secret_key: str = "development-only-change-this-secret-32-chars"
    encryption_key: Optional[str] = None
    access_token_minutes: int = Field(120, ge=1)
    upload_url_seconds: int = Field(600, ge=30, le=3600)
    media_retention_days: int = Field(7, ge=1)
    initial_credits: int = Field(3, ge=0)
    policy_version: str = "1.0"
    provider_mode: Literal["mock", "http", "compatible"] = "mock"
    provider_url: str = ""
    provider_api_key: str = Field("", validation_alias=AliasChoices("provider_api_key", "dashscope_api_key"))
    provider_model: str = "configured-model"
    asr_model: str = "whisper-1"
    asr_provider: Literal["compatible", "qwen"] = "compatible"
    realtime_asr_enabled: bool = True
    realtime_asr_provider: Literal["qwen", "fun"] = "qwen"
    realtime_asr_model: str = "qwen3-asr-flash-realtime"
    realtime_asr_url: str = ""
    tts_model: str = "tts-1"
    tts_voice: str = "alloy"
    tts_provider: Literal["compatible", "dashscope", "qwen_realtime"] = "compatible"
    dashscope_websocket_url: str = ""
    compatible_json_schema: bool = True
    llm_input_cost_per_million: int = Field(0, ge=0)
    llm_output_cost_per_million: int = Field(0, ge=0)
    asr_cost_per_minute: int = Field(0, ge=0)
    tts_cost_per_thousand_chars: int = Field(0, ge=0)
    tts_input_cost_per_million: int = Field(0, ge=0)
    tts_output_cost_per_million: int = Field(0, ge=0)
    provider_timeout_seconds: float = 30
    practice_report_timeout_seconds: float = Field(60, ge=10, le=300)
    practice_report_max_tokens: int = Field(2800, ge=1000, le=8000)
    practice_explanation_timeout_seconds: float = Field(60, ge=10, le=300)
    practice_explanation_max_tokens: int = Field(5000, ge=1000, le=10000)
    provider_retry_count: int = Field(2, ge=0, le=3)
    provider_cost_limit_microunits: int = Field(2_000_000, ge=1)
    global_daily_cost_limit_microunits: int = Field(100_000_000, ge=1)
    mail_mode: Literal["smtp", "preview", "disabled"] = "preview"
    # 临时注册测试：只模拟注册邮件，响应直接返回本次验证码；不影响找回密码或换绑邮箱。
    registration_email_mock_enabled: bool = False
    mock_payment_enabled: bool = True
    dev_login_enabled: bool = True
    admin_mfa_required: bool = False
    redis_required: bool = False
    smtp_host: str = ""
    smtp_port: int = Field(587, ge=1, le=65535)
    smtp_username: str = ""
    smtp_password: str = ""
    smtp_from: str = ""
    smtp_use_ssl: bool = False
    smtp_starttls: bool = True
    # 短信使用独立 RAM 凭证，避免覆盖 OSS 已有密钥；签名/模板就绪后才开启真实发送。
    sms_mode: Literal["disabled", "aliyun", "managed"] = "managed"
    sms_aliyun_access_key_id: str = Field("", repr=False)
    sms_aliyun_access_key_secret: str = Field("", repr=False)
    sms_sign_name: str = Field("", max_length=50)
    sms_template_code: str = Field("", pattern=r"^(?:SMS_[A-Za-z0-9]+)?$")
    sms_code_variable: str = Field("code", pattern=r"^[A-Za-z][A-Za-z0-9_]{0,31}$")
    sms_template_params: dict[str, str] = Field(default_factory=dict)
    sms_timeout_seconds: float = Field(8, ge=1, le=30)
    sms_daily_limit: int = Field(1000, ge=1, le=1000000)
    # 邀请和推广链接的前端根地址；留空时生成同源相对链接。
    web_base_url: str = "http://127.0.0.1:5173"
    wechat_app_id: str = ""
    wechat_app_secret: str = ""
    wechat_pay_mch_id: str = ""
    wechat_pay_app_id: str = ""
    wechat_pay_app_secret: str = Field("", repr=False)
    wechat_pay_merchant_serial: str = ""
    wechat_pay_private_key_path: Optional[Path] = None
    wechat_pay_api_v3_key: str = Field("", repr=False)
    wechat_pay_public_key_id: str = ""
    wechat_pay_public_key_path: Optional[Path] = None
    wechat_pay_notify_url: str = ""
    aliyun_access_key_id: str = Field("", repr=False)
    aliyun_access_key_secret: str = Field("", repr=False)
    aliyun_ram_role_arn: str = ""
    oss_bucket_name: str = "ai-interview-storage"
    oss_endpoint: str = "https://oss-cn-hangzhou.aliyuncs.com"
    oss_region: str = "cn-hangzhou"
    oss_sts_endpoint: str = "sts.cn-hangzhou.aliyuncs.com"
    oss_sts_duration_seconds: int = Field(3600, ge=900, le=3600)
    s3_endpoint_url: Optional[str] = None
    s3_public_endpoint_url: Optional[str] = None
    s3_bucket: str = "ai-interview"
    s3_region: str = "us-east-1"
    s3_access_key: str = ""
    s3_secret_key: str = ""
    admin_user_ids: str = ""
    rate_limit_per_minute: int = Field(120, ge=1)
    cors_origins: str = (
        "http://localhost:3000,http://localhost:5173,http://localhost:5174,http://127.0.0.1:5174"
    )
    max_upload_bytes: int = 32 * 1024 * 1024
    ffmpeg_bin: str = "ffmpeg"
    ffprobe_bin: str = "ffprobe"
    task_lease_seconds: int = 900
    github_token: str = Field("", repr=False)
    question_source_cache_path: Path = Path("var/question-source-cache")
    question_collection_enabled: bool = True
    question_collection_auto_publish: bool = True
    question_sync_enabled: bool = False
    question_sync_url: str = ""
    question_sync_client_id: str = Field("local-question-collector", pattern=r"^[A-Za-z0-9_-]{1,80}$")
    question_sync_token: str = Field("", repr=False)
    question_sync_receive_keys: dict[str, str] = Field(default_factory=dict, repr=False)
    question_sync_auto_approve: bool = False
    question_sync_batch_size: int = Field(80, ge=1, le=100)
    question_sync_interval_seconds: int = Field(300, ge=60, le=3600)
    question_sync_ca_file: Optional[Path] = None

    @field_validator("question_sync_ca_file", mode="before")
    @classmethod
    def optional_sync_ca_file(cls,value):
        return None if value == "" else value

    @model_validator(mode="after")
    def configuration_guards(self):
        if not self.database_url.startswith(("mysql+pymysql://", "sqlite://")):
            raise ValueError("数据库仅支持 MySQL（mysql+pymysql）或 SQLite")
        if not self.redis_url and (
            self.redis_required or (self.task_mode == "worker" and not self.task_fallback_enabled)
        ):
            raise ValueError("必需 Redis 或关闭内置执行器的 Worker 模式必须配置 REDIS_URL")
        if self.storage_backend == "oss" and not (
            self.aliyun_access_key_id
            and self.aliyun_access_key_secret
            and self.aliyun_ram_role_arn.startswith("acs:ram::")
            and ":role/" in self.aliyun_ram_role_arn
            and self.oss_bucket_name
            and self.oss_endpoint.startswith("https://")
            and self.oss_sts_endpoint.endswith(".aliyuncs.com")
        ):
            raise ValueError("OSS 必须配置后端 RAM 密钥、角色 ARN、Bucket 和 HTTPS Endpoint")
        if self.realtime_asr_url and not self.realtime_asr_url.startswith("wss://"):
            raise ValueError("实时转写必须使用 WSS 地址")
        if self.realtime_asr_provider == "fun" and not self.realtime_asr_model.startswith("fun-asr-"):
            raise ValueError("Fun-ASR实时转写需同时配置fun-asr系列REALTIME_ASR_MODEL")
        if self.asr_provider == "qwen" and (
            self.provider_mode != "compatible"
            or not self.provider_url.startswith("https://")
            or not self.provider_api_key
            or not self.asr_model.startswith("qwen3-asr-flash")
            or "filetrans" in self.asr_model
        ):
            raise ValueError("Qwen ASR 必须配置 compatible Provider、HTTPS 地址、API Key 和同步 ASR 模型")
        if self.tts_provider in ("dashscope", "qwen_realtime") and (
            self.provider_mode != "compatible"
            or not self.dashscope_websocket_url.startswith("wss://")
            or not self.provider_api_key
        ):
            raise ValueError("DashScope TTS 必须配置 compatible Provider、WSS 地址和 API Key")
        if self.mail_mode == "smtp" and not (
            self.smtp_host and self.smtp_from and (self.smtp_use_ssl or self.smtp_starttls)
        ):
            raise ValueError("启用 SMTP 时必须配置 SMTP_HOST、SMTP_FROM，并开启 SSL 或 STARTTLS")
        if self.sms_mode == "aliyun" and not (
            self.sms_aliyun_access_key_id.strip()
            and self.sms_aliyun_access_key_secret.strip()
            and self.sms_sign_name.strip()
            and self.sms_template_code
        ):
            raise ValueError("启用阿里云短信须配置短信专用密钥、审核通过的短信签名和验证码模板 Code")
        if self.sms_code_variable in self.sms_template_params:
            raise ValueError("SMS_TEMPLATE_PARAMS 不能覆盖验证码变量")
        return self
