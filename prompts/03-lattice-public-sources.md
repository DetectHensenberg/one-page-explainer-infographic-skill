# Lattice 指挥控制整体架构：公开来源记录

生成日期：2026-05-29

## 边界声明

本图为基于公开资料的架构抽象，非 Anduril 厂商官方架构图，不代表内部实现、部署细节或涉密信息。

## 主要公开来源

1. Anduril Developer Documentation: The Lattice API
   - https://developer.anduril.com/reference/overview/overview
   - 用于支撑 Entities、Tasks、Objects、REST、gRPC、SDK/API 等公开接口层表达。

2. Anduril Developer Documentation: Building with Lattice
   - https://developer.anduril.com/guides/concepts/overview
   - 用于支撑 Apps、Integrations、Data services、双向数据流、REST/gRPC 协议和 Lattice 数据服务等表达。

3. Anduril: Lattice Mesh
   - https://www.anduril.com/lattice/lattice-mesh
   - 用于支撑 distributed mesh、translate and normalize、intelligent routing、secure transport and access 等边缘 Mesh 能力表达。

4. Anduril News: CDAO Awards Anduril Production Agreement to Deliver Edge Data Mesh
   - https://www.anduril.com/news/cdao-awards-anduril-production-agreement-to-deliver-edge-data-mesh
   - 用于支撑 edge data mesh、decentralized/distributed/disconnected systems、edge real-time decision making 等公开场景背景。

## 抽象归纳项

- “Lattice 核心服务层”“闭环治理”“AI 辅助判断”等为面向读图和方案表达的能力层归纳，不对应厂商披露的内部模块边界。
- “数据上行、任务下发、结果回传”是根据公开文档中的双向数据流、任务 API、Mesh 数据分发能力进行的流程化表达。
