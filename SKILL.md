---
name: one-page-explainer-infographic
description: Route and create Chinese one-page explainer infographics, formal architecture diagrams, and hybrid explainer-architecture visuals. Use when the user asks for 一图详解, 科普信息图, 技术信息图, 架构图, 系统架构, 平台架构, 拓扑图, AI网关, 算力中心, or wants a polished HTML/SVG/PNG visual with strict readability review.
---

# One Page Explainer Infographic

This skill is a **visual production router**. It decides whether the user needs:

1. a popular-science / "一图详解" explainer poster;
2. a formal system / platform / network architecture diagram;
3. a hybrid explainer-architecture diagram with a short interpretation panel plus a layered architecture map.

Default to **HTML/CSS/SVG as the source of truth**. Use raster AI image generation only for style exploration, not as the final editable master when Chinese text, tables, labels, or architecture nodes matter.

## Bundled Capabilities

This skill includes the architecture-diagram workflow as an embedded reference:

- Architecture workflow notes: `references/inherited-architecture-diagram/SKILL.md`
- Architecture HTML template: `resources/architecture-template.html`
- Optional Visio export workflow: `references/inherited-visio-diagram/SKILL.md`
- Optional Visio export script: `references/inherited-visio-diagram/scripts/make_visio.ps1`

Attribution: the bundled architecture-diagram reference is based on **Architecture Diagram Skill v1.1**, MIT License, authored by Cocoon AI. Keep this attribution when republishing or adapting the bundled reference.

The bundled Visio workflow is copied from the local `visio-diagram` skill. Before public release, confirm the provenance/license of this local skill and its scripts.

## Entry Router

Before drawing, classify the request.

### A. Explainer Poster

Use this route when the request is about:

- "什么是...", "一图详解...", "原理/来源/影响/方法/总结";
- technical education, public explanation, internal memo illustration, article illustration;
- comparison tables, concept cards, process chains, risk lists, method lists.

Typical output: 6-8 numbered modules on a 16:9 canvas.

### B. Formal Architecture Diagram

Use this route when the request contains or implies:

- `整体架构`, `系统架构`, `平台架构`, `技术架构`, `网络拓扑`, `部署架构`;
- gateways, schedulers, model layers, computing pools, security, observability, audit, data flows;
- more than 4 layers or more than 20 components;
- precise relationships between modules, links, policies, resources, or control loops.

Typical output: layered architecture map, grouped regions, clear arrows, legends, and summary cards. Do not cram it into a social-media style explainer grid.

### C. Hybrid Explainer-Architecture

Use this route when the user wants both "讲清楚" and "看架构".

Typical output: left-side explanation / right-side loop / central layered architecture. Keep it to 5-6 major layers and 12-20 visible nodes.

### Router Rule

If the request is ambiguous, show recommended style options with image previews and ask the user to choose. Do not silently choose a dense layout when the topic is architecture-heavy.

For architecture-heavy topics, route and style selection are part of quality control, not presentation polish. A previous failure pattern was treating a complex architecture request as a crowded explainer poster, then only fixing the sample image afterward. This skill must instead prevent that failure at the workflow level:

- classify architecture / hybrid / explainer before drawing;
- show style previews before drawing when style is not already fixed;
- reject overcrowded architecture layouts before rendering;
- use independent reviewer verdicts as a release gate, not as optional commentary.

## Style Options

When the user does not specify a style, recommend a small set of suitable styles with **both text and image previews**. Do not summarize the options without images, and do not force a fixed option list by route.

| Option | Name | Best for | Preview |
|---|---|---|---|
| 01 | White Explainer | 科普、一图详解、内参配图、公众号图 | `examples/style-options/outputs/01_white_explainer.png` |
| 02 | Light Architecture | 正式方案、科研报告、白底黑字黑框架构图 | `examples/style-options/outputs/02_light_architecture.png` |
| 03 | Dark Architecture | 技术发布、工程架构、网络安全/云平台图 | `examples/style-options/outputs/03_dark_architecture.png` |
| 04 | Hybrid Report | 既要讲清楚又要看架构的混合图 | `examples/style-options/outputs/04_hybrid_report.png` |

Style recommendation rules:

- Recommend 2-4 styles that fit the user's topic, audience, and medium. The table above is a starting library, not a fixed menu.
- Each recommended style must include: style name, one-sentence use case, tradeoff, and an image preview.
- Prefer bundled previews when they match the recommendation.
- If the best recommendation is not represented by a bundled preview, first generate a lightweight style mockup and show that image before asking the user to choose.
- For architecture-heavy topics, it is acceptable to recommend explainer or hybrid styles if the user says the audience needs help understanding the concept.
- Do not show irrelevant previews just because they exist in the library.

Ask in plain language:

```text
这个题目我判断可能有两种做法：
1. 科普型一图详解
2. 正式架构图
3. 解释+架构混合图
我建议下面几种风格。每种都附了预览图，你选一个我再正式画。
```

Then display the recommended previews as Markdown image tags. Use repository-relative image links in README/examples, and absolute local paths when answering inside the Codex app so the images actually render.

