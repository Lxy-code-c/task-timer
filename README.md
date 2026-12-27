# 任务计时器 · Task Timer

一个单文件（HTML + 原生 JS）的专注计时器：任务队列、番茄式休息、计划与实际时间对照、学生模式锁计划、声音与闪屏提醒。可以直接开网页用、用 Docker 自建、或装成安卓 APK。

![主界面](screenshots/1-main.png)

## 功能

- **任务队列**：一项一项做，完成自动进入休息；每完成 N 项进长休息，间隔可调。
- **三种视图**：圆环、数字、进度条；六套主题色。
- **计划 / 实际对照**：每项都记「计划几点到几点」「实际几点到几点」，并标注准时、晚几分、早几分；今日总结里再给一条计划区间 vs 实际区间与平均偏差。
- **三种模式**
  - 自由模式：什么都能改。
  - 学生模式：一旦开始计时，计划与任务锁死，只能暂停 / 完成 / 退出；休息时才放开，模式本身也不能中途切换。
  - 简洁模式：大字大按钮，隐藏榜单，适合长辈和孩子。
- **休息**：短休息 / 长休息，休息卡可收起（倒计时照常走，底部留一枚「休息中」小药丸）。
- **提醒**：开始、完成、超时三种合成音（Web Audio，无需音频文件）；超时持续报警并复述两次；手机静音时用红/绿全屏脉冲兜底；支持振动与屏幕常亮。
- **今日总结**：完成数、专注分钟、超时次数、完成率、计划/实际总时长，可导出分享图。
- **备份迁移**：设置里「导出备份 / 导入备份」，把任务清单存成 JSON 带到另一台设备或另一个浏览器。
- **本地榜单**：手动录入伙伴时长一起排。

## 时间规则

- **计划开始** = 你加入（发布）这项任务的那一刻。
- 如果和前一项撞了，自动排到「前一项计划结束 + 休息」之后，保证同一时刻只有一项。
- **实际开始** = 你按下那项任务「开始」按钮的那一刻，只在第一次按下时记录。
- 开始晚了、完成早了都**不会改动计划**，只记录偏差。没有手填开始时间的入口，全部以真实时刻为准。

## 使用

### 网页版
直接用浏览器打开 `index.html`，或部署到 GitHub Pages / 任意静态托管。

### Docker（推荐自建，支持 x86_64 与 ARM）

镜像基于 `nginx:alpine`，页面是纯静态文件，**没有后端、没有数据库**，容器只占几十 MB，任务数据仍只保存在访问者自己的浏览器里。

直接用已发布的镜像（amd64 / arm64 同一标签，Docker 会自动挑对应架构）：

```bash
docker run -d --name task-timer -p 8080:80 --restart unless-stopped \
  ghcr.io/lxy-code-c/task-timer:latest
```

打开 `http://服务器IP:8080` 即可。局域网里手机、平板、电脑都能访问，各自的数据互不影响。

用 compose（等价写法，另带只读根文件系统与日志限额）：

```bash
docker compose up -d          # 默认映射 8080 端口，改 docker-compose.yml 里的 ports 即可
```

从源码自己构建（x86_64 本机）：

```bash
docker build -t task-timer:local .
docker run -d -p 8080:80 task-timer:local
```

构建多架构镜像（推送到自己的 registry）：

```bash
docker buildx build --platform linux/amd64,linux/arm64 -t <你的仓库>/task-timer:latest --push .
```

细节说明：

| 项 | 值 |
| --- | --- |
| 端口 | 容器内 80，宿主机任意映射 |
| 健康检查 | `GET /healthz` 返回 `ok` |
| 镜像大小 | 约 50 MB（nginx:alpine 基底） |
| 需要的环境变量 | 无 |
| 数据持久化 | 不需要卷；数据在访问者浏览器里 |
| 反向代理 | 前面套 Caddy / Nginx 加 HTTPS；页面无 cookie、无第三方请求，`https://你的域名` 直接可用 |

Caddy 一行反代示例（自动申请证书）：

```
timer.example.com {
    reverse_proxy 127.0.0.1:8080
}
```

### 安卓 APK
在 [Releases](../../releases) 下载 `task-timer-1.5.apk` 安装。数据只存在本机，卸载即清空。

## 数据与隐私

- 任务、统计、榜单只写在本机（浏览器 localStorage / WebView 私有目录），**不上传任何服务器**。
- 设置里可切「退出即清空」：关掉页面或退出应用就消失，本机不留痕迹；还有「立即清除本机记录」。
- 换设备用「导出备份 → 导入备份」（JSON 文件），公开链接与镜像里都看不到别人的任务。

![备份与数据保存](screenshots/4-backup.png)
- 安卓壳体关闭了系统云备份（`allowBackup=false`），任务不会被备份到云端。

## 目录

```
index.html                 单文件应用（HTML + CSS + JS，无构建步骤）
Dockerfile                 nginx:alpine 镜像定义（amd64 / arm64 通用）
docker-compose.yml         一键起服务
docker/nginx.conf          站点配置（gzip、无缓存 HTML、安全头、/healthz）
.github/workflows/docker.yml  多架构镜像自动构建并推 GHCR
screenshots/               界面截图
android/                   WebView 壳源码（MainActivity.java / AndroidManifest.xml / build.sh）
task-timer-1.5.apk         预编译安装包
```

## 自己打包 APK

需要 Android SDK（build-tools 34、platforms/android-34）和 JDK 17：

```bash
cp index.html android/../src/assets/index.html   # 按 build.sh 里的目录结构放置
bash android/build.sh out/task-timer.apk
```

`build.sh` 走的是 aapt2 → javac → d8 → zipalign → apksigner 的纯命令行流程，不依赖 Gradle。页面通过 `shouldInterceptRequest` 从 `assets` 提供，因此 `localStorage` 有正常的 https 来源，和网页版行为一致。

## 更新记录

- **v1.5**：新增「导出备份 / 导入备份」（跨设备迁移任务清单）、今日总结增加计划区间与实际区间及平均偏差；新增加 Docker 部署（x86_64 / ARM 多架构镜像 + compose + CI）。
- **v1.4**：计划时间锁定为「加入任务那一刻」，开始与完成不再顺延后续计划；学生模式锁定编辑；数据保存三选项。
- **v1.3**：移除手动填写计划开始时间，全部以真实时刻为准。
- **v1.2**：加入三种模式与隐私选项。

## 兼容性

Chrome / Edge / Safari / Android WebView 现代版本。页面只用原生 API；分享图依赖 CDN 上的 html2canvas，离线时该功能会提示不可用，其余功能不受影响。
