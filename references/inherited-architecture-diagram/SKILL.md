---
name: architecture-diagram
description: Create polished dark-themed architecture diagrams as self-contained HTML+SVG files. Use when the user asks for system, infrastructure, cloud, security, or network topology diagrams.
---

# Architecture Diagram Skill

Create professional technical architecture diagrams as self-contained HTML files with inline SVG graphics and CSS styling.

> **Version 1.1** · MIT License · Authored by [Cocoon AI](mailto:hello@cocoon-ai.com)

## Design System

### Color Palette

Use these semantic colors for component types:

| Component Type | Fill (rgba) | Stroke |
|---------------|-------------|--------|
| Frontend | `rgba(8, 51, 68, 0.4)` | `#22d3ee` (cyan-400) |
| Backend | `rgba(6, 78, 59, 0.4)` | `#34d399` (emerald-400) |
| Database | `rgba(76, 29, 149, 0.4)` | `#a78bfa` (violet-400) |
| AWS/Cloud | `rgba(120, 53, 15, 0.3)` | `#fbbf24` (amber-400) |
| Security | `rgba(136, 19, 55, 0.4)` | `#fb7185` (rose-400) |
| Message Bus | `rgba(251, 146, 60, 0.3)` | `#fb923c` (orange-400) |
| External/Generic | `rgba(30, 41, 59, 0.5)` | `#94a3b8` (slate-400) |

### Palette Consistency

Every diagram must keep one coherent visual style. Before drawing, choose exactly one temperature mode and one luminance mode for the whole diagram:

- **Temperature mode:** either cool or warm. Do not mix cool and warm palettes as peer visual systems in the same diagram.
- **Luminance mode:** either dark or light. Do not mix dark-themed regions with light-themed regions in the same diagram.
- **Default:** use a cool dark technical style unless the user explicitly requests another style.

Apply the chosen mode consistently to the background, region boundaries, component fills, strokes, arrows, legends, cards, and annotation blocks.

Allowed modes:

| Mode | Use | Palette guidance |
|---|---|---|
| Cool dark | Default for technical, military, engineering, network, security, and system diagrams | Navy/slate background; cyan, blue, teal, emerald, violet accents; muted cool-gray text. |
| Warm dark | Use only when the user asks for warmer, command-center, amber, alert, or industrial visuals | Deep brown/slate background; amber, orange, rust, rose accents; muted warm-gray text. |
| Cool light | Use only when the user asks for a light report or print-friendly diagram | White or very light blue-gray background; blue, cyan, teal accents; dark cool-gray text. |
| Warm light | Use only when the user asks for a light warm report, tender, or management diagram | Warm white background; amber, rust, muted red accents; dark warm-gray text. |

Hard rules:

- Do not combine cool blue/cyan/teal systems with warm orange/amber/brown systems as equally dominant categories.
- Do not place a dark technical section inside a light report diagram, or a light office-style section inside a dark technical diagram.
- If multiple categories need separation, vary shape, line style, opacity, numbering, or grouping within the selected palette instead of switching temperature.
- One small exception color is allowed only for warnings, blockers, or destructive flows; keep it under about 10% of the visual area and do not use it as a peer category color.
- Text contrast may be high for readability, but high-contrast text does not make a light/dark mixed theme acceptable.

### Typography

Use JetBrains Mono for all text (monospace, technical aesthetic):
```html
<link href="https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@400;500;600;700&display=swap" rel="stylesheet">
```

Font sizes: 12px for component names, 9px for sublabels, 8px for annotations, 7px for tiny labels.

For Chinese document, internal memo, solution, PPT, or report diagrams, the Chinese document typography rule overrides the default monospace aesthetic:

- Main diagram title: **bold Microsoft YaHei**.
- Ordinary text, module titles, table headers, node labels, and body labels: **SimHei**.
- Explanatory notes, footnotes, and small annotation text: **SimSun**.
- In CSS/SVG, express this explicitly with `font-family: "Microsoft YaHei"` for titles, `font-family: SimHei` for ordinary diagram text, and `font-family: SimSun` for notes.

### Golden Ratio Readability

Use the golden ratio only as a canvas-level visual QA rule:

- **Canvas composition:** the visible non-blank diagram content should occupy about `0.618` of the overall SVG/canvas area, leaving about `0.382` as purposeful negative space. Avoid diagrams that are either cramped or mostly empty.
- **Text inside boxes:** do not enforce any text-area ratio target inside component boxes, module boxes, callouts, legend items, cards, or nodes.
- **No collision:** text must remain readable, aligned, and fully inside its container; it must not overlap other text, borders, icons, arrows, or neighboring boxes.

