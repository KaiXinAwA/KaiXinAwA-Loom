# checks

`check-workspace.ps1` 是一个通用自检脚本，用来验证这套骨架还在位。它不是业务检查，不检查你的内容质量。

## 用法

```powershell
pwsh -NoProfile -File .\check-workspace.ps1 -Root D:\your-workspace
```

不加 `-Root` 时默认取脚本所在目录的上两级。

## 它查什么

1. 根目录有 `AGENTS.md` 与 `HANDOFF.md`。
2. `00-meta/handoff.md` 存在、五节齐、三天内更新过。
3. 每个一级目录有三件套，且 `AGENTS.md` 里同时有“第一站”和“协作基线”两段。
4. `templates/` 里五份模板在位。

红灯表示结构塌了，黄灯表示该更新了。脚本退出码 0 表示无红灯。

## publish-guard.ps1

发布前的隐私与凭据扫描，判定能不能推到公开仓库。它只报问题，不改内容。

```powershell
# 平时：扫暂存区
pwsh -NoProfile -File .\publish-guard.ps1 -Mode staged

# 转公开前：扫全仓，并查提交作者邮箱
pwsh -NoProfile -File .\publish-guard.ps1 -Mode repo -CheckHistory

# 扫指定文件（逗号分隔）
pwsh -NoProfile -File .\publish-guard.ps1 -Mode paths -Path a.md,b.md
```

红项四类：凭据、身份（真实邮箱、手机号、学号形态编号）、越界内容、历史作者邮箱。黄项三类：本机绝对路径、内网地址、超大文本。退出码非零表示有红项。

要跳过某些目录用 `-Skip 'cards/','01-study/'`，要放行某个邮箱用 `-AllowEmail`，长期例外写 `.guard/guard.local.json` 并把它加进 `.gitignore`。`-Install` 会装一个 pre-commit 钩子。