If the user has already chosen a route or style, do not ask again.

## Density Budget

Use these limits unless the user explicitly asks for a large wall chart.

### 1920x1080 Explainer Poster

- Modules: 6-8.
- Cards/nodes: 20 max; 12-16 preferred.
- Distinct labels: 35 max.
- Body text: 18px minimum.
- Table text: 21px minimum.
- Section tags: 23px minimum.
- Small cards: 12-22 Chinese characters per line; 2 lines max.

### 1920x1080 Architecture Diagram

- Major layers: 4-7.
- Nodes per layer: 3-5.
- Visible nodes: 24 max; 12-20 preferred.
- Node title: 18px minimum.
- Node subtitle: 14px minimum.
- Arrows must never cover text; draw arrows behind boxes or route them through blank lanes.

### Hard Fail

Restart or split the diagram when:

- any Chinese label needs to be smaller than 16px;
- the main message cannot be understood in 5 seconds at normal document/chat size;
- arrows, feedback loops, sidebars, and slogans compete for one reading path;
- the image is a screenshot of a PDF/browser/viewer instead of a clean exported PNG;
- labels are readable only after zooming in.

## Formal Architecture Quality Gate

Apply this gate to every `整体架构`, `系统架构`, `平台架构`, `网络拓扑`, C2, AI gateway, TokenOps, data mesh, command-and-control, or similar formal architecture request.

### 1. Route Fit

- If the user asks for architecture, do not output a social-media explainer poster.
- If the user asks for "一图详解" but the content is a real system topology, recommend a hybrid or a two-image package before drawing.
- If the output needs more than 7 layers or 24 visible nodes, split it or abstract it.

### 2. Style Preview Gate

When style is not explicit, the first user-facing response must include recommended styles with text and image previews.

Each recommended style must include:

- style name;
- why it fits this topic and audience;
- one tradeoff;
- a rendered preview image.

Do not proceed to final drawing from a plain text style list. Do not show irrelevant preview images merely because they are bundled.

### 3. Architecture Readability Gate

The image must pass a 5-second normal-size read:

- the viewer can identify the main layers;
- the viewer can identify the main data/control flow direction;
- arrows do not compete with labels;
- sidebars and bottom notes remain readable after insertion into chat, Word, or PPT;
- central nodes are grouped by function, not scattered as decorative cards.

For C2, command platform, AI gateway, data mesh, workflow, or operations diagrams, make closed-loop semantics explicit:

- show data / telemetry / events going up or inward;
- show tasks / policies / control going down or outward;
- show result / exception / evaluation returning to the data or governance loop.

### 4. Public-Source Boundary Gate

For named real products, vendors, organizations, standards, or projects:

- include a visible boundary statement when the diagram is an abstraction, for example: `公开资料归纳；非厂商官方架构图；非内部/涉密实现`;
- do not imply access to internal architecture, private deployment, classified design, or proprietary implementation unless the user supplied that source and explicitly allowed it;
- create a source/boundary record such as `prompts/03-[topic]-public-sources.md` listing public sources and marking abstracted items;
- if sources are not verified, label the output as conceptual and avoid official-sounding claims.

### 5. Reviewer Gate

The independent reviewer must explicitly check:

- route is correct;
- style matches the user's wording and audience;
- Chinese text is readable with no clipping, overlap, or mojibake;
- formal architecture outputs are not drifting into crowded explainer posters;
- layers, flow direction, and closed-loop logic are understandable in 5 seconds;
- public-source boundary and non-official / non-internal / non-sensitive statements are visible when required;
- sidebars, captions, legends, and bottom notes are readable;
- all blocking fixes are completed before any PASS is accepted.

If the reviewer returns `FAIL`, edit, rerender, inspect, and request review again. Do not mark a failed image as delivered by saying the issues are "minor" unless the reviewer explicitly returns `PASS`.

## Optional Visio Export Gate

For every Formal Architecture Diagram or Hybrid Explainer-Architecture output, after the PNG has passed self-inspection and independent review, ask the user whether they also want an editable Visio file.

Use this wording or equivalent:

```text
这张架构图已经通过 PNG 版验收。要不要我再按同一套层级和连线，生成一个原生可编辑的 Visio `.vsdx` 文件？需要本机安装 Microsoft Visio。
```

Do not ask this for ordinary explainer posters unless the user explicitly requests Visio.

If the user says yes:

1. Load `references/inherited-visio-diagram/SKILL.md`.
2. Run the Visio precheck from that skill:
   ```powershell
   try { (New-Object -ComObject Visio.Application).Quit(); 'OK' } catch { 'NO-VISIO' }
   ```
3. If the result is `NO-VISIO`, stop and tell the user that native `.vsdx` export requires desktop Microsoft Visio.
4. Convert the approved architecture into a Visio JSON spec:
   - keep the same title, layers, nodes, arrows, side notes, and boundary statement;
   - simplify dense text because Visio preview thumbnails are less readable than the HTML/PNG version;
   - use the same 16:9 structure unless the user asks for another page size;
   - keep Chinese fonts consistent with the Visio workflow: title `微软雅黑`, module text `黑体`, notes `宋体`.
