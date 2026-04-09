# Git Push Release Skill

> 一个自动化的 Claude Code Skill，用于一键创建 GitHub 仓库、发布正式版本和预览版本。

## 功能特性

- ✅ **自动仓库创建**：如果项目没有 GitHub 远程仓库，自动询问仓库名并创建
- ✅ **正式版本发布**：一键推送到 `master/main`，创建 tag，发布 Release，自动打包
- ✅ **预览版本发布**：创建预览分支，创建预览 tag，发布预发布 Release
- ✅ **版本号自动递增**：支持 patch/minor/major 三种递增方式
- ✅ **Node.js 项目打包**：自动检测 `dist/` 目录，打包成 zip 上传
- ✅ **中文 Release Notes**：自动生成变更说明和安装指南

## 使用方法

### 在 Claude Code 中使用

当你需要发布版本时，直接说：

- `"帮我发布一个正式版本"`
- `"发布一个预览版本"`
- `"把这个项目推送到 GitHub"`
- `"创建一个 release v1.0.0"`
- `"推送代码并发布新版本"`

### 工作流程

#### 1. 仓库初始化

如果当前项目还没有 GitHub 仓库：

1. Claude 会问你仓库名称
2. 使用 GitHub CLI 创建公共仓库
3. 添加远程 origin 并推送初始代码

#### 2. 发布正式版本

```
1. 检查当前分支（master/main）
2. 获取最新 tag
3. 如果未指定版本号，询问你需要递增哪个版本（patch/minor/major）
4. 自动递增版本号
5. 提交代码并推送到 master
6. 创建 tag 并推送
7. 生成中文 Release Notes
8. 打包 dist/ 目录为 zip
9. 创建 GitHub Release 并上传 zip
```

#### 3. 发布预览版本

```
1. 获取版本号
2. 创建 preview-v{version} 分支
3. 推送分支
4. 创建 tag: v{version}-preview
5. 打包并发布预发布 Release
```

### 版本号格式

| 类型 | 格式 | 示例 |
|------|------|------|
| 正式版本 | `vX.Y.Z` | `v1.0.0` |
| 预览版本 | `vX.Y.Z-preview` | `v1.0.0-preview` |

### 版本递增规则

| 类型 | 变化 | 示例 | 用途 |
|------|------|------|------|
| **patch** | 最后一位+1 | `v1.0.0` → `v1.0.1` | Bug 修复 |
| **minor** | 中间一位+1，重置最后一位 | `v1.0.0` → `v1.1.0` | 新增功能 |
| **major** | 第一位+1，重置后两位 | `v1.0.0` → `v2.0.0` | 不兼容变更 |

## 前置要求

- Claude Code
- GitHub CLI (`gh`) 已安装并认证
- Git 已配置
- Node.js 项目（当前针对 Node.js 优化）

## 安装 Skill

将 `git-push-release/` 目录复制到 `~/.claude/skills/`:

```bash
mkdir -p ~/.claude/skills/
cp -r git-push-release ~/.claude/skills/
```

之后 Claude Code 会自动识别这个 skill。

## 文件结构

```
git-push-release/
├── SKILL.md              # Skill 定义（Claude 读取）
├── scripts/
│   ├── get-latest-tag.sh  # 获取最新 tag
│   ├── bump-version.sh    # 版本号递增
│   ├── create-release.sh  # 创建 GitHub Release
│   └── package-project.sh # 打包项目
└── references/
    └── release-notes-template.md # Release Notes 模板
```

## 示例 Release Notes

```markdown
# my-project v1.0.0

## 更新内容

### 新功能
- 新增自动化发布功能

### 修复
- 修复打包问题

### 变更
- 优化脚本路径

## 安装说明

1. 下载下方的 `my-project-1.0.0.zip` 文件
2. 解压到目标目录
3. 进入解压后的目录，运行 `npm install` 安装依赖
4. 运行 `npm start` 启动程序

## 文件说明

- `my-project-1.0.0.zip`: 包含所有可运行文件和必要的配置文件
```

## 权限说明

使用全局 SSH 密钥，不需要额外配置。GitHub CLI 会使用你已认证的账户。

## License

MIT
