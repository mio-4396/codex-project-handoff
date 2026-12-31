# Codex 项目交接与接续

长对话结束前，用 **项目交接** 把已完成的工作、验证证据和断点写入工程根目录的 `PROJECT_STATE.md`。在同一工程的新会话中，用 **项目接续** 检查文件和日志有什么变化，再从实际断点继续工作。

**[下载 v1.0 离线安装包（ZIP）](https://github.com/mio-4396/codex-project-handoff/releases/download/v1.0/codex-project-handoff-v1.0.zip)** · [版本说明与校验文件](https://github.com/mio-4396/codex-project-handoff/releases/tag/v1.0) · [交接规则](skills/handoff/SKILL.md) · [接续规则](skills/resume-project/SKILL.md)

| 使用时机 | 桌面端 `/` 菜单 | 直接调用 Skill | 执行范围 |
| --- | --- | --- | --- |
| 旧会话准备结束 | `/prompts:项目交接` | `$handoff` | 只写交接文档，不重复运行耗时任务 |
| 新会话接手工程 | `/prompts:项目接续` | `$resume-project` | 先核对现状，再根据任务修改工程并验证结果 |

## 安装

### Windows

1. 下载上方安装包，**先完整解压**，再双击 [install.cmd](install.cmd)。它会调用同目录的 [install.ps1](install.ps1)，无需 Git 或管理员权限。
2. 安装完成后，保存当前工作，退出并重新打开 Codex。
3. 在空白输入框输入 `/prompts` 查找两个命令，或输入 `$handoff` 和 `$resume-project` 分别调用。

如果希望先预览安装位置，可以改用 PowerShell。在解压后的文件夹中运行第一行预览，再运行第二行安装。

```powershell
.\install.ps1 -WhatIf
.\install.ps1
```

脚本优先使用 `CODEX_HOME`，未设置时使用当前用户的 `~/.codex`。它只复制下表中的六个文件，相同文件会跳过。发现同名文件内容不同时，会在复制前停止。请先对照差异，保留自己的修改。

### 手动安装

如果系统限制脚本执行，或你使用其他平台，可按下表复制到 Codex 用户目录。保留子目录结构，避免覆盖已有的同名文件。手动安装不需要修改系统的脚本执行策略。

| 仓库内的文件或目录 | 在 Codex 用户目录中的位置 |
| --- | --- |
| [skills/handoff](skills/handoff) | `skills/handoff/`，含 `SKILL.md` 和 `agents/openai.yaml` |
| [skills/resume-project](skills/resume-project) | `skills/resume-project/`，含 `SKILL.md` 和 `agents/openai.yaml` |
| [项目交接.md](prompts/项目交接.md) | `prompts/项目交接.md` |
| [项目接续.md](prompts/项目接续.md) | `prompts/项目接续.md` |

安装后，在支持自定义提示词的 Codex 桌面端重新打开应用，在空白输入框输入 `/prompts`。菜单中的 `prompts:` 由客户端添加。不同版本的菜单可能有差异，也可以直接输入表格中的 `$` 命令。

## 第一次使用

1. **在旧会话中交接。** 发送 `$handoff`。如果工作区包含多个工程，可以在命令后写明目标目录。检查生成的 `PROJECT_STATE.md`，尤其是用户约束、最后通过验证的版本和第一项待办。
2. **在新会话中核对。** 打开同一工程。如果只想查看进度，可以先发送下面这条消息。

   ```text
   $resume-project 只读核对交接文档与当前工程，告诉我哪些地方发生了变化。不要改文件或启动任务。
   ```

3. **继续执行。** 准备好推进工作时，发送 `$resume-project`。若工程目录有歧义，先选定目标。若某项操作有单独的恢复条件，接续时仍须满足该条件。

例如，交接文档记录“已生成输入，待导出 CSV”。新会话发现 CSV 已经存在，就先检查输入版本、列名和行数。验证通过后跳过导出，继续处理剩余任务。

## 交接文档会记录什么

- 项目目标、验收标准、用户要求、任务状态和具体断点。
- 关键文件、依赖、运行环境、参数、技术决策及其依据。
- 执行过的命令、测试范围、日志路径、失败尝试和待确认事项。
- 下一步的执行顺序、用过的 Skill、资料来源和可复制的接续提示词。
- 建模或仿真工程还会记录坐标系、场景和模型版本、接口、数据范围及校准情况。

这两个功能通过本地文件传递进度。换电脑时需一并带上工程、交接文档、附件和相关证据。模型只能依据可见对话和可访问的文件判断状态。分享交接文档前，请检查其中的本机路径、日志和项目数据。

## 卸载

只移除本次安装的两个 Skill 目录和两个提示词文件。如果安装前已有同名文件，请保留原有内容。工程里的 `PROJECT_STATE.md` 可以继续保留。
