# One Page Explainer Infographic Skill

面向中文技术写作的 Codex Skill：把一个复杂主题做成 **“一图详解”信息图**。

它的核心判断很简单：

- 纯 AI 直出适合找风格，但中文、表格、公式和小字不可控。
- 正式交付应使用 HTML/CSS/SVG 固定画布，把文字、表格、图标和小图表全部做成可复核、可修改的源文件。

## What It Does

Use this skill when you want:

- 一图详解
- 科普型技术信息图
- 技术知识海报
- 方案/PPT/内参配图
- AI 直出版 vs HTML/SVG 精确排版版对比

Typical topics:

- 反无人机系统
- 卫星互联网无人机指挥调度
- AI 赋能无人作战
- 战术云 / 指挥控制平台
- 雷达、通信、低空经济、军贸方案等技术主题

## Why HTML/SVG First

Dense Chinese infographics need stable layout:

- Chinese text must not turn into乱码 or方框.
- Tables must not be clipped.
- Section labels must stay readable.
- Formulas, legends, arrows, and icons must not overlap.
- Reviewers often ask to change one word or one table cell.

HTML/SVG keeps the poster editable. AI-generated images are useful for visual direction, but not ideal as the final source of truth.

## Included Files

```text
SKILL.md
scripts/
  render_html_png.ps1
examples/
  counter-uav/
    counter_uav_html_svg.html
    outputs/counter_uav_html_svg.png
    prompts/*.md
```

## Example

![一图详解：反无人机系统](examples/counter-uav/outputs/counter_uav_html_svg.png)

## Render HTML To PNG

```powershell
powershell -ExecutionPolicy Bypass -File ".\scripts\render_html_png.ps1" `
  -Html ".\examples\counter-uav\counter_uav_html_svg.html" `
  -Out ".\examples\counter-uav\outputs\counter_uav_html_svg.png" `
  -Width 1920 `
  -Height 1080
```

The script uses local Chrome or Edge headless screenshot. It creates a temporary browser profile and verifies that the PNG was actually created.

## Install Locally

From this repository root:

```powershell
$target = "$env:USERPROFILE\.codex\skills\one-page-explainer-infographic"
New-Item -ItemType Directory -Force -Path $target | Out-Null
Copy-Item -Recurse -Force .\SKILL.md, .\scripts $target
```

Restart Codex after installation.

## Suggested Prompt

```text
做一张“一图详解：反无人机系统”，同时生成 AI 直出版和 HTML/SVG 精确排版版，我要对比。
```

For formal work, use the HTML/SVG result as the editable master.
