const pptxgen = require("pptxgenjs");

const C = {
  bg: "FFF8F0", card: "FFFFFF", primary: "FF8C5A", selected: "FFD166",
  progress: "87CEEB", text: "3D3430", textLight: "9CA3AF", border: "E8E0D8",
  green: "34D399", red: "F87171", cat: "A78BFA", dog: "FBBF24", fox: "34D399",
  panda: "9CA3AF", white: "FFFFFF", slideBg: "F5F0EB",
};

// ========== PPT 1: App pages as phone-sized slides ==========
let p1 = new pptxgen();
p1.defineLayout({ name: "PHONE", width: 4.5, height: 8.0 });
p1.layout = "PHONE";
p1.author = "Student";
p1.title = "动物性格测试 App — 页面设计";

const W = 4.5, H = 8.0;
const MX = 0.3, MW = W - 0.6; // content margins

// ---- Slide 1: Welcome ----
{
  const s = p1.addSlide();
  s.background = { color: C.bg };
  // Title area
  s.addText("你是哪种动物？", {
    x: MX, y: 2.2, w: MW, h: 0.6,
    fontSize: 22, fontFace: "Arial", bold: true, color: C.text, align: "center"
  });
  s.addText("回答几个简单的问题\n发现你内心深处的动物灵魂", {
    x: MX, y: 2.9, w: MW, h: 0.7,
    fontSize: 11, fontFace: "Arial", color: C.textLight, align: "center", lineSpacingMultiple: 1.5
  });
  // Animal row
  ["🐱","🐶","🦊","🐼"].forEach((e, i) => {
    s.addShape(p1.shapes.OVAL, {
      x: 0.5 + i * 0.95, y: 3.8, w: 0.7, h: 0.7, fill: { color: C.white }
    });
    s.addText(e, {
      x: 0.5 + i * 0.95, y: 3.8, w: 0.7, h: 0.7,
      fontSize: 24, align: "center", valign: "middle"
    });
  });
  // Start button
  s.addShape(p1.shapes.ROUNDED_RECTANGLE, {
    x: MX + 0.4, y: 4.9, w: MW - 0.8, h: 0.55,
    fill: { color: C.primary }, rectRadius: 0.27
  });
  s.addText("开始测试", {
    x: MX + 0.4, y: 4.9, w: MW - 0.8, h: 0.55,
    fontSize: 15, fontFace: "Arial", bold: true, color: C.white, align: "center", valign: "middle",
    hyperlink: { slide: 2 }
  });
}

