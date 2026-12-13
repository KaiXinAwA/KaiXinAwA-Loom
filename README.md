# KaiXinAwA Loom

[中文](#中文) · [English](#english)

![KaiXinAwA Loom](assets/social-preview.png)

---

## 中文

把散落各处的 AI 规则、模板与脚本，织成一套能跑的个人工作区。公开的是方法，不是数据。

这个仓库不提供一套装好就能用的工具。它提供的是**让一堆借来的零件不互相打架**的那层东西：规则怎么定、交接怎么写、技能怎么分层、检查怎么跑。所有路径里的 `<ROOT>` 都指你自己的仓库根目录，替换掉就能用。

### 三条原则

**规则有预算。** 规则不是越多越好，是可核对的部分尽量交给脚本，判断的部分只留判据。这个仓库里每一条规则都写清它拦住了哪次失败，答不出来的不进。

**能写成检查的，不写成文字。** 目录齐不齐、交接过没过期、技能有没有契约，这些都由脚本报红，不靠谁记得。

**写与审必须分工。** 生成的人不许自己判卷，自述不是证据。

### 里面有什么

| 目录 | 内容 |
|---|---|
| `docs/` | 七份说明：规则骨架、交接机制、目录分层、技能分层、精编决策记录、怎么接手、发布闸门 |
| `templates/` | 五份可直接抄的模板：域规则、交接单、决策、复盘、派活单 |
| `checks/` | 两个 PowerShell 脚本：目录自检，以及发布前的隐私与凭据扫描 |

### 从哪开始

先读 `docs/01-rules.md`，那是整套东西的骨架。想马上用，直接看 `docs/06-adopting.md` 的半小时版本。准备把这个仓库或者别的东西公开，先看 `docs/07-publish-gate.md`。

### 它不是什么

不是知识库，不是提示词合集，不是能一键部署的产品。里面的模板和脚本都来自一个人的日常使用，没有为通用性做过抽象，抄之前先看它是否对上你的问题。

### 许可

文档 `docs/` 与 `templates/` 用 CC BY 4.0，脚本 `checks/` 用 MIT，两份许可文件都在根目录。

### 致谢

这套东西的很多想法来自别人的公开分享，包括 Codex 官方文档里的行为规范、以及一批关于 AI 编程与技能库维护的公开讨论。具体条目在 `docs/05-decisions.md` 里注明了出处，没有它们这个仓库不会存在。

---

## English

Scattered AI rules, templates, and scripts, woven into a personal workspace that actually runs. The method is public. The data is not.

This is not a toolkit you install and use. It is the layer that keeps a pile of borrowed parts from fighting each other: how rules get written, how handoffs work, how skills are layered, how checks run. Every `<ROOT>` in a path means your own workspace root. Replace it and it runs.

### Three principles

**Rules have a budget.** More rules is not better. Whatever can be checked goes into a script, and only judgement stays in prose. Each rule here names the failure it prevents. If it cannot answer that, it does not belong.

**If it can be a check, it should not be a paragraph.** Whether directories exist, whether a handoff is stale, whether a skill declares a contract, all of that is reported by a script, not remembered by a person.

**Writing and reviewing are separate jobs.** Whoever generates the work does not grade it. A self report is not evidence.

### What is inside

| Directory | Contents |
|---|---|
| `docs/` | Seven notes: rule skeleton, handoff mechanism, directory layering, skill layering, curated decisions, how to adopt, publish gate |
| `templates/` | Five templates to copy: domain rules, handoff, decision, review, subagent brief |
| `checks/` | Two PowerShell scripts: workspace self check, and a pre publish privacy and credential scan |

### Where to start

Read `docs/01-rules.md` first, it is the skeleton of the whole thing. To try it today, `docs/06-adopting.md` has a half hour path. Before you publish this repository or anything else, read `docs/07-publish-gate.md`.

### What it is not

Not a knowledge base, not a prompt collection, not a product you can deploy in one click. Everything here comes from one person's daily use and was never abstracted for general use. Check it against your own problem before copying.

### License

Docs in `docs/` and `templates/` are CC BY 4.0. Scripts in `checks/` are MIT. Both license files sit at the root.

### Credits

Many ideas here come from public writing by others, including the behavior guidance in the Codex documentation and a range of public discussions on AI coding and skill library maintenance. `docs/05-decisions.md` records where each one came from. Without them this repository would not exist.

> The documents are written in Chinese. The English section mirrors this page, and the Chinese text is authoritative where they differ.
