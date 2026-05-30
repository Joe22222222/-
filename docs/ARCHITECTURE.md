# 技术架构设计

## 1. 总体架构

```text
Web / Mobile / Desktop
        |
API Gateway
        |
Application Services
        |
PostgreSQL + Redis + Search Engine + Object Storage
        |
Preview / OCR / AI / Transcoding Workers
```

## 2. 推荐技术栈

### 前端

- Web：Next.js + React + TypeScript
- 移动端：Flutter 或 React Native
- 桌面端：Tauri
- 文件预览：PDF.js、OnlyOffice / Collabora、HLS Player

### 后端

- API：NestJS 或 FastAPI
- 数据库：PostgreSQL
- 缓存：Redis
- 搜索：Meilisearch 起步，后期可升级 Elasticsearch
- 文件存储：Cloudflare R2、AWS S3、阿里云 OSS 或腾讯云 COS
- 队列：BullMQ / Celery / RabbitMQ
- 文档转码：LibreOffice Headless、OnlyOffice Document Server
- OCR：PaddleOCR 或云 OCR

## 3. 文件处理流程

```text
用户登记本地文件
  -> 客户端读取文件元数据和校验值
  -> API 创建文件记录
  -> 源文件继续保留在用户原路径
  -> 用户授权后生成云端预览副本或加密备份副本
  -> 队列生成缩略图和预览文件
  -> 提取文本进入搜索索引
  -> 前端显示可预览、可下载到其他端状态
```

## 4. 在线预览方案

| 文件类型 | 处理方式 | 预览方式 |
| --- | --- | --- |
| PDF | 保留原文件，生成页缩略图 | PDF.js |
| DOCX | LibreOffice 转 PDF/HTML | PDF.js/HTML |
| PPTX | 转 PDF 或图片序列 | PDF.js/图片浏览 |
| XLSX | 转 HTML 或使用 OnlyOffice | 表格预览 |
| 图片 | 生成 WebP 缩略图 | 图片查看器 |
| 视频 | 转 HLS 分片 | 流式播放 |
| 音频 | 原文件或转码 | 流式播放 |
| 网页 | 抽取标题、正文、快照 | 阅读模式 |
| ZIP | 解析文件目录 | 列表预览 |

## 5. 数据模型初稿

### users

- id
- email
- password_hash
- name
- plan
- created_at

### workspaces

- id
- owner_id
- name
- storage_quota
- created_at

### files

- id
- workspace_id
- parent_folder_id
- name
- type
- mime_type
- size
- storage_key
- source_mode
- source_path_hint
- original_location_status
- preview_status
- preview_key
- text_index_status
- checksum
- created_by
- created_at
- updated_at

### folders

- id
- workspace_id
- parent_id
- name
- created_by
- created_at

### tags

- id
- workspace_id
- name
- color

### file_tags

- file_id
- tag_id

### shares

- id
- resource_type
- resource_id
- permission
- password_hash
- expires_at
- created_by

### comments

- id
- file_id
- user_id
- page_number
- anchor
- content
- created_at

## 6. 安全设计

- 私有文件使用短时签名 URL。
- 分享链接独立权限，不暴露真实存储地址。
- 所有上传文件进行 MIME 校验。
- 对可执行文件、脚本、压缩包做风险标记。
- 支持回收站和版本历史。
- 敏感操作写入审计日志。

## 7. 部署建议

### 低成本起步

- Vercel / Cloudflare Pages 部署前端。
- Railway / Render / Fly.io 部署 API。
- Cloudflare R2 存文件。
- Supabase PostgreSQL 存数据。
- Meilisearch Cloud 做搜索。

### 企业化部署

- Kubernetes 或 Docker Compose。
- 独立对象存储。
- 独立搜索集群。
- 独立转码 Worker。
- 灾备和审计系统。
