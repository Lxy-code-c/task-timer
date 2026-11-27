# 任务计时器 · Task Timer

一个单文件（HTML + 原生 JS）的专注计时器：任务队列、番茄式休息、计划与实际时间对照、学生模式锁计划、声音与闪屏提醒。可离线用，也可打包成安卓 APK。

![主界面](screenshots/1-main.png)

## 功能

- **任务队列**：一项一项做，完成自动进入休息；每完成 N 项进长休息，间隔可调。
- **三种视图**：圆环、数字、进度条；六套主题色。
- **计划 / 实际对照**：每项都记「计划几点到几点」「实际几点到几点」，并标注准时、晚几分、早几分。
- **三种模式**
  - 自由模式：什么都能改。
  - 学生模式：一旦开始计时，计划与任务锁死，只能暂停 / 完成 / 退出；休息时才放开，模式本身也不能中途切换。
  - 简洁模式：大字大按钮，隐藏榜单，适合长辈和孩子。
- **休息**：短休息 / 长休息，休息卡可收起（倒计时照常走，底部留一枚「休息中」小药丸）。
- **提醒**：开始、完成、超时三种合成音（Web Audio，无需音频文件）；超时持续报警并复述两次；手机静音时用红/绿全屏脉冲兜底；支持振动与屏幕常亮。
- **今日总结**：完成数、专注分钟、超时次数、完成率、计划/实际总时长，可导出分享图。
- **本地榜单**：手动录入伙伴时长一起排。

## 时间规则

- **计划开始** = 你加入（发布）这项任务的那一刻。
- 如果和前一项撞了，自动排到「前一项计划结束 + 休息」之后，保证同一时刻只有一项。
- **实际开始** = 你按下那项任务「开始」按钮的那一刻，只在第一次按下时记录。
- 开始晚了、完成早了都**不会改动计划**，只记录偏差。没有手填开始时间的入口，全部以真实时刻为准。

## 使用

### 网页版
直接用浏览器打开 `index.html`，或部署到 GitHub Pages。

### 安卓 APK
在 [Releases](../../releases) 下载 `task-timer-1.4.apk` 安装。数据只存在本机，卸载即清空。

## 数据与隐私

- 任务、统计、榜单只写在本机（浏览器 localStorage / WebView 私有目录），**不上传任何服务器**。
- 设置里可切「退出即清空」：关掉页面或退出应用就消失，本机不留痕迹；还有「立即清除本机记录」。
- 安卓壳体关闭了系统云备份（`allowBackup=false`），任务不会被备份到云端。

## 目录

```
index.html              单文件应用（HTML + CSS + JS，无构建步骤）
screenshots/            界面截图
android/                WebView 壳源码（MainActivity.java / AndroidManifest.xml / build.sh）
task-timer-1.4.apk      预编译安装包
```

## 自己打包 APK

需要 Android SDK（build-tools 34、platforms/android-34）和 JDK 17：

```bash
cp index.html android/../src/assets/index.html   # 按 build.sh 里的目录结构放置
bash android/build.sh out/task-timer.apk
```

`build.sh` 走的是 aapt2 → javac → d8 → zipalign → apksigner 的纯命令行流程，不依赖 Gradle。页面通过 `shouldInterceptRequest` 从 `assets` 提供，因此 `localStorage` 有正常的 https 来源，和网页版行为一致。

## 兼容性

Chrome / Edge / Safari / Android WebView 现代版本。页面只用原生 API；分享图依赖 CDN 上的 html2canvas，离线时该功能会提示不可用，其余功能不受影响。
