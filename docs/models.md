# 选模表从哪来（docs/models.md）
控制台「路由」页默认带的模型库，在 `config.json` 的 `model_catalog` 里。**它就是一张可改的表**：
- 智能指数：**Artificial Analysis Intelligence Index v5.1.1**（综合 9 项评测，0~70）
- 价格：**$/1M input / $/1M output**（模型页标价）
- 能力：文本 / 图像 / 语音 / 视频 / 工具 / 长上下文，取自模型页的 input modality
- 上下文：模型页的 context window
- 档位：思考档位名（low/medium/high/xhigh/max 等）；`thinking.payloads` 默认写的是 OpenAI 兼容的 `reasoning_effort`，**不同供应商字段可能不同，请按实际 API 改**

抓取日期：**2026-12-27**。来源：<https://artificialanalysis.ai/leaderboards/models> 及各模型页（下表每条都有链接）。
> 提醒：第三方榜单会变，价格以你供应商的账单为准。`deepseek-flash` / `deepseek-flash-economy` / `deepseek-v4-pro` 是聚合站的别名，表中按同族 DeepSeek 资料估算，已在 note 标明。

| 模型 | id | 供应商 | IQ | $in | $out | 上下文 | 能力 | 思考档位 | 来源 |
|---|---|---|---|---|---|---|---|---|---|
| Claude Opus 5.6 | `claude-opus-5-6` | anthropic | 65.2 | 4 | 20 | 1000000 | 图 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/claude-opus-5-6) |
| Claude Fable 5.2 | `claude-fable-5-2` | anthropic | 61.9 | 8 | 40 | 1000000 | 图 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/claude-fable-5-2) |
| Claude Sonnet 5.6 | `claude-sonnet-5-6` | anthropic | 59.3 | 2 | 10 | 1000000 | 图 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/claude-sonnet-5-6) |
| Claude Haiku 5.5 | `claude-haiku-5-5` | anthropic | 34.2 | 0.1 | 0.5 | 1000000 | 图 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/claude-haiku-5-5) |
| GPT-6.3 Astra | `gpt-6-3-astra` | openai | 61.5 | 8 | 40 | 1000000 | 图 音 视 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/gpt-6-3-astra) |
| GPT-6.2 Sol | `gpt-6-2-sol` | openai | 53.8 | 2 | 10 | 1000000 | 图 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/gpt-6-2-sol) |
| GPT-6.1 Terra | `gpt-6-1-terra` | openai | 47.1 | 1 | 5 | 1000000 | 图 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/gpt-6-1-terra) |
| GPT-6 Luna | `gpt-6-luna` | openai | 24.4 | 0.1 | 0.5 | 1000000 | 图 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/gpt-6-luna) |
| Gemini 4 Neon | `gemini-4-neon` | google | 59.4 | 3 | 15 | 1000000 | 图 音 视 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/gemini-4-neon) |
| Gemini 4 Carbon | `gemini-4-carbon` | google | 55.3 | 4 | 20 | 1000000 | 图 音 视 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/gemini-4-carbon) |
| Gemini 4 Hydrogen | `gemini-4-hydrogen` | google | 50.9 | 1.5 | 7.5 | 1000000 | 图 音 视 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/gemini-4-hydrogen) |
| Gemini Helium | `gemini-helium` | google | 55.3 | 1.5 | 7.5 | 1000000 | 图 音 视 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/gemini-helium) |
| DeepSeek V4.1 Flash | `deepseek-v4-1-flash` | deepseek | 39.6 | 0.3 | 1.2 | 1000000 | 图 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/deepseek-v4-1-flash) |
| Kimi K3.2 Flash | `kimi-k3-2-flash` | moonshot | 43.7 | 0.3 | 1.2 | 1048576 | 图 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/kimi-k3-2-flash) |
| Kimi K3.1 Pro | `kimi-k3-1-pro` | moonshot | 43.2 | 2 | 10 | 1000000 | 图 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/kimi-k3-1-pro) |
| Qwen4 Max | `qwen4-max` | alibaba | 39.4 | 1.5 | 4.5 | 983616 | 图 视 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/qwen4-max) |
| Qwen3.5 Omni Plus | `qwen3-5-omni-plus` | alibaba | 37.4 | 0.4 | 4.8 | 256000 | 图 音 视 工具 | off（默认 off） | [AA](https://artificialanalysis.ai/models/qwen3-5-omni-plus) |
| GLM-5.4 | `glm-5-4` | zhipu | 37.2 | 1.4 | 4.4 | 1000000 | 图 视 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/glm-5-4) |
| MiniMax-M4 | `minimax-m4` | minimax | 43.4 | 0.8 | 3.1 | 1000000 | 图 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/minimax-m4) |
| Grok 4.7 | `grok-4-7` | xai | 34.4 | 2 | 6 | 500000 | 图 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/grok-4-7) |
| Mistral 5 Flash | `mistral-5-flash` | mistral | 36.7 | 0.21 | 0.6 | 1000000 | 图 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/mistral-5-0-flash) |
| Step 5 | `step-5` | stepfun | 36.6 | 1 | 2.7 | 1000000 | 图 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/step-5) |
| 腾讯混元 Hy4 | `tencent-hy4` | tencent | 32.2 | 0.834 | 2.501 | 1048576 | 图 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/tencent-hy4) |
| Qwen3.5 397B A17B | `qwen3-5-397b-a17b` | alibaba | 37.4 | 0.6 | 3.6 | 262144 | 图 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/qwen3-5-397b-a17b) |
| DeepSeek Flash（custom） | `deepseek-flash` | custom | 39.6 | 0.3 | 1.2 | 1000000 | 图 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/deepseek-v4-1-flash) |
| DeepSeek V4 Pro（custom） | `deepseek-v4-pro` | custom | 37.4 | 1.32 | 3.96 | 1000000 | 工具 | low/medium/high/xhigh/max（默认 medium） | [AA](https://artificialanalysis.ai/models/deepseek-v4-pro) |
| DeepSeek Flash Economy（custom） | `deepseek-flash-economy` | custom | — | — | — | — | 工具 | low/medium/high/xhigh/max（默认 medium） | — |

## 路由怎么用这些数
每轮：把「用户消息 + 上一条回复 + 技能/记忆摘要 + 信号（图/音/视频/工具）+ 候选清单 + 预算」交给 `router.analyzer.model`，它输出一行 JSON：

```json
{"model":"gpt-6-3-astra","thinking":"high","need":["audio"],"tokens_out":1200,"why":"要听音频，只有它带 speech"}
```

代码再校验（模型必须在候选里；`need` 与信号要求的能力必须真具备；档位必须在该模型 `thinking.levels` 里），合法就换 `model`、贴档位 payload 再发上游；不合法或分析失败就按 `router.weights`（默认 iq 0.55 / cost 0.30 / cap 0.10）算分兜底。

**例**：要让模型听一段录音 —— 候选里只有带 `speech` 的 `gpt-6-3-astra`、`gemini-4-neon` 等能通过；Claude 系列全是 `speech=false`，会被一票否决。

全部字段都可以在控制台「路由」页改，或直接改 `config.json`。
