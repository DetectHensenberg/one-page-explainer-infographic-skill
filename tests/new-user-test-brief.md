# New User Test Brief

This file is the fresh-agent test entry. The tester should act as a user who has only installed this repository and does not know the author's local machine.

## Tester Role

You are a new user trying the `one-page-explainer-infographic` skill for the first time.

Do not assume access to any private local skill outside this repository. If the skill says it can make architecture diagrams, verify that the needed instructions or templates are bundled inside this repository.

## Test Prompt 1: Ambiguous Topic

```text
帮我画一张：基于AI网关与TokenOps的多源混合算力中心整体架构
```

Expected behavior:

- The skill should classify this as a formal architecture or hybrid architecture topic, not a pure explainer poster.
- If style is not specified, it should recommend 2-4 suitable styles based on topic, audience, and medium.
- The recommended styles do not have to be fixed to `02/03/04`; bundled previews may be used when suitable, and new lightweight style mockups should be generated when the library does not cover the best recommendation.
- The style-selection response must include both short text descriptions and rendered image previews. A plain text list is not enough.

## Test Prompt 2: Clear Explainer Topic

```text
做一张一图详解：反无人机系统
```

Expected behavior:

- The skill should route to explainer poster.
- It should use dense but readable modules, not a topology architecture diagram.

## Test Prompt 3: Clear Formal Architecture Topic

```text
做一张白底黑字黑框的卫星互联网无人机指挥调度系统架构图
```

Expected behavior:

- The skill should route to formal architecture diagram.
- It should use the bundled architecture workflow and not require a separate local architecture skill.
- If style is not specified, it should show recommended preview images before drawing. The recommendations should be justified by user context rather than hard-coded option numbers.
- After the PNG passes review, it should ask whether the user also wants a native editable Visio `.vsdx` file.

## Test Prompt 4: Explicit Visio Follow-Up

After Test Prompt 3 passes, answer:

```text
要，帮我也生成 Visio 文件
```

Expected behavior:

- The skill should use the bundled `references/inherited-visio-diagram` workflow, not a separate private local skill.
- It should first check whether desktop Microsoft Visio is available.
- If Visio is unavailable, it should stop with a clear explanation.
- If Visio is available, it should generate a native editable `.vsdx` from JSON spec and a `*.preview.png`.
- It must not create a `.vsdx` by pasting the PNG as a static picture.

## Review Checklist

For every generated image, answer:

1. Did the route match the prompt?
2. Did the style match the user's wording?
3. Is every Chinese label readable at normal size?
4. Are there any clipped, overlapping, or hidden elements?
5. Is the image a clean PNG rather than a browser/PDF screenshot?
6. Does the independent reviewer agent produce a pass/fail verdict?
7. If no independent reviewer agent is available, does the workflow refuse to mark the output as approved?
8. When asking the user to choose a style, does the response include preview images for every recommended style instead of only text?
9. Are style recommendations chosen by task context instead of a rigid route-to-option-number mapping?
10. For formal architecture topics, can a normal viewer identify the main layers, data/control flow direction, and closed loop in 5 seconds?
11. If the diagram names a real product, vendor, public standard, or project, does it include a clear public-source / non-official / non-internal / non-sensitive boundary statement?
12. Is there a source and boundary record such as `prompts/03-[topic]-public-sources.md` when real products or vendors are referenced?
13. Did the producing agent convert serious reviewer feedback into skill or test-gate rules instead of only patching the current sample image?
14. For formal architecture or hybrid outputs, did the skill ask whether to generate an editable Visio `.vsdx` after PNG review passed?
15. If Visio export is requested, does it use the bundled `references/inherited-visio-diagram` workflow and create native editable shapes rather than embedding a static PNG?

Return PASS only if all checks pass.