5. Run:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File ".\references\inherited-visio-diagram\scripts\make_visio.ps1" -Spec "path\to\spec.json" -Out "path\to\diagram.vsdx"
   ```
6. Inspect the generated `*.preview.png` for layout only:
   - modules do not overlap;
   - connectors align with boxes;
   - main body occupies roughly 0.618 of the canvas;
   - no obvious clipping or off-page elements.
7. Tell the user that text fidelity should be finally checked in desktop Visio, because the preview PNG is based on the embedded thumbnail.

Visio export is an optional editable-file follow-up. It must not replace the primary HTML/SVG/PNG workflow unless the user asked specifically for `.vsdx`.

## Workflow

1. **Route**
   - Classify the request as Explainer, Architecture, or Hybrid.
   - If uncertain, show the style previews and ask.

2. **Define the information architecture**
   - For Explainer: conclusion, concept, source/object cards, comparison, process, methods, summary.
   - For Architecture: layers, components, flows, boundaries, governance/audit, legend.
   - For Hybrid: one short explanation column, one central architecture, one loop/summary column.

3. **Create reproducibility records**
   - Make `prompts/` and `outputs/`.
   - Save the prompt or design brief before generating:
     - `prompts/01-[topic]-route.md`
     - `prompts/02-[topic]-layout.md`

4. **Build HTML/SVG**
   - Use fixed `1920x1080` unless the user asks otherwise.
   - Use real HTML/SVG text for all Chinese labels.
   - Use inline SVG for icons, arrows, charts, and module linework.
   - For Chinese report diagrams, use white background, black text, black borders, and restrained blue accents unless a different style is chosen.
   - Use CSS grid or absolute SVG coordinates with explicit dimensions. Avoid layouts that depend on content height guessing.

5. **Render to PNG**
   - Use the bundled script:

```powershell
powershell -ExecutionPolicy Bypass -File ".\scripts\render_html_png.ps1" `
  -Html "path\to\visual.html" `
  -Out "path\to\outputs\visual.png" `
  -Width 1920 `
  -Height 1080
```

6. **Self inspect**
   - Open the PNG and check: no mojibake, no square boxes, no clipping, no overlap, no unreadable labels, no old screenshot chrome, no wrong style.
   - Rerender after every fix.
   - Only say "已查看确认" after viewing the actual PNG.

7. **Independent reviewer agent**
   - After image generation, ask an independent reviewer agent to act as a strict human reviewer.
   - The reviewer must not praise. It must produce a pass/fail verdict and concrete required fixes.
   - For new-user testing, publishing, installation, or formal delivery, this step is mandatory. If no independent reviewer agent is available, mark the output as **not approved for delivery** instead of replacing the review with local self-check.
   - Treat reviewer findings as workflow standards. If a repeated failure mode is found, update this skill or its test brief so future runs prevent the same issue, instead of only repairing the current sample image.

8. **Offer Visio export for architecture outputs**
   - If the final route is Formal Architecture or Hybrid and the reviewer verdict is `PASS`, ask whether the user wants an editable `.vsdx` version.
   - Use the bundled Visio workflow only after the user agrees.
   - Do not silently generate Visio files because they require desktop Visio and take longer.

Reviewer prompt:

```text
你是严格的人类图件评审。请只判断这张图能否交付，不要表扬。
检查：
1. 路由是否正确：架构题是否真的按正式架构图或混合架构图处理；
2. 风格是否匹配用户的文字、受众和使用场景；
3. 中文是否可读，是否有乱码、裁切、遮挡、重叠；
4. 层级、数据/控制流和闭环关系是否能在 5 秒内读懂；
5. 对真实产品/厂商/项目的公开来源边界、非官方、非内部、非涉密声明是否清楚；
6. 右侧说明、底部说明、图例、脚注是否仍可读；
7. 是否存在必须返工的阻断问题。
输出：
1. Verdict: PASS / FAIL
2. Blocking issues
3. Minor issues
4. Required fixes
```

## Common Pitfalls

- Treating architecture topics as explainer posters creates tiny text and crowded arrows.
- Pure AI image generation may look polished but often corrupts Chinese labels.
- Browser/PDF viewer screenshots are not final assets.
- More nodes do not mean more professional; architecture diagrams need hierarchy and paths.
- Dark and light design systems should not be mixed in one diagram.
- Fixing a single output without updating the skill/test gate allows the same failure to recur. Convert serious review feedback into explicit route, density, source-boundary, or reviewer rules.
- Native Visio export is not a PNG conversion. It must create editable boxes/arrows/text from a JSON spec; do not paste the rendered PNG into a `.vsdx`.

## Delivery

Return:

- route used;
- style option used;
- HTML source path;
- PNG path;
- reviewer verdict;
- source/boundary record path when the topic names a real product, vendor, public system, or project;
- whether Visio export was offered for architecture/hybrid outputs;
- VSDX path and preview PNG path if the user requested Visio export;
- any remaining caveats.

Do not publish, install, or overwrite the user's existing local skill unless the user explicitly approves.
