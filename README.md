# One Page Explainer Infographic Skill

面向中文技术写作的 Codex Skill：把视觉任务先路由，再生成可编辑、可复核的 HTML/SVG/PNG 图件。

它现在不只是“一图详解”：

- 科普型一图详解
- 正式系统/平台/网络架构图
- 解释 + 架构混合图

正式交付默认使用 HTML/CSS/SVG 固定画布，避免纯 AI 生图带来的中文乱码、小字不可控、表格裁切和后期不可改问题。

## What It Does

Use this skill when you want:

- 一图详解
- 科普信息图
- 技术知识海报
- 方案/PPT/内参配图
- 系统架构图、平台架构图、网络拓扑图
- AI 直出版 vs HTML/SVG 精确排版版对比

## Router

The skill first classifies the request:

- **Explainer Poster**: concept, source, principle, influence, method, summary.
- **Formal Architecture Diagram**: system architecture, platform architecture, gateway, scheduler, computing pool, security, observability, audit, topology.
- **Hybrid Report Diagram**: one image that explains the idea while preserving layered architecture.

If the route or style is unclear, the skill should recommend 2-4 suitable styles with **both text and images**, then ask the user which one they prefer.

Style preview behavior:

- The bundled previews are a style library, not a rigid route menu.
- The agent should recommend styles based on topic, audience, medium, and user wording.
- Every recommended style must include a short text explanation and a preview image.
- If none of the bundled previews matches the best recommended style, the agent should first generate a lightweight style mockup, then show it to the user.
- Do not show all four previews by default. Irrelevant previews make style selection harder.

## Formal Architecture Quality Gate

This repository now treats architecture failures as workflow failures, not just one-off image defects. If a generated architecture diagram is crowded, lacks style previews, hides tiny labels, or misses a public-source boundary, the fix must be reflected in the skill/test gate before the package is considered ready.

For every formal architecture diagram, the producing agent must verify:

- architecture requests are routed to **Formal Architecture** or **Hybrid**, not a crowded explainer poster;
- style selection includes text + preview images before drawing when the user has not fixed a style;
- layers, data/control flows, and closed-loop logic are readable in 5 seconds at normal size;
- right-side panels, bottom notes, legends, and captions remain readable after insertion into chat, Word, or PPT;
- named real products, vendors, standards, or projects include a visible boundary statement such as `公开资料归纳；非厂商官方架构图；非内部/涉密实现`;
- public-source and abstraction notes are saved in a reproducibility record, for example `prompts/03-[topic]-public-sources.md`;
- an independent reviewer agent returns `PASS` before formal delivery, testing, installation, or publishing.

If the reviewer returns `FAIL`, the output is not deliverable. The producer must edit, rerender, inspect, and review again.

## Bundled Architecture Capability

The repository includes the architecture-diagram workflow as an embedded reference, so users do not need a separate local `architecture-diagram` skill.

```text
references/inherited-architecture-diagram/SKILL.md
resources/architecture-template.html
```

Attribution: the bundled architecture reference is based on **Architecture Diagram Skill v1.1**, MIT License, authored by Cocoon AI. Keep this attribution when republishing or adapting it.

## Optional Visio Export

For formal architecture or hybrid architecture outputs, the skill should ask after PNG review passes:

```text
这张架构图已经通过 PNG 版验收。要不要我再按同一套层级和连线，生成一个原生可编辑的 Visio `.vsdx` 文件？需要本机安装 Microsoft Visio。
```

The Visio workflow is bundled here:

```text
references/inherited-visio-diagram/SKILL.md
references/inherited-visio-diagram/scripts/make_visio.ps1
references/inherited-visio-diagram/assets/example_spec.json
references/inherited-visio-diagram/references/com-pitfalls.md
```

Visio export is optional and only runs after the user agrees. It must generate native editable Visio shapes from a JSON spec; it must not paste the PNG into a `.vsdx`.

Before public release, confirm the provenance/license of the bundled local `visio-diagram` skill and script.

## Style Options

These PNG previews are bundled with the skill and can be shown before generation:

| Option | Name | Best for |
|---|---|---|
| 01 | White Explainer | 科普、一图详解、公众号、内参解释图 |
| 02 | Light Architecture | 白底黑字黑框、科研报告、正式方案 |
| 03 | Dark Architecture | 技术发布、工程架构、云平台、安全体系 |
| 04 | Hybrid Report | 既要讲清楚又要看架构的混合图 |

### 01 White Explainer

![01 White Explainer](examples/style-options/outputs/01_white_explainer.png)

### 02 Light Architecture

![02 Light Architecture](examples/style-options/outputs/02_light_architecture.png)

### 03 Dark Architecture

![03 Dark Architecture](examples/style-options/outputs/03_dark_architecture.png)

### 04 Hybrid Report

![04 Hybrid Report](examples/style-options/outputs/04_hybrid_report.png)

## Included Files

```text
SKILL.md
README.md
scripts/
  render_html_png.ps1
  generate_style_options.ps1
  render_style_options.ps1
  install_local.ps1
resources/
  architecture-template.html
references/
  inherited-architecture-diagram/SKILL.md
  inherited-visio-diagram/SKILL.md
  inherited-visio-diagram/scripts/make_visio.ps1
examples/
  counter-uav/
  style-options/
tests/
  new-user-test-brief.md
```

## Render Style Options

```powershell
powershell -ExecutionPolicy Bypass -File ".\scripts\generate_style_options.ps1"
powershell -ExecutionPolicy Bypass -File ".\scripts\render_style_options.ps1"
```

## Render Any HTML To PNG

```powershell
powershell -ExecutionPolicy Bypass -File ".\scripts\render_html_png.ps1" `
  -Html ".\examples\style-options\02_light_architecture.html" `
  -Out ".\examples\style-options\outputs\02_light_architecture.png" `
  -Width 1920 `
  -Height 1080
```

The render script uses local Chrome or Edge headless screenshot. It creates a temporary browser profile and verifies that the PNG was actually created.

## Install Locally

Use this only after reviewing the skill:

```powershell
powershell -ExecutionPolicy Bypass -File ".\scripts\install_local.ps1"
```

Restart Codex after installation.

## New User Test

Before publishing or installing as the main local skill, run a fresh-user test with:

```text
tests/new-user-test-brief.md
```

The test verifies that architecture topics route to architecture or hybrid diagrams, explainer topics route to explainer posters, and the bundled architecture workflow does not depend on private local paths.

## Review Rule

After image generation, the producing agent must ask an independent reviewer agent to act as a strict human reviewer. For new-user testing, publishing, installation, or formal delivery, this step is mandatory. If no independent reviewer agent is available, the output is not approved for delivery.

The reviewer must return:

```text
Verdict: PASS / FAIL
Blocking issues
Minor issues
Required fixes
```

The reviewer must specifically check route fit, style fit, text readability, architecture-vs-explainer drift, 5-second layer/flow comprehension, public-source boundary wording, bottom/sidebar readability, and whether required fixes were actually applied.

Do not publish, install, or overwrite an existing local skill until the user approves the test result.