// ---- helper: quiz slide ----
function addQuizSlide(slideNum, qNum, stem, type, opts, selIdx, selArr) {
  const s = p1.addSlide();
  s.background = { color: C.bg };
  const topY = 0.35;

  // Progress bar
  const segW = (MW - 0.05 * 7) / 8;
  for (let i = 0; i < 8; i++) {
    s.addShape(p1.shapes.RECTANGLE, {
      x: MX + i * (segW + 0.05), y: topY, w: segW, h: 0.05,
      fill: { color: i < qNum ? C.progress : "E0E0E0" }, rectRadius: 0.025
    });
  }

  // Question badge
  s.addText(`第 ${qNum} / 8 题`, {
    x: MX, y: topY + 0.2, w: MW, h: 0.3,
    fontSize: 10, fontFace: "Arial", color: C.textLight, align: "center"
  });

  // Stem card
  s.addShape(p1.shapes.RECTANGLE, {
    x: MX, y: topY + 0.6, w: MW, h: 0.85,
    fill: { color: C.white }, rectRadius: 0.12,
    shadow: { type: "outer", blur: 4, offset: 2, angle: 135, color: "000000", opacity: 0.06 }
  });
  s.addText(stem, {
    x: MX + 0.2, y: topY + 0.6, w: MW - 0.4, h: 0.85,
    fontSize: 13, fontFace: "Arial", color: C.text, align: "center", valign: "middle"
  });

  // Options
  const oStartY = topY + 1.7;
  if (type === "single") {
    opts.forEach((opt, i) => {
      const sel = i === selIdx;
      s.addShape(p1.shapes.ROUNDED_RECTANGLE, {
        x: MX, y: oStartY + i * 0.58, w: MW, h: 0.5,
        fill: { color: sel ? C.primary : C.white }, rectRadius: 0.12,
        line: { color: sel ? C.primary : C.border, width: 1.2 }
      });
      s.addText(opt, {
        x: MX + 0.2, y: oStartY + i * 0.58, w: MW - 0.4, h: 0.5,
        fontSize: 11, fontFace: "Arial", color: sel ? C.white : C.text, valign: "middle"
      });
    });
  } else if (type === "multi") {
    opts.forEach((opt, i) => {
      const sel = selArr && selArr[i];
      s.addShape(p1.shapes.ROUNDED_RECTANGLE, {
        x: MX, y: oStartY + i * 0.58, w: MW, h: 0.5,
        fill: { color: sel ? "FFF5E6" : C.white }, rectRadius: 0.12,
        line: { color: sel ? C.primary : C.border, width: 1.2 }
      });
      s.addShape(p1.shapes.ROUNDED_RECTANGLE, {
        x: MX + 0.18, y: oStartY + i * 0.58 + 0.14, w: 0.22, h: 0.22,
        fill: { color: sel ? C.primary : C.border }, rectRadius: 0.05
      });
      if (sel) s.addText("✓", {
        x: MX + 0.18, y: oStartY + i * 0.58 + 0.14, w: 0.22, h: 0.22,
        fontSize: 10, fontFace: "Arial", color: C.white, align: "center", valign: "middle", bold: true
      });
      s.addText(opt, {
        x: MX + 0.55, y: oStartY + i * 0.58, w: MW - 0.7, h: 0.5,
        fontSize: 10, fontFace: "Arial", color: C.text, valign: "middle"
      });
    });
  } else if (type === "judge") {
    s.addShape(p1.shapes.ROUNDED_RECTANGLE, {
      x: MX + 0.2, y: oStartY + 0.2, w: 1.6, h: 0.8,
      fill: { color: C.green }, rectRadius: 0.2,
      shadow: { type: "outer", blur: 4, offset: 2, angle: 135, color: "000000", opacity: 0.1 }
    });
    s.addText("✓  是", {
      x: MX + 0.2, y: oStartY + 0.2, w: 1.6, h: 0.8,
      fontSize: 16, fontFace: "Arial", bold: true, color: C.white, align: "center", valign: "middle"
    });
    s.addShape(p1.shapes.ROUNDED_RECTANGLE, {
      x: MX + 2.1, y: oStartY + 0.2, w: 1.6, h: 0.8,
      fill: { color: C.white }, rectRadius: 0.2,
      line: { color: C.red, width: 1.5 }
    });
    s.addText("✗  否", {
      x: MX + 2.1, y: oStartY + 0.2, w: 1.6, h: 0.8,
      fontSize: 16, fontFace: "Arial", bold: true, color: C.red, align: "center", valign: "middle"
    });
  } else if (type === "range") {
    const rY = oStartY + 0.1;
    s.addShape(p1.shapes.OVAL, {
      x: MX + MW/2 - 0.38, y: rY, w: 0.76, h: 0.76, fill: { color: C.primary }
    });
    s.addText("3", {
      x: MX + MW/2 - 0.38, y: rY, w: 0.76, h: 0.76,
      fontSize: 24, fontFace: "Arial", bold: true, color: C.white, align: "center", valign: "middle"
    });
    // Slider
    const slY = rY + 1.05;
    s.addShape(p1.shapes.RECTANGLE, {
      x: MX + 0.3, y: slY, w: MW - 0.6, h: 0.05, fill: { color: C.border }, rectRadius: 0.025
    });
    s.addShape(p1.shapes.RECTANGLE, {
      x: MX + 0.3, y: slY, w: (MW - 0.6) * 0.5, h: 0.05, fill: { color: C.primary }, rectRadius: 0.025
    });
    s.addShape(p1.shapes.OVAL, {
      x: MX + 0.3 + (MW - 0.6) * 0.5 - 0.13, y: slY - 0.07, w: 0.26, h: 0.2,
      fill: { color: C.primary },
      shadow: { type: "outer", blur: 3, offset: 1, angle: 135, color: "000000", opacity: 0.15 }
    });
    s.addText(opts[0] || "完全不符合", {
      x: MX, y: slY + 0.2, w: MW/2, h: 0.25,
      fontSize: 9, fontFace: "Arial", color: C.textLight, align: "left"
    });
    s.addText(opts[1] || "完全符合", {
      x: MX + MW/2, y: slY + 0.2, w: MW/2, h: 0.25,
      fontSize: 9, fontFace: "Arial", color: C.textLight, align: "right"
    });
  }

  // Nav buttons
  const btnY = H - 1.25;
  const hasPrev = slideNum > 2; // first quiz slide has no previous quiz

  if (hasPrev) {
    // "上一题" — outline style on the left
    s.addShape(p1.shapes.ROUNDED_RECTANGLE, {
      x: MX, y: btnY, w: (MW - 0.2) * 0.35, h: 0.5,
      fill: { color: C.white }, rectRadius: 0.25,
      line: { color: C.primary, width: 1.5 }
    });
    s.addText("上一题", {
      x: MX, y: btnY, w: (MW - 0.2) * 0.35, h: 0.5,
      fontSize: 13, fontFace: "Arial", bold: true, color: C.primary, align: "center", valign: "middle",
      hyperlink: { slide: slideNum - 1 }
    });
  }

  // "下一题" / "查看结果" — filled style on the right
  const nextW = hasPrev ? (MW - 0.2) * 0.6 : MW - 0.8;
  const nextX = hasPrev ? MX + (MW - 0.2) * 0.35 + 0.2 : MX + 0.4;
  s.addShape(p1.shapes.ROUNDED_RECTANGLE, {
    x: nextX, y: btnY, w: nextW, h: 0.5,
    fill: { color: C.primary }, rectRadius: 0.25
  });
  const btnLabel = slideNum === 6 ? "查看结果" : "下一题";
  s.addText(btnLabel, {
    x: nextX, y: btnY, w: nextW, h: 0.5,
    fontSize: 14, fontFace: "Arial", bold: true, color: C.white, align: "center", valign: "middle",
    hyperlink: slideNum < 7 ? { slide: slideNum + 1 } : undefined
  });
}

