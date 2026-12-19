# 原生设置页预览

Operate。已有可视化实验沿用系统字体、浅色 #f3f5f2 与绿色 #215f48，用户已确认功能与原生技术范围，本轮不更换视觉世界。用户在日常桌面办公时偶尔改词和检查状态，清晰表单与明确反馈优先。

结构候选排序：标准单页表单、顶部分页、标准侧栏、先摘要后展开、紧凑菜单面板、唤醒词/试说并排、首次启动向导。本轮选用结构候选 6、5、3，依次呈现 A/B/C；seed:a9d3a0eaaf7e5916。这是探索性原型，不是正式 UI 确认；用户选定后再写完整方向合同、设计变量与正式组件。

预览仅展示配置与试说的组织方式，示例状态均标明，不操作麦克风。正式版测试模式不得唤醒 Skydive；用户保存的词与实际匹配一致。功耗压低作为新增核心要求，必须记录测量状态，不能把 Skydive 已开启时的监督开销当作正在识别时的 CPU。

## Direction contract · 用户于 2026-12-19 明确选 B

THESIS：从菜单栏打开一个紧凑面板，改词、试说、暂停在同一处完成，平时收起界面只留状态入口。
OWN-WORLD：继承浅色工作台、深绿主操作、系统字体和原生控件；正文 13px，说明 12px，标题 16px，面板内距20px，字段间距16px，窗口宽360px。菜单图标采用 SF Symbols，不用装饰动效。
STORY：查看真实待命/使用中/权限/错误状态，输入关键词并保存，试说只验证不启动目标；关闭设置保持运行，暂停和退出停麦。
FIRST VIEWPORT：紧凑窗口顶部标题与状态，主体关键词和麦克风，接测试/暂停双操作，下方真实反馈，底部设置/退出；权限问题在字段上方给恢复按钮。
FORM：已选结构候选5/方案B；seed:a9d3a0eaaf7e5916。原生 AppKit 窗口与菜单栏，SwiftUI 表单，不采用营销页布局。
FINISH：unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
