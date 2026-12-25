# 天天AI面试：实时交互与智能追问改造

本次沿用现有面试、媒体、报告及鉴权接口，采用 ASR + 文本决策 + TTS。Web 与微信小程序使用同一后端语义判断及追问策略，分别适配设备收音和播放。MySQL 保存正式业务状态；Redis 仅保存加密的短期预测、转写证明和限流数据。

## 接口与执行方式

| 接口 | 行为 |
| --- | --- |
| `WS /api/v1/interviews/{id}/live-transcription` | 16kHz、16bit、单声道 PCM；第一条消息携带 token、turn_id 和可选 protocol=2。v1 客户端继续接收 ready/caption/complete；v2 另接收带转写版本的 boundary。 |
| `POST /interviews/{id}/turns/{turn_id}/answer-boundary` | 判断本轮表达是否结束，返回 complete、available、wait_ms 和原样 revision；不提交回答、不改变正式轮次、不评分。 |
| `POST /interviews/{id}/turns/{turn_id}/submit-stream` | 原 Answer 与幂等键保持兼容，SSE 返回文字、24kHz PCM 分片及最终持久化状态；增加 response_id 和 notice。 |
| 原 `submit/start/pause/resume/finish/report` | 保留；提交也支持 supplement_to_turn_id 和 skip_question。 |
| `POST /interviews/{id}/realtime-metrics` | 批量上报最多20条无内容的客户端质量采样；按 owner + sample_id 去重。 |
| `GET /admin/realtime-quality` | 按管台日期范围提供 P50/P95/P99、异常与用户标注统计。 |

表中 POST/GET 路径均位于 `/api/v1` 下。SSE 轮次在 FastAPI 内立即运行既有事务处理器，不等待 Celery 分发；持久化任务和短租约保留断线及进程退出后的恢复能力。报告、视频合轨通过 Worker 处理。

## 判停与对话控制

```mermaid
stateDiagram-v2
    [*] --> 提问播报
    提问播报 --> 候选人表达: 播放完成或有效打断
    候选人表达 --> 语义候选: 声学停顿
    语义候选 --> 候选人表达: 重新开口、表达未闭合或继续思考
    语义候选 --> 确认提交: 稳定转写与语义完整且版本未失效
    确认提交 --> 准备追问
    准备追问 --> 补充上一轮: 新问题尚未播放时再次开口
    补充上一轮 --> 语义候选
    准备追问 --> 提问播报
    准备追问 --> 结束及异步报告: 用户结束或剩余时间不足
```

- 声学停顿约400ms开始检查。ASR 的句子结束和自动标点不直接交卷。
- 明确说“我回答完了”约400ms确认；有把握的完整句或叙事约800～1500ms确认。未闭合的因果、列举、背景铺垫或思考表达继续等待。
- 重新发声立即阻止已有结果接管；持续有效发声及新的转写版本使旧判断失效。短噪声采用时长和能量滞回过滤。
- 约15秒无有效表达时温和提示；约30秒提供继续思考与跳过选项。空白录音不伪造为回答。
- 自动识别或语义服务异常时保留录音，并提供“回答完毕”备用入口。达到单段录制上限时先保存并等待确认。
- TTS 完成事件只说明音频已生成，实际播放完成由各客户端音频节点或原生播放器回调决定。受控打断会停止播放、清空客户端缓冲并忽略旧响应。

AI 准备下一问时麦克风继续可用。用户在听见新问题前开口，音频暂存，待新的正式轮次可用后作为上一轮的补充提交；后端验证其只能指向紧邻上一条本人已完成回答。原回答不覆盖，补充保留独立证据，追问结合两者上下文生成。报告同样收到补充关系。

## 增量预分析与追问

稳定转写达到约40～50字或新的完整识别片段到达时，后台准备带版本的语义判断和追问方向。每轮预分析最多6次，语义判断按用户限流；同一连接只保留一个可选分析任务，服务进程最多4个此类并发分析。修改或新增回答后，旧方向不能作为最终结果复用。

预分析只提取回答中出现的关键词和有逐字证据的方向，不播放预测内容。正式决策保留岗位/JD、最近一至两家公司、已问问题及剩余时间约束。同一主题原则上最多追问两次；重复问题、连续无法回答会转向其他问题。面试中不公布能力评分或参考答案。

LLM 接收流式结果，短问题完成结构与事实约束校验后即开始流式 TTS，不等待整段语音合成。当前不直接播报未经校验的 token 前缀。旧供应商请求的迟到结果会丢弃，正在执行的请求由超时约束，不能保证供应商已立即停止计费。

## 视频与异常恢复

小程序麦克风独立于摄像头，视频采用竖屏9:16预览。视频编码限制为10fps，上一段导出与下一段启动串行管理编码器；录像异常给出提示并继续语音问答。视频上传避开活跃问答，完成上传后以 `defer_processing=true` 排队合轨。原同步完成方式保留兼容。

Web 继续由 AudioWorklet 收音，整场录制与单题音频提交分开。两端播放缓冲以约120ms为起点。实时模型采用短超时并取消嵌套重试；超时时使用已校验的备用追问或岗位题目，语音失败时允许阅读问题继续。网络断开后读取已有任务与轮次状态，重复请求沿用原幂等键。

SSE 设置约12秒无数据超时及60秒整体连接上限；中断连接不撤销已接受的回答。后台任务可继续完成，客户端据正式状态恢复。每个服务进程最多16条实时 ASR 连接；单轮 PCM 上限3分钟，不写入 Redis。建议2GB ECS将 Worker 并发设为1，并按实际并发监测 CPU、内存与视频积压。

## 模型配置

默认保留已有 Qwen 实时 ASR 与 TTS 配置。可选 Fun-ASR 适配器：

```dotenv
REALTIME_ASR_ENABLED=true
REALTIME_ASR_PROVIDER=fun
REALTIME_ASR_MODEL=fun-asr-realtime
REALTIME_ASR_URL=
```

可选 Qwen 实时 TTS：

```dotenv
TTS_PROVIDER=qwen_realtime
TTS_MODEL=qwen3-tts-flash-realtime
TTS_VOICE=Cherry
```

沿用所在地域的 `PROVIDER_API_KEY` 和 `DASHSCOPE_WEBSOCKET_URL`，不将密钥下发客户端。Fun-ASR 开启心跳，识别片段结束仍交给轮次策略解释。[Fun-ASR 客户端协议](https://help.aliyun.com/zh/model-studio/fun-asr-client-events)、[服务端协议](https://help.aliyun.com/zh/model-studio/fun-asr-server-events)。实时 TTS 使用官方会话、文本提交及 PCM 分片协议。[Qwen 实时 TTS 接入指南](https://help.aliyun.com/zh/model-studio/interactive-process-of-qwen-tts-realtime-synthesis)。

Omni 端到端实时多模态保留为后续实验方向，本次生产链路使用可控的 ASR + LLM + TTS。

## 数据与验收

迁移 `s8cd741fb32 → t9de852ac43` 新增 `interview_realtime_metrics`，并更新问答类型注释。复用现有问答、任务、媒体和报告表，避免建立两套事实记录。新表所有字段含中文注释，不保存原始回答、音视频或密钥；删除面试会清除对应质量采样。

客户端上报最后有效发声到下一问开始播放的耗时，管台明确标注数据来源。P50≤2秒、P95≤3.5秒、判停准确率≥95%是验收目标。无采样时显示空值；准确率仅统计明确标注样本，不使用模型置信度或静音时长冒充真实准确率。需经过正常/弱网、思考、噪声、打断、长回答、模型异常，以及 iOS/Android 真机测试后判断是否达标。