// ---- Slides 2-5: Quiz pages ----
addQuizSlide(2, 1, "周末你最想怎么度过？", "single",
  ["一个人安静地看书或看电影","约一两个好友小聚","参加热闹的派对或活动","宅在家里放松休息"], 0, null);

addQuizSlide(3, 2, "以下哪些描述符合你？（可多选）", "multi",
  ["我喜欢独处，独处让我恢复能量","聚会和社交让我充满活力","社交后我需要一段安静时间来恢复","我经常主动组织朋友聚会"], null, [true,false,true,false]);

addQuizSlide(4, 3, "做重大决定时，我更依赖逻辑分析而非直觉。", "judge",
  [], 0, null);

addQuizSlide(5, 4, "我喜欢成为众人关注的焦点。", "range",
  ["完全不符合","完全符合"], 0, null);

// ---- Slide 6: Result (before "查看结果" navigates here) ----
// Actually slide numbering: Welcome=1, Quiz×4=2-5, Result=6
// But actually I have 6 slides: Welcome(1), Single(2), Multi(3), Judge(4), Range(5), Result(6)
// The Q slides are 2-5, with question numbers 1-4 shown on each
// Let me add 4 more quiz slides to make 8 questions...

// Actually the user wants to show all page TYPES, not all 8 questions. 4 quiz slides showing 4 types is fine.
// Let me fix the slide 6 (Result page) - it's slide 6 which is the result.

