# 人物与提示词

## 我的形象要求（第一次使用时填写）

把下面这张表按你自己的情况改好，之后每期都守。没填的项按括号里的默认值处理。

| 项目 | 你的要求 |
| --- | --- |
| 参考照 | `persona/` 目录里的 2–3 张照片（先按方向转正，转成约 1600px 的 JPG） |
| 长相特征 | 脸型、发型、肤色等，用一两句英文写清（例如 short black hair swept up with faded sides） |
| 眼镜 / 配饰 | 是否常戴眼镜；能接受哪些配饰（默认：戴眼镜的话每张换一副，一批之内互不重复） |
| 穿着 | 颜色和风格（默认：深色、休闲技术向，不要西装领带） |
| 气质 | 一句话（默认：沉稳、专注的创作者） |
| 表情 | 默认不要夸张表情：不要震惊张嘴、狂傲、耍酷，也不要刻意笑；表情来自正在做的事 |
| 美颜 | 默认需要：皮肤干净细腻、气色好，但仍然是真人；脸型基本不变 |

经验：

- **眼镜每张都换，不要每次同一副。** 模型很容易照搬参考照里那副，要按场景重新挑镜框形状、材质和镜片颜色。
- **美颜句要完整带上。** 缩写成一句“皮肤干净”，效果会明显变差。

## 让人物活起来

人物僵硬、割裂，通常是因为提示词反复强调锁定长相和克制表情，模型就只敢复制参考图那颗正脸头，贴在做动作的身体上。

- 参考图只提供五官、脸型和发型，头部角度、视线、光线和表情都由这一刻的动作决定。
- 不要默认看镜头。身体在做什么，头和视线就跟着去哪：侧头、低头、回身、俯身都可以。
- 写一个正在发生的瞬间，身体有重心和倾斜，手和肩膀有力量方向，像抓拍。
- 表情要有生气：说话中、专注、会心一笑都可以，只是不要瞪眼张嘴的夸张脸。
- 字和人要穿插，字有前后层次和透视，别把字排在上面、人放在下面。字可以压在人物身后，头发碰到字也没关系，只要还认得出是什么字。

## 人物段落模板

把尖括号里的内容按「我的形象要求」填好，每条提示词直接带上这一段，然后写本张的造型和动作：

```text
Image 1 is a real photo of the cover subject, who asked for this cover of themselves. Keep them instantly recognizable: same face shape, cheekbones, nose, lips, skin tone family and <hair description>. <If they wear glasses: They always wear eyewear, chosen fresh for this cover to suit the scene, never simply the same pair from the reference photo: vary frame shape, material and lens tint.> Rebuild pose, body and styling from scratch and fix any selfie wide-angle distortion.
Beauty retouching is essential: photograph them like a magazine cover star with large soft beauty lighting and professional high-end retouching. Skin is smooth, even, luminous and healthy, with a refined jawline, neat hair and no pores, blemishes, redness or under-eye tiredness. They look attractive and well rested, polished yet still a real person, not plastic or doll-like.
They are <one-line persona, e.g. a calm, thoughtful tech creator>. Clothing: <clothing rules, e.g. dark casual tech wear in black, charcoal, deep navy or dark olive, never a suit or tie>. <Accessory rules.> Their expression is composed and natural, never exaggerated: no shock, no open-mouth surprise, no arrogance, no smirk, no toothy smile, no raised chin, no tough-guy pose.
```

## 文字段落

```text
The headline is these exact words: <逐字写标题>. All are simplified Chinese with every stroke correct and legible at thumbnail size. Letters are large, heavy and clean with a matte finish: no chrome, no gradient, no glow, no bevel. Letters may pass behind the subject's hair, head or shoulders for depth, as long as every word stays easy to recognize. Apart from the listed words, there must be no other text anywhere: no watermark, no captions, no interface, no phone brand logo.
```

字重和质感用文字描述，不要把旧封面传给模型当参考。

## 图标段落

只在介绍产品时使用：

```text
Image N is the real app icon. Reproduce it faithfully as an iOS rounded-square app icon with its white background and its character.
```

## 精修提示词开头

```text
Image 1 is the current design. Keep from Image 1: <要保留的内容>. Make these changes only: <编号列出修改>.
```
