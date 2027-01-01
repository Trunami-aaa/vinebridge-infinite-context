# 蔓桥 · vinebridge-infinite-context

[English](README.en.md)

**把一个 AI 对话拆成几段，然后把其中大半挪到模型外面。**

不是为了让它更聪明。是为了让它**没有机会不照做**——同时还不撞上下文上限。

---

## 它同时做两件事

**一、近无限上下文。**

模型每一轮看到的，不是"整段历史"，而是：**稳定前缀 + 一小摞刚捞上来的记忆 + 最近几轮**。

早期的事不在上下文里，在一个独立库里。每一轮按需要捞，捞多少由预算决定。

于是聊到第二百轮，上下文还是那么厚，成本还是那么多。**不是把屋子塞满，是每一轮从硬盘取一小摞放到工作台上。**

**二、把约束写在流程里，不写在提示词里。**

prompt 和工作流都是**劝告**。模型可以不读、读了一半、照做一半。

蔓桥换的是位置：

> **检索发生在它之前，审查发生在它之后。它只拥有中间那一段。**

它拿不到没被召回的上下文，也交不出没被审查的答案。不是因为它听话——是因为流程没给它留绕过去的口子。

> skill 是劝告，这是一道门。

---

## 默认的四段

| 段 | 做什么 | 模型看得见吗 |
|---|---|---|
| **探** Probe | 只给它记忆摘要和最新那句话，吐出一行 JSON 检索计划 | 看得见，但它只写 JSON |
| **汲** Draw | 代码去记忆库里连跳检索，按预算裁剪，拼成一小摞 | **看不见** |
| **写** Compose | 拼装后交给上游模型 | 这是它全部的世界 |
| **校** Comb | 第二个模型读判据，把答案改回该有的形状 | **看不见** |

**这四段只是默认。真正的结构是「阶段钩子」。**

---

## 选模：这一轮用谁、想多深（v0.5.0）

**在控制台「路由」页打开，也可以全交给 AI 改。**

配置分三层，全部可自定义：

| 层 | 是什么 | 字段举例 |
|---|---|---|
| `providers` | 供应商（OpenAI 兼容端点） | `id` `name` `base_url` `api_key` `enabled` `timeout` |
| `model_catalog` | 模型库：一个模型一条 | `intelligence`（智能指数）`cost_in` `cost_out` `context` `caps`（能力）`thinking`（档位） |
| `router` | 选模策略 | `analyzer.model`（分析用模型）`weights` `budget_usd` `default_model` `default_thinking` `prompt_extra` |

**每一轮，路由发生在这三步：**

1. **清点候选**：模型库里 `enabled`、且其供应商 `enabled` 并有 key 的模型（上限 `max_candidates`）。
2. **分析**：把「你这句话 + 上一条回复 + 技能/记忆摘要 + 本轮信号（图/音频/视频/有没有工具）+ 候选清单（智能指数、$/1M、能力、档位）+ 预算」交给**分析用模型**（`router.analyzer.model`，默认 `deepseek-flash`）。它只回一行 JSON：
   `{"model":"…","thinking":"high","need":["speech"],"why":"…"}`
3. **校验**：id 必须在候选里；信号要的模态必须真具备（带音频 → 必须有 `speech`）；档位不在该模型 `thinking.levels` 里就退到默认档。分析失败或答案不合法 → 按 `router.weights`（智能指数/成本/能力）算分兜底。

选中后，蔓桥把上游请求体的 `model` 换成它，并把该档位的 `thinking.payloads[level]` 贴到请求体上；上游若 4xx 不认这个参数，会**自动去掉再试一次**。同一个逻辑轮（user 指纹相同）复用上一次的路由，不会每跑一次工具就再分析一遍。

**判断依据就三样，缺一不可：**

