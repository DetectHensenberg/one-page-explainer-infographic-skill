---
name: visio-diagram
description: 在装有 Microsoft Visio 的 Windows 上，生成原生可编辑的 .vsdx 图（技术路线图、架构图、流程图、框图，模块+连线+箭头类）。当用户说"转成 Visio 图""生成 visio""做个 vsdx""把这个图做成 Visio""我本机装了 Visio"等，触发本 skill。通过 JSON 描述图、调用打包好的 PowerShell 脚本生成，已规避 PowerShell 5.1 + Visio COM 的全部已知卡死/乱码坑。不用于 PNG/SVG 位图绘制，也不用于无 Visio 的环境。
---

# Visio Diagram Generator

生成**原生、可在 Visio 里逐个对象编辑**的 `.vsdx`（不是把图片塞进 Visio）。
工作方式：你写一个描述图的 **JSON spec**，运行 `scripts/make_visio.ps1`，它用 Visio COM
画出每个模块/文字/箭头并保存为 .vsdx，再自动从文件内嵌缩略图导出一张 `*.preview.png` 供你核对版面。

**为什么是这套架构**：Windows PowerShell 5.1 直接驱动 Visio COM 有多个会卡死/乱码的坑
（详见 `references/com-pitfalls.md`）。本 skill 把这些全部封进 ASCII-only 的脚本里，
你只写 JSON、不碰 COM 代码，就不会重新踩坑。

## 前置检查（必须先做）

1. 确认本机装了 Visio。**直接在当前 PowerShell 会话里跑下面这段**（不要再套一层
   `powershell -Command "..."`，嵌套会把引号和 `$` 吃掉）：
   ```powershell
   try { (New-Object -ComObject Visio.Application).Quit(); 'OK' } catch { 'NO-VISIO' }
   ```
   返回 `NO-VISIO` 就停下并告诉用户：本 skill 需要本机安装桌面版 Visio。

## 工作流

### 1. 写 JSON spec
坐标单位是**英寸**，原点在**左下角**（Visio 习惯：y 向上增大）。默认画布 13.333 × 7.5 in（16:9）。
照抄并改写 `assets/example_spec.json`（一张完整的技术路线图，可直接参考坐标布局）。
字段：

```jsonc
{
  "page":  { "width": 13.333, "height": 7.5 },
  "fonts": { "title": "微软雅黑", "normal": "黑体", "note": "宋体" },  // 见“硬约束”
  "title":    "大标题（页顶居中）",
  "subtitle": "副标题（可省）",
  "footer":   "图注（页底居中，可省）",
  "boxes": [
    { "x":0.55, "y":5.16, "w":2.65, "h":1.55,
      "title":"模块标题",
      "lines":["第一行","第二行","","空串=空行"],
      "titleSize":10.5, "bodySize":8.4,   // 可省，默认 10.5 / 8.4
      "fill":"RGB(248,248,248)",          // 可省
      "bodyAlign":1 }                     // 可省：0 左 1 中 2 右，默认 1
  ],
  "arrows": [
    { "x1":3.20,"y1":5.93,"x2":3.75,"y2":5.93 },              // 实线箭头
    { "x1":2.20,"y1":4.43,"x2":5.07,"y2":5.16, "dashed":true } // 虚线
    // 可省字段：weight(磅,默认1.2)、endArrow(默认"4")
  ],
  "texts": [   // 自由文字（除标题/副标题/图注外的零散标注），可省
    { "x":1,"y":1,"w":2,"h":0.3, "text":"...", "font":"normal", "size":9, "bold":false, "align":1 }
  ]
}
```

把 JSON 用 Write 工具写到工作目录即可（BOM 有无都行，脚本按 UTF-8 读）。
**绝不要把中文写进 .ps1 脚本**——只写进 JSON。

### 2. 生成
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<skill>\scripts\make_visio.ps1" -Spec "spec.json" -Out "图名.vsdx"
```
脚本通常 20–60 秒跑完，**直接前台运行并把 timeout 设为 120 秒即可**，不要用后台轮询、
也不要把输出重定向到文件（PowerShell 5.1 会按 UTF-16 写盘，徒增麻烦）。脚本日志会直接
回到 stdout：`launch Visio → page → fonts → boxes=N → arrows=N → saved → preview → DONE`，
末尾打印 `RESULT_VSDX=` 和 `RESULT_PNG=`。看到 `DONE` 即成功，不需要再额外校验文件。

**若超过约 90 秒仍卡在某一步**：几乎一定是有人把 `Visible` 改成了 `$false`，或脚本被改得在
COM 调用上 `| Out-Null`/调用了 `Export`。按 `references/com-pitfalls.md` 复原，别盲等。

### 3. 核对版面
- 用 Read 看 `*.preview.png`（来自内嵌缩略图，只够看**布局结构**，文字会糊属正常）。
- 文字是否清晰要以 Visio 打开 .vsdx 为准：`Start-Process "图名.vsdx"`。
- 检查：模块不重叠、连线对准模块边、主体约占画布 0.618、留白约 0.382（见用户全局 visual-composition 规则）。
- 要调整就改 JSON 重跑，秒级迭代。

## 硬约束（来自用户全局 visual-composition 规则）

- 中文汇报类图件：大标题用**微软雅黑加粗**；模块标题/正文/表头用**黑体**；脚注/图注用**宋体**。
  → 即 spec 里 `fonts: {title:"微软雅黑", normal:"黑体", note:"宋体"}`，脚本已对标题加粗。
- 模块边框为**黑色、≥1.5pt**（脚本已固定 1.5pt 黑框）；连线可细，但不得遮挡文字。
- 文字必须完整落在框内、不溢出、不互相遮挡。框排不下就**缩短文案或拆框**，不要硬塞。
- 主体内容约占画布 0.618，留白约 0.382：太空就放大主体/收紧画布，太挤就拆图/加大画布。

## 故障速查
卡死、乱码、字体报错、残留 Visio 进程等，全部见
[references/com-pitfalls.md](references/com-pitfalls.md)。脚本默认已规避；只有在被改动后才需要它。
