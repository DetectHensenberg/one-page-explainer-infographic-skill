---
name: one-page-explainer-infographic
description: Create Chinese "一图详解" / one-page explainer infographics and dense technical knowledge posters. Use when the user asks for 一图详解, 科普信息图, 技术信息图, knowledge poster, infographic comparison, or wants to compare AI-direct image generation with precise HTML/SVG layout for defense, engineering, policy, finance, or product topics.
---

# One Page Explainer Infographic

Create a 16:9 dense Chinese technical infographic as a controllable deliverable. Default to **HTML/CSS/SVG as the final source of truth** and use AI image generation only as a style reference or optional comparison.

## Default Decision

- For dense Chinese text, tables, formulas, numbered panels, or professional review: build **HTML/SVG**.
- For mood/style exploration: generate **AI-direct** image, then inspect it, but do not treat it as the editable final.
- Do not use Mermaid as the main tool for these posters; Mermaid is too rigid for multi-panel infographic layouts.
- Do not spawn subagents for ordinary poster production. Layout, rendering, and visual QA are sequential and benefit from one agent keeping the whole composition in view.

## Workflow

1. **Define the information architecture**
   - Convert the topic into 6-8 numbered modules.
   - Use a familiar "一图详解" grid: title bar, concept block, object/source cards, comparison table, process chain, risk/difficulty list, methods, summary.
   - Keep conclusion-oriented wording; one panel should tell the reader how to understand the topic.

2. **Create reproducibility records**
   - Make an output folder with `prompts/` and `outputs/`.
   - Save one prompt file before any image generation:
     - `prompts/01-infographic-[topic]-html-svg.md`
     - `prompts/02-infographic-[topic]-ai-direct.md` when comparing AI-direct.
   - Prompt files should list title, aspect ratio, palette, module names, required labels, and text-safety requirements.

3. **Build the HTML/SVG final**
   - Use fixed `1920x1080` canvas unless the user asks otherwise.
   - Use real HTML text for all Chinese labels, tables, formulas, captions, and legends.
   - Use inline SVG for icons, mini charts, arrows, radar scopes, process lines, and simple silhouettes.
   - Prefer a white background, dark navy title bar, blue section tags, teal accents, black body text, and visible borders for report/PPT use.
   - Use CSS grid with explicit row/column dimensions; avoid layouts that depend on content height guessing.
   - Keep generated raster imagery text-free if any raster background/icon is used.

4. **Render the HTML to PNG**
   - Prefer the bundled script:

```powershell
powershell -ExecutionPolicy Bypass -File "C:\Users\admin\.codex\skills\one-page-explainer-infographic\scripts\render_html_png.ps1" `
  -Html "path\to\poster.html" `
  -Out "path\to\outputs\poster.png" `
  -Width 1920 `
  -Height 1080
```

   - The script uses local Chrome/Edge headless with a temporary profile. It avoids relying on Playwright, which may appear installed but fail because `playwright-core` is missing.

5. **Generate the AI-direct comparison only when useful**
   - Use the native image generation backend when available.
   - Ask for a Chinese "一图详解" educational technical poster, but expect Chinese text, tables, formulas, and section labels to be less controllable than HTML/SVG.
   - Keep the original generated image path intact. Copy it only when needed for a project folder.

6. **Inspect before claiming success**
   - Open the generated PNG with image viewing.
   - Check: no Chinese mojibake or square boxes; no clipped bottom/top edges; no text overlap; no table row truncation; arrows/icons do not cover labels; all 6-8 modules are visible; title and section numbers are readable; content matches the requested topic.
   - If anything is clipped, reduce panel text density, table padding, module font size, chart height, or fixed grid row heights; rerender and inspect again.
   - Only say "已查看确认" after actually viewing the PNG.

## Common Pitfalls

- **Pure AI image generation looks good but is hard to edit.** Use it for style, not the final when wording matters.
- **First HTML render often clips dense panels.** Expect at least one compress-rerender-inspect loop.
- **PowerShell/Node tooling may mislead.** A module path existing does not mean its dependencies are usable.
- **Browser screenshot may silently fail without a temp profile.** Use `--user-data-dir` and verify the output file timestamp/size.
- **Dense posters need smaller type inside panels.** Do not use hero-size fonts in cards, tables, and process blocks.

## Delivery

Return both paths when comparing modes:

- HTML/SVG source path.
- Exported PNG path.
- AI-direct image path if generated.

Add a short recommendation: normally `HTML/SVG` for formal delivery, `AI-direct` for style exploration.