- **智能指数** —— Artificial Analysis Intelligence Index v5.1.1（0~70）
- **实际成本** —— $/1M 输入、$/1M 输出（拿它算这一轮的大概花销）
- **能力** —— 文本 / 图像 / 音频 / 视频 / 工具 / 长上下文；这些数从 [Artificial Analysis](https://artificialanalysis.ai/leaderboards/models) 的模型页抓（**2026-12-27**），整张表与来源链接在 [`docs/models.md`](docs/models.md)。

> `thinking.payloads` 默认是 OpenAI 兼容的 `{"reasoning_effort": "low|medium|high|xhigh|max"}`。各家真实字段不一样（Anthropic 的 budget_tokens、Gemini 的 thinkingBudget…），在控制台里改 JSON 即可。`deepseek-flash` 这些聚合站别名按同族 DeepSeek 资料估，note 里写明了。

**没给别的供应商填 key 时，候选只有你手里那几个 DeepSeek 模型——路由照样在选（省/贵、档位）；给 OpenAI / Anthropic / Google 的 provider 填上 key 并启用，它们才会进候选。**

---

## 你可以自己接流程

这是最想让人看见的部分：**流程不是写死的，是一串可插拔的钩子。**

写一个 `plugins/xxx.py`，声明 `kind = "stage"` 和它挂在哪，实现 `run(ctx, turn_id)`：

```python
class Plugin:
    name  = "my_stage"
    kind  = "stage"
    at    = "after_generate"     # 挂在哪
    order = 50                   # 同一位置上的先后

    def run(self, ctx, turn_id):
        # ctx 里带着这一轮的所有东西
        #   body        原始请求体（可以改）
        #   prefix      稳定前缀
        #   user_text   他说的话
        #   plan        探吐出来的检索计划
        #   recalled    汲拼出来的那一摞
        #   draft       写出来的初稿
        #   final       即将交付的最终文本
        ctx["final"] = transform(ctx["draft"])
        return ctx                   # 返回的 dict 会传给下一个
```

六个挂载点：

```
before_probe    探之前        after_probe     探之后
after_recall    汲之后        before_generate 写之前
after_generate  写之后        before_deliver  交付之前
```

`before_generate` 能重写整个 `messages`；`after_generate` 能改 `draft`；`before_deliver` 能改 `final`。

**同一位置可以挂多个，按 `order` 排队。**

---

## 核心思路：这个东西怎么设计出来的

想自己造一个类似的，这一节比代码有用。

### 1. 找那个唯一的收口

任何 AI 对话，一轮请求最后都要经过**同一个函数**：它把 system、history、tools 拼成一次请求，交给上游。

**所有强制性都只能插在这个函数前后。** 不在这个位置的东西，都只是劝告。

找到它，你就有了全部的杠杆。找不到，写再多流程都是装饰。

### 2. 分清楚「谁拥有哪一段」

```
探  ← 只给摘要和一句话，不给历史（省，也防止它被长上下文带偏）
汲  ← 代码干的，模型完全不知道
写  ← 模型唯一的所有权
校  ← 另一个模型，另一个上下文
```

**每一段都用最小的信息量去干它那一件事。** 探不需要看见答案，校不需要看见检索过程。信息越少，那一段越便宜、越准。

### 3. 上下文不是「存多少」，是「每轮取多少」

库可以无限大，上下文不能。

所以真正要设计的是**取回策略**，不是存储：

- 谁来决定取什么？（默认模型自己吐计划；也可换成规则抽词，快但糙）
- 取多少？（硬预算，超了就砍）
- 什么时候不该取？（寒暄、纯代码、单步操作，直接跳过，省一整轮调用）
- 取错了怎么办？（分数低于门槛就返回空，让它裸答。**宁可不拼，不要买噪音**）

### 4. 缓存的命门是顺序，不是长度

前缀缓存只看**字节是否一致**。一个字符变了，后面全废。

拼装顺序必须是：**几乎不变的在前，每轮变的在后。**

```
角色卡（几乎不变）→ prefix.md（几乎不变）→ 根段（十分钟一变）→ 历史 → 本轮召回+新消息
```

根段变化时，只废自己那一小截，不碰前面几万字。

实测：`prompt 2146 / hit 1664`，77.5% 走缓存价。

### 5. 会抢活儿的工具要拿掉，不会抢的要给它一个

模型不知道怎么办时，会把所有能按的按钮按一遍。你的记忆库外面如果还挂着一个叫 `query_memory` 的工具，它就永远不会用你精心拼好的那一摞。

**双向做：**

- 拿掉会抢活的（`block_tools`）
- 补一个更该被按的（`luyi_search` / `luyi_add`）——**注入型工具**：模型以为调了，其实请求没离开网关，前端看不见

### 6. 写和读要分开

一句话写进库里，和它是否每一轮都该出现，是两件事。

蔓桥分两级：**入库**永远直接；**进根段**（每轮都背着的那一小摞）要挑。默认只挑偏好和决定，其余靠召回。

---

## 记忆的四条路

| | 读 | 写 |
|---|---|---|
| **自动** | 探 / 汲：每轮先撒一遍网 | 每轮把原话落一笔 |
| **按需** | `luyi_search` | `luyi_add` |

---

## 依赖什么

**任何能改 API Base URL 的客户端。**

蔓桥走普通 OpenAI 兼容 HTTP，不绑定任何应用。作者是在 [Operit](https://github.com/AAswordman/Operit)（Android 开源 agent 平台）上实测的，所以 README 里的坑都像安卓坑——Cherry Studio、OpenWebUI、LobeChat、你自己写的脚本，接法一样。

- Python 3.9+（只用标准库）
- 一个 OpenAI 兼容上游（base URL + key）
- 一个记忆后端。默认调 `./memanvil` 的 CLI；没有就写个 15 行的 `memory` 插件，接口在 `plugins/memory_luyi.py` 顶部

---

## 安装

**别自己一步步装。把这个仓库丢给你常用的 AI，让它读着装。**

> 读一下这个仓库的 `README.md` 和 `config.example.json`。在我的机器上把 vinebridge 装起来：照着示例生成 `config.json`，问我要上游的 base URL 和 key，把记忆后端路径对好，把服务起在 8787 端口，最后请求 `/health` 确认返回 ok。装完告诉我你改了哪些地方。

非要自己动手：

```bash
cp config.example.json config.json    # 填 upstream.base_url / api_key
bash start.sh                         # 后台起；自己找 python3，不依赖 PATH
bash restart.sh                       # 改了配置或代码：重启 + 自检
bash stop.sh                          # 停
bash status.sh                        # 看 pid / health / 最近 trace
```

start.sh 会自己找 python3（PATH → /usr/bin → /usr/local/bin → termux → /system/bin），找不到就明确告诉你试过哪些路径，而不是静默地起不来。起完会等健康检查通过才返回，失败时把 stderr 和端口占用都打出来。

`start.sh` 现在还会拉起 `guard.sh` 守护：harness 掉了 4~5 秒内自动拉起；health 连续 4 次不通就重启。`stop.sh` 会先放 `logs/guard.stop` 请 guard 退出，所以手动停了不会自己回来。桌面上双击 `启动蔓桥.sh` 也行（等价 `bash start.sh`）。

然后把客户端 API Base 改成 `http://127.0.0.1:8787/v1`。

**第一次请先用 `mode: "record"`**：透明代理，请求原样进出，只录请求体。跑一轮去看 `logs/raw/`，你会看到客户端到底发了什么。正常了再改 `assisted`。

---

## 控制台

浏览器打开：

```
http://127.0.0.1:8787/console
```

单文件，也能直接双击打开。状态、上游、判据开关、根段增删、所有参数、试梳、日志。

配色：**白底 + 墨黑 + 蓝**（`#f4f6fb` / `#0f1b33` / `#2563eb`），六个页签：桥 / **路由** / 判据 / 根段 / 桥规 / 桥记。卡片有浮起，按钮按下有回弹。

**上游也在里面改**：base URL、API Key（写入后只显示 `sk-…abcd`、留空不覆盖）、模型名、探用模型、校用模型、超时。旁边一个「试一下通不通」，直接打一个 `ping` 到上游，把状态码和毫秒数贴在页面上。模型库可以「去问上游」，列表直接勾选挂上或摘掉。

**这些都能交给 AI 改。** 全部走同一套 HTTP：

```
POST /_harness/config   {"path":"upstream.base_url","value":"https://…"}
POST /_harness/config   {"path":"upstream.api_key","value":"sk-…"}
POST /_harness/config   {"path":"server.models","value":["模型名"]}
POST /_harness/ping     {"model":"模型名"}
POST /_harness/models   {"action":"enable","model":"模型名"}
GET  /_harness/models?refresh=1
```

**模型路由也是同一套接口：**

```
POST /_harness/provider    {"action":"upsert","provider":{"id":"openai","name":"OpenAI","base_url":"https://api.openai.com/v1","api_key":"sk-…","enabled":true}}
POST /_harness/provider    {"action":"probe","id":"openai"}
POST /_harness/modelcatalog {"action":"upsert","model":{"id":"…","intelligence":61.5,"cost_in":8,"cost_out":40,…}}
POST /_harness/router      {"enabled":true,"weights":{"iq":0.55,"cost":0.30},"analyzer":{"model":"deepseek-flash"}}
POST /_harness/router/test {"text":"帮我把这段录音整理成纪要"}
```

---

## 实测

单次，单上游，不是基准。DeepSeek `deepseek-chat`：

```
探 1884 ms · 汲 1807 ms · 写 +2.4s · 合计 6077 ms
prompt 2146  hit 1664  miss 482
```

---

## 已知问题

1. **只在 DeepSeek 上实测过**，换上游可能要调 `fill_reasoning`
2. **首字延迟 = 探 + 汲 + 写**。内部收齐再回放（为了能校），所以流式是「假流式」
3. **探每轮多一次完整模型调用**（1.5~2.5s），可关
4. **校只在长文触发**（默认 800 字以上）
5. **客户端必须能改 API Base URL**
6. **默认记忆后端要另一个项目的 CLI**，可以不用
7. **模型库的智能指数/价格是 2026-12-27 从 Artificial Analysis 抓的**，会过时；以你供应商的账单为准
8. **跨供应商只验证了配置与选模逻辑**；各家的 `thinking` 字段和 API 兼容层可能还要在 `thinking.payloads` 里改一下

---

## 想请人帮忙

1. 其他上游适配（Anthropic `/v1/messages`、Gemini、各家 thinking 怪癖）
2. 更快的检索（探是完整模型调用，太贵）
3. **更多阶段插件的样例** —— 这块几乎是空的，却是支持最完整的扩展点
4. 移动端控制台
5. 测试

开 issue 就好，写得糙没关系，能用最重要。

---

## 许可证

MIT。独立进程，不链接任何 GPL 代码。

---

## 致谢

- **[Operit](https://github.com/AAswordman/Operit)** —— 实测用的 Android agent 平台。这里的坑大半是它的
- **luyi / mem_anvil** —— 默认记忆后端
- 每一个把「模型不听话」当工程问题、而不是玄学问题的人

---

## 赞助 / Sponsor

如果这个项目帮你省了点事，欢迎请作者喝杯水：

![赞助码](assets/sponsor.png)

（微信支付）
