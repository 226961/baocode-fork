# Issue 草稿

## Title

```text
feat(chat): add tree-style visualization for expanded step folds
```

## Body

```markdown
### Problem

When a `StepsFoldLine` is expanded in the chat history, its child steps are currently rendered as a flat list on the same left edge as normal conversation content. Commands, file reads, searches, skills, MCP calls, browser actions, thinking steps, and failures do not have a consistent visual hierarchy.

This makes it difficult to tell which items belong to the expanded step group, where the group ends, and what kind of action each item represents. The problem is especially visible when a turn contains assistant text or a background command between two groups of steps.

在聊天历史中展开 `StepsFoldLine` 后，命令、文件读取、搜索、技能、MCP、浏览器操作、思考和失败步骤目前都与普通对话内容平铺在同一列，缺少清晰的层级关系。用户很难快速判断哪些步骤属于当前折叠组、折叠组在哪里结束，以及每一步的类型和失败状态。

### Proposal

Keep the existing `StepFolds` grouping and execution behavior unchanged, and add a focused visual treatment for the expanded step group:

1. Draw a subtle 1px vertical rail under the parent fold icon and indent the children consistently along the rail.
2. Keep assistant text, plan cards, user questions, and standalone background commands outside the rail at the main chat column.
3. Use a consistent 16px BaoCode step icon family for the fold header and child steps:
   - command execution;
   - background command;
   - file reading;
   - search and grep;
   - directory listing;
   - skills and built-in tools;
   - MCP and external connections;
   - web and browser actions;
   - failed or timed-out steps.
4. Keep child rows compact: show the icon and a single-line description or command preview by default. Clicking a child still opens its existing command, output, result, or detail body in place.
5. Keep the fold header chevron visible so the expanded/collapsed state is discoverable without hovering.
6. Use existing theme colors and BaoCode widgets so the rail and icons work in light and dark themes.

保持现有 `StepFolds` 合组规则和执行逻辑不变，仅优化展开后的视觉层级：

1. 在父级折叠图标正下方绘制浅色 1px 竖线，所有子步骤沿竖线统一缩进。
2. 中途助手正文、计划卡片、用户问题和独立后台命令仍留在主聊天列，不纳入竖线。
3. 使用统一的 16px BaoCode 专属步骤图标，区分命令、后台命令、读文件、搜索、列目录、技能/工具、MCP、网页/浏览器和失败/超时。
4. 子步骤默认只显示图标与单行描述或命令预览；点击后继续使用现有交互展开原始命令、输出、结果或详情。
5. 父级折叠行始终显示展开/收起箭头。
6. 复用现有主题颜色和 BaoCode 自有组件，兼容浅色和深色主题。

### Scope

The change is limited to the chat presentation layer. It should not change:

- step grouping rules or execution semantics;
- command output, result, copy, file-open, stop, or background actions;
- persistence or conversation data formats;
- kernel translators or provider protocols;
- the existing distinction between regular steps and standalone background work.

Expected implementation areas:

- `lib/chat/chat_history_view.dart`: place expanded step children in the tree rail.
- `lib/chat/step_folds.dart`: expose only the existing row boundary needed by the rail.
- `lib/chat/widgets/bao_step_icons.dart`: define the BaoCode icon family and tree rail widget.
- `lib/chat/widgets/command_step.dart`: show command icons and failure/timeout state in the compact row.
- `lib/chat/widgets/fold_line.dart`: add the parent fold icon and persistent chevron.
- `lib/chat/widgets/step_header.dart`: support the compact tree-row presentation without breaking existing rows.
- `lib/chat/widgets/tool_call_row.dart`: use the same icon and compact presentation for tool steps.
- `test/chat/fold_view_test.dart`: cover indentation/tree-rail presence and failure presentation.

An unrelated data-directory change must remain outside this feature and outside the pull request.

### Acceptance criteria

- Opening a `StepsFoldLine` produces one continuous, subtle vertical rail for its visible child steps.
- Child steps are visually indented, while assistant text and standalone background commands remain aligned to the main chat column.
- Commands and tool calls show the appropriate BaoCode icon without losing their current labels or actions.
- Failed or timed-out steps are visually distinguishable and still open to their original output.
- Closing the fold removes the child rows and the rail through the existing fold animation.
- Existing step-fold, command, output, file-open, copy, and background-task behavior remains unchanged.
- Related chat widget tests pass, and the change is formatted and analyzable with the project’s normal checks.

### Design reference

The intended visual language is a compact tree similar to the execution history shown by Codex: a parent summary, a faint vertical rail, indented child rows, and small type-specific icons. The implementation should retain BaoCode’s own stepped/chamfered icon language, rather than copying another product’s assets.
```