{
  const s = p1.addSlide();
  s.background = { color: C.bg };

  // Animal
  s.addShape(p1.shapes.OVAL, {
    x: W/2 - 0.65, y: 0.5, w: 1.3, h: 1.3, fill: { color: C.cat, transparency: 20 }
  });
  s.addText("🐱", {
    x: W/2 - 0.65, y: 0.5, w: 1.3, h: 1.3,
    fontSize: 46, align: "center", valign: "middle"
  });

  // Result
  s.addText("你是猫！", {
    x: MX, y: 2.0, w: MW, h: 0.5,
    fontSize: 22, fontFace: "Arial", bold: true, color: C.text, align: "center"
  });

  // Trait tag
  s.addShape(p1.shapes.ROUNDED_RECTANGLE, {
    x: W/2 - 0.55, y: 2.55, w: 1.1, h: 0.32,
    fill: { color: C.cat }, rectRadius: 0.16
  });
  s.addText("独立优雅", {
    x: W/2 - 0.55, y: 2.55, w: 1.1, h: 0.32,
    fontSize: 11, fontFace: "Arial", bold: true, color: C.white, align: "center", valign: "middle"
  });

  // Quadrant
  const qx = MX + 0.3, qy = 3.1, qs = MW - 0.6;
  s.addShape(p1.shapes.OVAL, {
    x: qx, y: qy, w: qs, h: qs,
    fill: { color: C.white }, line: { color: C.border, width: 1 }
  });
  s.addShape(p1.shapes.LINE, {
    x: qx + qs/2, y: qy + 0.15, w: 0, h: qs - 0.3,
    line: { color: C.border, width: 0.5 }
  });
  s.addShape(p1.shapes.LINE, {
    x: qx + 0.15, y: qy + qs/2, w: qs - 0.3, h: 0,
    line: { color: C.border, width: 0.5 }
  });
  s.addText("理性", { x: qx + qs/2 - 0.2, y: qy - 0.02, w: 0.4, h: 0.2, fontSize: 7, fontFace: "Arial", color: C.textLight, align: "center" });
  s.addText("感性", { x: qx + qs/2 - 0.2, y: qy + qs - 0.18, w: 0.4, h: 0.2, fontSize: 7, fontFace: "Arial", color: C.textLight, align: "center" });
  s.addText("内向", { x: qx - 0.05, y: qy + qs/2 - 0.1, w: 0.5, h: 0.2, fontSize: 7, fontFace: "Arial", color: C.textLight, align: "right" });
  s.addText("外向", { x: qx + qs - 0.45, y: qy + qs/2 - 0.1, w: 0.5, h: 0.2, fontSize: 7, fontFace: "Arial", color: C.textLight, align: "left" });
  // Quadrant animal labels
  s.addText("猫", { x: qx + 0.2, y: qy + 0.22, w: 0.3, h: 0.18, fontSize: 8, fontFace: "Arial", color: C.cat, bold: true });
  s.addText("狐狸", { x: qx + qs - 0.5, y: qy + 0.22, w: 0.3, h: 0.18, fontSize: 8, fontFace: "Arial", color: C.fox, bold: true });
  s.addText("熊猫", { x: qx + 0.2, y: qy + qs - 0.4, w: 0.3, h: 0.18, fontSize: 8, fontFace: "Arial", color: C.panda, bold: true });
  s.addText("狗", { x: qx + qs - 0.5, y: qy + qs - 0.4, w: 0.3, h: 0.18, fontSize: 8, fontFace: "Arial", color: C.dog, bold: true });
  // Dot (cat: upper-left)
  s.addShape(p1.shapes.OVAL, {
    x: qx + qs/2 - 0.38, y: qy + qs/2 - 0.38, w: 0.14, h: 0.14,
    fill: { color: C.primary }
  });

  // Description
  const descY = qy + qs + 0.15;
  s.addShape(p1.shapes.RECTANGLE, {
    x: MX, y: descY, w: MW, h: 0.85,
    fill: { color: C.white }, rectRadius: 0.1
  });
  s.addText("你像猫一样，拥有独立而优雅的灵魂。你喜欢独处的时光，在安静中思考和沉淀。你理性而敏锐，习惯用逻辑分析世界，不轻易被情绪左右。", {
    x: MX + 0.15, y: descY, w: MW - 0.3, h: 0.85,
    fontSize: 8.5, fontFace: "Arial", color: C.text, valign: "middle", lineSpacingMultiple: 1.3
  });

  // Buttons
  const btnY = descY + 1.05;
  s.addShape(p1.shapes.ROUNDED_RECTANGLE, {
    x: MX + 0.1, y: btnY, w: (MW - 0.4)/2, h: 0.44,
    fill: { color: C.white }, rectRadius: 0.22,
    line: { color: C.primary, width: 1.5 }
  });
  s.addText("重新测试", {
    x: MX + 0.1, y: btnY, w: (MW - 0.4)/2, h: 0.44,
    fontSize: 10, fontFace: "Arial", bold: true, color: C.primary, align: "center", valign: "middle",
    hyperlink: { slide: 1 }
  });
  s.addShape(p1.shapes.ROUNDED_RECTANGLE, {
    x: MX + 0.2 + (MW - 0.4)/2, y: btnY, w: (MW - 0.4)/2, h: 0.44,
    fill: { color: C.primary }, rectRadius: 0.22
  });
  s.addText("分享结果", {
    x: MX + 0.2 + (MW - 0.4)/2, y: btnY, w: (MW - 0.4)/2, h: 0.44,
    fontSize: 10, fontFace: "Arial", bold: true, color: C.white, align: "center", valign: "middle"
  });

}

