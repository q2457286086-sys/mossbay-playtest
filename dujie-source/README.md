# 渡劫 M1

Godot 4.7.2，简体中文，1280×720 等比适配。打开 game/project.godot 即可运行。Windows x64 版解压后启动 DuJie.exe。Web 版需要 HTTP 服务和 WebGL 2，使用单线程模板。

空格抽牌，回车收功或继续，数字 1、2、3 使用对应术法或选法宝。每劫三轮，每轮重新装袋，三轮共用术法。首抽后才可收功。爆雷只清除未落袋的分数。牌谱显示规则及当劫初始牌袋。日志只含当前一局，重开前从牌谱或结算界面导出。Windows 导出覆盖 user://dujie.jsonl，Web 下载到浏览器。

## 构建与验证

安装官方 Godot 4.7.2 和同版本导出模板，使用编辑器的 Windows、Web 预设。Linux 下可运行 bash build.sh，依赖 pyftsubset 和 Debian fonts-noto-cjk。图形由 bake.gd 和 art.gd 生成，声音由 main.gd 运行时合成。Dujie.otf 由 Noto Serif CJK SC Bold 子集化，使用 SIL OFL 1.1，许可见 game/Noto.txt。引擎及第三方声明见 Godot.txt、Copyright.txt。

在 game 目录执行以下命令。规则测试使用启用断言的编辑器。
```
godot --headless -s tests.gd
godot --headless -s simulate.gd
godot --headless -s simulate.gd -- '[4,5,6,8,10]'
```

玩法数值见 balance.json。规则和模拟共用 rules.gd。两组均从种子 0 到 9999，按每关阈值、足够达标或袋空收功。已知必爆时优先驱雷、重洗、收功。其余有风险时在已抽牌后优先透视，再尝试驱雷。商店取随机排序首项。倍率统计每局最高值，含爆雷前倍率。原始输出见 simulation.txt。模拟不等同于真人胜率。

M1 暂无跨会话进度存档。Web 部署只需将网页压缩包根目录内容发布至专用静态站点，保留 .nojekyll。此目录提供可直接打开的工程文件。
