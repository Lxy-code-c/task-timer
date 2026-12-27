# 任务计时器 · 静态站镜像
# 支持 linux/amd64 (x86_64) 与 linux/arm64，构建命令见 README
FROM nginx:1.27-alpine

LABEL org.opencontainers.image.title="Task Timer" \
      org.opencontainers.image.description="单文件任务计时器：任务队列、计划/实际对照、学生模式、隐私选项" \
      org.opencontainers.image.url="https://github.com/Lxy-code-C/task-timer" \
      org.opencontainers.image.licenses="MIT"

ENV TZ=Asia/Shanghai \
    NGINX_ENTRYPOINT_QUIET_LOGS=1

# 站点配置（gzip、无缓存 HTML、安全响应头、/healthz 健康检查）
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf

# 应用本体：单文件，无构建步骤
COPY index.html /usr/share/nginx/html/index.html

# 容器内以非 root 的 nginx 用户运行，预建可写目录
RUN mkdir -p /var/cache/nginx/client_temp && \
    chown -R nginx:nginx /var/cache/nginx /usr/share/nginx/html

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1/healthz >/dev/null 2>&1 || exit 1

STOPSIGNAL SIGQUIT
CMD ["nginx", "-g", "daemon off;"]