p1.writeFile({ fileName: "D:\\mywork\\rengeceshi\\App页面设计_手机格式.pptx" });
console.log("PPT 1 done");

// ========== PPT 2: Design Report (unchanged) ==========
let p2 = new pptxgen();
p2.layout = "LAYOUT_16x9";
p2.author = "Student";
p2.title = "动物性格测试 App — 设计报告";

// Cover slide
{
  const s = p2.addSlide();
  s.background = { color: C.primary };
  s.addShape(p2.shapes.OVAL, { x: 7.5, y: -0.8, w: 3.5, h: 3.5, fill: { color: C.white, transparency: 90 } });
  s.addShape(p2.shapes.OVAL, { x: -1, y: 4, w: 2.5, h: 2.5, fill: { color: C.white, transparency: 90 } });
  s.addText("🐱 🐶 🦊 🐼", { x: 0, y: 0.8, w: 10, h: 0.8, fontSize: 36, align: "center" });
  s.addText("动物性格测试", { x: 0.5, y: 1.8, w: 9, h: 0.9, fontSize: 40, fontFace: "Arial", bold: true, color: C.white, align: "center" });
  s.addText("Animal Personality Quiz", { x: 0.5, y: 2.55, w: 9, h: 0.45, fontSize: 16, fontFace: "Arial", color: C.white, align: "center" });
  s.addShape(p2.shapes.RECTANGLE, { x: 3.5, y: 3.3, w: 3, h: 0.03, fill: { color: C.white } });
  s.addText("设 计 报 告", { x: 0.5, y: 3.6, w: 9, h: 0.6, fontSize: 22, fontFace: "Arial", color: C.white, align: "center", charSpacing: 8 });
  s.addText("软件工程综合实践 I  —  第2阶段", { x: 0.5, y: 4.5, w: 9, h: 0.35, fontSize: 13, fontFace: "Arial", color: C.white, align: "center" });
  s.addText("班级：______　　姓名：______　　学号：______", { x: 0.5, y: 4.95, w: 9, h: 0.3, fontSize: 11, fontFace: "Arial", color: C.white, align: "center" });
}

