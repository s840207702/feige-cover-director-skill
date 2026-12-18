<div align="center">

# 封面总策划

**像总策划一样，给真人视频做封面的 Agent Skill。**

每期重新找一句话，发散 6 种完全不同的构图，Codex 出图、精修，2 倍高清定稿。

<sub>Feige Cover Director Skill　·　macOS，用 Codex 出图　·　MIT 开源</sub>

[看案例](#真实封面) · [怎么做的](#工作流程) · [安装](#安装) · [第一次使用](#第一次使用) · [使用边界](#使用边界)

<br>

<img src="./examples/feipai-3x4.jpg" width="24%" alt="《非拍》提词器上线 3:4 封面">
<img src="./examples/agent-skill-editing-3x4.jpg" width="24%" alt="Agent Skill 网感剪辑 3:4 封面">
<img src="./examples/grok-bot-beginner-3x4.jpg" width="24%" alt="Grok Bot 新手入门 3:4 封面">
<img src="./examples/github-beginner-3x4.jpg" width="24%" alt="GitHub 自媒体小白入门 3:4 封面">

</div>

## 它解决什么问题

封面做久了，很容易掉进两个坑：要么每期都长得像上一期，要么为了“有变化”去堆夸张表情、霓虹和特效。

封面总策划的做法是：每期先读完内容，写一份简报，找到只属于这一期的那句话、那个物件、那个动作；再发散 6 张完全不同的构图，让人物、标题和主题元素同时成立。目标是**朴素、简洁、高级，有想象力，但不浮夸**。

它和我之前开源的 [feige-cover-design-skill](https://github.com/s840207702/feige-cover-design-skill)（标题驱动、6 概念提示词、多比例适配）是两套不同的流程，可以一起装。

## 真实封面

上面四张，每一张都是从那一期内容里长出来的点子，不是固定模板：

- **《非拍》提词器上线**：讲提词器，就让大字从手机屏幕里长出来；橙色是产品的品牌色。
- **Agent Skill 网感剪辑**：讲剪辑，就拿剪刀把大字“剪辑”剪开，长纸条卷下来。
- **Grok Bot 新手入门**：讲“一人公司”，手里就是一把写着岗位的员工卡。
- **GitHub 自媒体小白入门**：讲新手入门，就让人轻松倚着一个大大的 GitHub 标志，先把距离感拿掉。

## 工作流程

| 步骤 | 做什么 |
| :--- | :--- |
| **1　写本期简报** | 内容的意思、观众为什么想点、只属于这期的东西、意象清单、要避开的样子 |
| **2　找一句话** | 5 个候选标题，标出主推 |
| **3　发散构图** | 默认 6 张，每张一个完全不同的点子，用三个问题自检 |
| **4　写提示词** | 人物段落 + 文字段落，英文写导演说明，中文只放上屏的字 |
| **5　Codex 出图** | 批量生成，拼一张总览 |
| **6　逐张评价** | 文字、像不像、好不好看、手、物件、意象大小、和往期撞不撞 |
| **7　精修** | 选中的图做编辑式精修，出 3–4 个版本 |
| **8　定稿** | 可以换上真实图标，用 Real-ESRGAN 放大到 2 倍 |

详细规则见 [SKILL.md](./SKILL.md)、[构图手册](./references/concept-playbook.md)、[人物与提示词](./references/persona-brief.md)。

## 安装

最简单的办法：把这个仓库的链接发给你的 AI 助手（Codex、Claude Code 等），让它装进自己的 Skills 目录。

想手动装：

```bash
git clone https://github.com/s840207702/feige-cover-director-skill.git
```

再把整个文件夹放进你所用助手的 Skills 目录。

<details>
<summary><b>需要准备的环境</b></summary>
<br>

- macOS（定稿脚本用到 `sips` 和 `swiftc`，需要 Xcode Command Line Tools）
- [Codex CLI](https://github.com/openai/codex)，并且能用内置的 image_gen 生图
- `ffmpeg`（拼总览图）
- [realesrgan-ncnn-vulkan](https://github.com/xinntao/Real-ESRGAN-ncnn-vulkan) 和 `realesrgan-x4plus` 模型（定稿放大）：
  - 程序放进 PATH，或者用环境变量 `SR_BIN` 指定路径；
  - 把 `realesrgan-x4plus.bin` 和 `realesrgan-x4plus.param` 放进本仓库的 `models/`，或者用 `SR_MODELS` 指定目录。

</details>

## 第一次使用

1. 把 2–3 张你自己的照片放进 `persona/`：一张清楚的正脸，一两张不同角度的半身照。这个目录已经被 `.gitignore` 排除，**不会被提交**。
2. 打开[人物与提示词](./references/persona-brief.md)，填好“我的形象要求”：长相特征、眼镜配饰、穿着、气质。
3. 对助手说：“用封面总策划，给这期内容做封面”，再把脚本或字幕给它。

## 使用边界

- 只给你本人，或已经获得本人同意的人做封面，不要用别人的照片生成。
- 真实的界面、数据和成果，不要让模型伪造。
- 发布前，请逐字核对封面上的中文标题。

## 许可证

[MIT](./LICENSE) © 2026 Feige
