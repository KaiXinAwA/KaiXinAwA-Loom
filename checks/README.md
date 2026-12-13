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