// Overview slide
{
  const s = p2.addSlide();
  s.background = { color: C.slideBg };
  s.addText("设计概述", { x: 0.6, y: 0.3, w: 4, h: 0.5, fontSize: 26, fontFace: "Arial", bold: true, color: C.text });

  // Left: Basic Info
  s.addShape(p2.shapes.RECTANGLE, {
    x: 0.5, y: 1.0, w: 4.3, h: 4.0, fill: { color: C.white }, rectRadius: 0.1,
    shadow: { type: "outer", blur: 5, offset: 2, angle: 135, color: "000000", opacity: 0.08 }
  });
  s.addText("App 基本信息", { x: 0.8, y: 1.15, w: 3.7, h: 0.35, fontSize: 14, fontFace: "Arial", bold: true, color: C.primary });
  [
    ["App 名称", "动物性格测试"], ["运行平台", "HarmonyOS (鸿蒙原生)"],
    ["开发工具", "DevEco Studio"], ["开发语言", "ArkTS"],
    ["目标用户", "对性格测试感兴趣的年轻群体"],
    ["核心玩法", "通过8道趣味题目推断用户性格，匹配对应动物"]
  ].forEach(([l, v], i) => {
    s.addText(l, { x: 0.8, y: 1.65 + i*0.42, w: 1.2, h: 0.3, fontSize: 9, fontFace: "Arial", bold: true, color: C.text });
    s.addText(v, { x: 2.05, y: 1.65 + i*0.42, w: 2.5, h: 0.3, fontSize: 9, fontFace: "Arial", color: C.textLight });
  });

  // Right: Features
  s.addShape(p2.shapes.RECTANGLE, {
    x: 5.2, y: 1.0, w: 4.3, h: 4.0, fill: { color: C.white }, rectRadius: 0.1,
    shadow: { type: "outer", blur: 5, offset: 2, angle: 135, color: "000000", opacity: 0.08 }
  });
  s.addText("功能亮点", { x: 5.5, y: 1.15, w: 3.7, h: 0.35, fontSize: 14, fontFace: "Arial", bold: true, color: C.primary });
  [
    ["01","3个核心页面","欢迎页 → 答题页 → 结论页，通过路由导航连接"],
    ["02","4种题型","单选题、多选题、判断题、范围选择题，每题各2题共8题"],
    ["03","4种动物结果","猫（独立优雅）、狗（忠诚外向）、狐狸（机智谨慎）、熊猫（温和佛系）"],
    ["04","二维性格映射","内向↔外向 × 理性↔感性，四象限科学匹配"],
    ["05","视觉象限图","Canvas 绘制四象限，直观展示用户的性格坐标位置"],
    ["06","分享 & 重测","支持系统分享结果，一键返回重新测试"],
  ].forEach(([n, t, d], i) => {
    const fy = 1.65 + i * 0.52;
    s.addText(n, { x: 5.5, y: fy, w: 0.35, h: 0.35, fontSize: 14, fontFace: "Arial", bold: true, color: C.primary });
    s.addText(t, { x: 5.9, y: fy, w: 3.2, h: 0.2, fontSize: 9.5, fontFace: "Arial", bold: true, color: C.text });
    s.addText(d, { x: 5.9, y: fy+0.22, w: 3.2, h: 0.2, fontSize: 7.5, fontFace: "Arial", color: C.textLight });
  });

  s.addShape(p2.shapes.RECTANGLE, { x: 0, y: 5.3, w: 10, h: 0.325, fill: { color: C.primary } });
  s.addText("HarmonyOS 原生开发  ·  DevEco Studio  ·  ArkTS  ·  可爱卡通风", {
    x: 0.5, y: 5.3, w: 9, h: 0.325, fontSize: 9, fontFace: "Arial", color: C.white, align: "center", valign: "middle"
  });
}

p2.writeFile({ fileName: "D:\\mywork\\rengeceshi\\App设计报告.pptx" });
console.log("PPT 2 done");
