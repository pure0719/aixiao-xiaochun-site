# 爱笑的小纯个人 AI 工具集

当前版本：`1.2.0`

一个部署在 GitHub Pages 的静态个人网站，集中展示爱笑的小纯的自媒体全链路 AI 工具、真实视频案例、个人能力与联系方式。点赞数据由 Supabase 提供跨设备共享累计。

## 版本对比

| 版本 | 日期 | 内容 | 回滚点 |
| --- | --- | --- | --- |
| `v1.0.0` | 2026-06-14 | 初版个人网站 | 初始提交 `fc7118e` |
| `v1.1.0` | 2026-07-12 | 九个视频案例、共享点赞、内容与版式升级 | 标签 `v1.1.0` |
| `v1.2.0` | 2026-07-12 | 移动端排版、视频首帧与联系方式复制优化 | 发布标签 `v1.2.0` |

完整变化见 [CHANGELOG.md](./CHANGELOG.md)。

## 运行方式

网站不需要构建工具，可直接打开 `index.html`。线上环境由 GitHub Pages 托管。

页面使用以下本地资源：

- `aixiao-xiaochun-portrait.png`：首屏人物图
- `case-*-preview.mp4`：九个工具案例视频
- `case-*-poster.jpg`：九个案例视频的移动端首帧封面
- `supabase-likes.sql`：点赞数据表、RLS 策略和原子自增 RPC

## Supabase 点赞

部署前需在 Supabase SQL Editor 执行 [supabase-likes.sql](./supabase-likes.sql)。网页只使用公开的 Publishable Key；RLS 禁止访客直接新增、修改或删除点赞表。

当前安全边界和后续防刷方案见 [LIKES_ROADMAP.md](./LIKES_ROADMAP.md)。

## 回滚

查看上一版：

```bash
git switch --detach v1.1.0
```

线上版本需要回滚时，优先对发布合并提交执行 `git revert`，在新分支创建回滚 PR；不要重写 `main` 历史：

```bash
git switch -c rollback/v1.1.0 origin/main
git revert <v1.2.0-merge-commit>
git push -u origin rollback/v1.1.0
```

合并回滚 PR 后，GitHub Pages 会重新部署上一版内容。发布标签永久保留，可用于比较、审计和恢复。