### Visual Elements

**Chinese document text-frame linework:** For Chinese document/report/PPT diagrams, text boxes, module boxes, node boxes, table cell borders, and major dividers must use black strokes with `stroke-width >= 1.5px`. Do not use pale gray hairlines, faint dividers, or low-contrast borders for text frames. Auxiliary connectors may be visually lighter only when they do not define a text box and do not obstruct labels.

**Background:** `#020617` (slate-950) with subtle grid pattern:
```svg
<pattern id="grid" width="40" height="40" patternUnits="userSpaceOnUse">
  <path d="M 40 0 L 0 0 0 40" fill="none" stroke="#1e293b" stroke-width="0.5"/>
</pattern>
```

**Component boxes:** Rounded rectangles (`rx="6"`) with 1.5px stroke, semi-transparent fills.

**Security groups:** Dashed stroke (`stroke-dasharray="4,4"`), transparent fill, rose color.

**Region boundaries:** Larger dashed stroke (`stroke-dasharray="8,4"`), amber color, `rx="12"`.

**Arrows:** Use SVG marker for arrowheads:
```svg
<marker id="arrowhead" markerWidth="10" markerHeight="7" refX="9" refY="3.5" orient="auto">
  <polygon points="0 0, 10 3.5, 0 7" fill="#64748b" />
</marker>
```

**Arrow z-order:** Draw connection arrows early in the SVG (after the background grid and before any component/module/text boxes) so they render behind component boxes. SVG elements are painted in document order, so arrows drawn first will appear behind shapes drawn later. If a connection line crosses a text box or module box, the box and its text must remain on top and visually mask the line; never let arrows or lines obscure labels.

**Masking arrows behind transparent fills:** Since component boxes use semi-transparent fills (`rgba(..., 0.4)`), arrows behind them will show through. To fully mask arrows, draw an opaque background rect (e.g., `fill="#0f172a"`) at the same position before drawing the semi-transparent styled rect on top:
```svg
<!-- Opaque background to mask arrows -->
<rect x="X" y="Y" width="W" height="H" rx="6" fill="#0f172a"/>
<!-- Styled component on top -->
<rect x="X" y="Y" width="W" height="H" rx="6" fill="rgba(76, 29, 149, 0.4)" stroke="#a78bfa" stroke-width="1.5"/>
```

**Auth/security flows:** Dashed lines in rose color (`#fb7185`).

**Message buses / Event buses:** Small connector elements between services. Use orange color (`#fb923c` stroke, `rgba(251, 146, 60, 0.3)` fill):
```svg
<rect x="X" y="Y" width="120" height="20" rx="4" fill="rgba(251, 146, 60, 0.3)" stroke="#fb923c" stroke-width="1"/>
<text x="CENTER_X" y="Y+14" fill="#fb923c" font-size="7" text-anchor="middle">Kafka / RabbitMQ</text>
```

### Spacing Rules

**CRITICAL:** When stacking components vertically, ensure proper spacing to avoid overlaps:

- **Standard component height:** 60px for services, 80-120px for larger components
- **Minimum vertical gap between components:** 40px
- **Inline connectors (message buses):** Place IN the gap between components, not overlapping

**Example vertical layout:**
```
Component A: y=70,  height=60  → ends at y=130
Gap:         y=130 to y=170   → 40px gap, place bus at y=140 (20px tall)
Component B: y=170, height=60  → ends at y=230
```

**Wrong:** Placing a message bus at y=160 when Component B starts at y=170 (causes overlap)
**Right:** Placing a message bus at y=140, centered in the 40px gap (y=130 to y=170)

### Legend Placement

**CRITICAL:** Place legends OUTSIDE all boundary boxes (region boundaries, cluster boundaries, security groups).

- Calculate where all boundaries end (y position + height)
- Place legend at least 20px below the lowest boundary
- Expand SVG viewBox height if needed to accommodate

**Example:**
```
Kubernetes Cluster: y=30, height=460 → ends at y=490
Legend should start at: y=510 or below
SVG viewBox height: at least 560 to fit legend
```

**Wrong:** Legend at y=470 inside a cluster boundary that ends at y=490
**Right:** Legend at y=510, below the cluster boundary, with viewBox height extended

### Layout Structure

1. **Header** - Title with pulsing dot indicator, subtitle, and export toolbar
2. **Main SVG diagram** - Contained in rounded border card
3. **Summary cards** - Grid of 3 cards below diagram with key details
4. **Footer** - Minimal metadata line

