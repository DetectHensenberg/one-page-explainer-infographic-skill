# Lattice 指挥控制整体架构 - 路由记录

## 用户请求

帮我画一张：Lattice指挥控制整体架构

## 路由判断

- 路由：Formal Architecture Diagram
- 原因：请求包含“指挥控制”“整体架构”，需要分层、组件、数据流、任务流和治理闭环，不适合按科普海报网格处理。
- 风格：02 Light Architecture
- 原因：用户接受推荐风格；该风格适合正式方案、报告、PPT 和白底黑字黑框架构表达。

## 公开资料边界

本图是基于公开资料的“架构抽象图”，不是 Anduril 官方内部架构图，也不表达涉密部署细节。

参考公开资料：

- Anduril Lattice SDK 文档：Lattice 支持应用、数据服务、硬件集成，主入口包括 Entities、Tasks、Objects API。
- Anduril Lattice SDK 文档：Lattice 支持 REST 与 gRPC，内部节点间使用 gRPC 和 Protobuf 传输。
- Anduril Tasks 文档：Task Manager 负责任务生命周期、路由、状态更新和共同态势图中的任务状态维护。
- Anduril Lattice Mesh 页面：公开描述了分布式 Mesh、异构数据翻译/归一、智能路由、安全传输与访问控制。
- Anduril 新闻稿：Lattice 被描述为战术 C2、C-UAS 和联合互操作相关的软件平台。

## 输出约束

- 固定画布：1920 x 1080。
- 中文标题使用微软雅黑加粗，普通节点使用黑体，说明文字使用宋体。
- 白底、黑字、黑框，蓝色作为克制强调色。
- 节点标题不小于 22px，说明文字不小于 16px。
- 交付前必须渲染 PNG 并实际查看。
