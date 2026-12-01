# xc-rengeceshi · AnimalQuiz 鸿蒙动物性格测试应用

《软件工程综合实践 I》（2025-2026-02 第 2 阶段）课程项目。基于 HarmonyOS 的动物性格测试应用：用户完成一组题目后，得到动物性格类型与四象限维度结果。

## 技术栈

| 项 | 说明 |
|---|---|
| 系统 | HarmonyOS，API 12（compatibleSdk `5.0.0(12)` / targetSdk `6.1.0(23)`） |
| 语言 | ArkTS |
| IDE | DevEco Studio |
| 脚本 | Node.js + pptxgenjs（生成课程汇报 PPT） |

## 目录结构

```text
xc-rengeceshi/
├── AnimalQuiz/                 鸿蒙工程（用 DevEco Studio 打开此目录）
│   ├── AppScope/               应用级配置与资源（app.json5、应用图标）
│   ├── entry/                  主模块
│   │   └── src/main/
│   │       ├── ets/
│   │       │   ├── pages/          WelcomePage（欢迎）/ QuizPage（答题）/ ResultPage（结果）
│   │       │   ├── components/     单选、多选、判断、范围、四象限图、进度指示
│   │       │   ├── model/          题目数据、动物数据、题型与维度定义
│   │       │   └── entryability/   EntryAbility
│   │       ├── resources/          模块资源（图片、字符串、颜色、页面配置）
│   │       └── module.json5
│   ├── hvigor/                 构建配置
│   └── build-profile.json5 / oh-package.json5 / hvigorfile.ts
├── docs/                       课程文档
│   ├── 2025-2026-02 《软件工程综合实践I》第2阶段结业....pdf
│   ├── App设计报告.pptx
│   ├── App页面设计.pptx
│   ├── part2wk1app设计.txt
│   └── superpowers/            设计文档（specs）与实现计划（plans）
├── scripts/                    PPT 生成脚本及其依赖
├── .gitignore
└── README.md
```

## 运行

1. 用 DevEco Studio 打开 `AnimalQuiz/` 目录
2. 连接真机或启动模拟器，直接 Run

## 生成 PPT

```bash
cd scripts
npm install
node create_ppts.js
```

> `create_ppts.js` 末尾两处 `writeFile({ fileName: ... })` 的输出路径写死为本地路径，运行前按需修改。