### Architecture Layering Convention

For software architecture diagrams, default to the common systems-engineering layout where higher-level user-facing capabilities appear at the top and lower-level physical infrastructure appears at the bottom:

- **Top layers:** user interface, operator/administrator interaction, application workflows, dashboards, command surfaces.
- **Middle layers:** application services, orchestration, domain models, APIs, data processing, message buses, databases.
- **Bottom layers:** physical entities and infrastructure such as sensors, vehicles, robots, servers, switches, edge nodes, network links, racks, devices, and external equipment.

Use upward arrows for data aggregation/telemetry flowing from physical infrastructure toward applications and UI. Use downward arrows, often dashed or differently colored, for commands, control, policy, configuration, or tasking flows returning from the application/UI layers to lower-level services and physical entities. Only invert this convention when the user explicitly requests another reading direction or when the domain's established notation requires it.

### Export Toolbar (built-in)

Every diagram ships with a single unobtrusive `⋯` toggle in the header. Click it to reveal three buttons — 📋 Copy (high-DPI PNG to clipboard, scale: 2), 🖼️ PNG (high-DPI PNG download), 📄 PDF (PNG embedded in a one-page PDF via jsPDF). The toolbar collapses back to the icon by default so it doesn't clutter the diagram. All three formats use the same html2canvas capture (with the toolbar excluded and 32px padding around the content), so PDF preserves the dark theme without going through the browser's print dialog.

When generating a new diagram, keep these intact in the template:
- The two CDN scripts in `<head>` (pinned versions, with Subresource Integrity hashes and `crossorigin="anonymous"`):
  - `https://cdn.jsdelivr.net/npm/html2canvas@1.4.1/dist/html2canvas.min.js` — `integrity="sha384-ZZ1pncU3bQe8y31yfZdMFdSpttDoPmOZg2wguVK9almUodir1PghgT0eY7Mrty8H"`
  - `https://cdn.jsdelivr.net/npm/jspdf@2.5.2/dist/jspdf.umd.min.js` — `integrity="sha384-en/ztfPSRkGfME4KIm05joYXynqzUgbsG5nMrj/xEFAHXkeZfO3yMK8QQ+mP7p1/"`
  - SRI ensures generated diagrams are tamper-resistant against CDN compromise. Do not modify the hashes; if the version is bumped, the new hash must be computed fresh.
- `id="report-container"` on the outermost `.container` div (this is what gets captured)
- `.toolbar` markup with `.toolbar-actions` (collapsed by default) and `.toolbar-toggle` (the `⋯` button)
- `.toolbar` CSS + `@media print { .toolbar { display: none !important; } }`
- `copyAsImage()`, `downloadPNG()`, and `downloadPDF()` script before `</body>`, all using `getBoundingClientRect()` + `html2canvas(document.body, { x, y, width, height, ignoreElements })` to capture a precise rect with breathing room and no toolbar

Caveats: clipboard API needs a user gesture and a secure context (https/file/localhost). SVG `<foreignObject>` renders inconsistently in html2canvas — stick to plain `<svg>` shapes and `<text>`. Bump `scale: 2` to `3` or `4` for higher-res output.

### Component Box Pattern

```svg
<rect x="X" y="Y" width="W" height="H" rx="6" fill="FILL_COLOR" stroke="STROKE_COLOR" stroke-width="1.5"/>
<text x="CENTER_X" y="Y+20" fill="white" font-size="11" font-weight="600" text-anchor="middle">LABEL</text>
<text x="CENTER_X" y="Y+36" fill="#94a3b8" font-size="9" text-anchor="middle">sublabel</text>
```

### Info Card Pattern

```html
<div class="card">
  <div class="card-header">
    <div class="card-dot COLOR"></div>
    <h3>Title</h3>
  </div>
  <ul>
    <li>• Item one</li>
    <li>• Item two</li>
  </ul>
</div>
```

## Template

Copy and customize the template at `resources/template.html`. Key customization points:

1. Update the `<title>` and header text
2. Modify SVG viewBox dimensions if needed (default: `1000 x 680`)
3. Add/remove/reposition component boxes
4. Draw connection arrows between components
5. Update the three summary cards
6. Update footer metadata

## Output

Always produce a single self-contained `.html` file with:
- Embedded CSS (no external stylesheets except Google Fonts)
- Inline SVG (no external images)
- No JavaScript required (pure CSS animations)

The file should render correctly when opened directly in any modern browser. The export toolbar uses two CDN scripts (html2canvas and jsPDF) — no other JavaScript dependencies.
