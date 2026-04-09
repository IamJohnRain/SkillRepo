---
name: git-push-release
description: This skill should be used when the user asks to "push to github", "create a release", "publish a version", "create a preview release", "push to master", "发布版本", "推送代码", "创建 release", or mentions version numbers (v1.0.0), tags, or GitHub releases.
---

# Git Push Release Skill

Automate GitHub repository creation, version releases, and preview releases for Node.js projects.

## When This Skill Applies

This skill activates when the user's request involves:
- Pushing code to GitHub
- Creating releases (formal or preview)
- Publishing versions
- Managing git tags
- Setting up new GitHub repositories

## Prerequisites

- GitHub CLI (`gh`) installed and authenticated
- Git configured with user name and email
- SSH key available at `~/.ssh/id_rsa.pub` for new repositories

## Workflow

### Step 1: Repository Detection and Setup

First, check if the current directory is a git repository and has a GitHub remote:

```bash
# Check if in a git repository
git rev-parse --git-dir 2>/dev/null

# Check for remote origin
git remote -v | grep origin
```

**If no git repository exists:**
1. Initialize git: `git init`
2. Ask user for repository name
3. Create GitHub repository: `gh repo create {repo-name} --public --source=. --remote=origin`
4. Add all files and make initial commit

**If git repository exists but no remote:**
1. Ask user for repository name
2. Create GitHub repository: `gh repo create {repo-name} --public --source=. --remote=origin`

### Step 2: Determine Release Type

Ask the user which type of release they want:
- **Formal Release**: Push to master/main branch, create tag, publish release
- **Preview Release**: Create preview branch, create tag with preview suffix, publish release

### Step 3: Version Management

**Get the latest tag:**
```bash
git describe --tags --abbrev=0 2>/dev/null || echo "v0.0.0"
```

**If user specifies version number:**
- Use the specified version (e.g., "v1.2.0")

**If no version specified:**
1. Get the latest tag
2. Ask user which part to increment:
   - **Patch** (v1.0.0 → v1.0.1): Bug fixes
   - **Minor** (v1.0.0 → v1.1.0): New features
   - **Major** (v1.0.0 → v2.0.0): Breaking changes

**Version bump logic:**
```bash
# For patch: increment last number
# For minor: increment middle number, reset last
# For major: increment first number, reset others
```

### Step 4: Formal Release Workflow

1. **Ensure on master/main branch:**
   ```bash
   git checkout master || git checkout main
   ```

2. **Pull latest changes:**
   ```bash
   git pull origin master
   ```

3. **Stage and commit all changes:**
   ```bash
   git add .
   git commit -m "Release {version}"
   ```

4. **Push to master:**
   ```bash
   git push origin master
   ```

5. **Create tag:**
   ```bash
   git tag {version}
   git push origin {version}
   ```

6. **Generate changelog:**
   ```bash
   # Get commits since last tag
   git log {previous-tag}..HEAD --oneline
   ```

7. **Build and package project:**
   - Run `npm run build` if build script exists
   - Package dist/ directory into zip file

8. **Create GitHub Release:**
   ```bash
   gh release create {version} \
     --title "{project-name} {version}" \
     --notes-file release-notes.md \
     ./{project-name}-{version}.zip
   ```

### Step 5: Preview Release Workflow

1. **Get/create version number:**
   - Use user-specified version or increment from latest tag
   - Append `-preview` suffix: `v1.0.0-preview`

2. **Create preview branch:**
   ```bash
   git checkout -b preview-{version}
   ```

3. **Stage and commit:**
   ```bash
   git add .
   git commit -m "Preview release {version}"
   ```

4. **Push to preview branch:**
   ```bash
   git push origin preview-{version}
   ```

5. **Create tag:**
   ```bash
   git tag {version}-preview
   git push origin {version}-preview
   ```

6. **Build and package:**
   - Same as formal release

7. **Create GitHub Release:**
   ```bash
   gh release create {version}-preview \
     --title "{project-name} {version} (Preview)" \
     --notes-file release-notes.md \
     --prerelease \
     ./{project-name}-{version}-preview.zip
   ```

### Step 6: Package Node.js Project

1. **Check for build script:**
   ```bash
   npm run build
   ```

2. **Distribute files:**
   - Check `package.json` for `bin` field
   - Include `dist/` directory
   - Include any necessary config files

3. **Create zip package:**
   ```bash
   zip -r {project-name}-{version}.zip dist/ package.json README.md
   ```

### Step 7: Generate Release Notes

Create release notes in Chinese with the following structure:

```markdown
# {项目名} {版本号}

## 更新内容

### 新功能
- ...

### 修复
- ...

### 变更
- ...

## 安装说明

1. 下载下方的 `{项目名}-{版本号}.zip` 文件
2. 解压到目标目录
3. 运行 `npm install` 安装依赖
4. 运行 `npm start` 或执行相应的可执行文件

## 文件说明

- `{项目名}-{版本号}.zip`: 包含所有可运行文件
```

## Helper Scripts

The following helper scripts are available in the `scripts/` directory:

- `get-latest-tag.sh`: Get the latest git tag
- `bump-version.sh`: Increment version number
- `create-release.sh`: Create GitHub release with assets
- `package-project.sh`: Package Node.js project for distribution

## Error Handling

- If `gh` is not authenticated, prompt user to run `gh auth login`
- If git has uncommitted changes, ask user to commit or stash first
- If tag already exists, ask user to choose a different version
- If build fails, report error and ask user to fix before continuing

## Examples

**Create a new repository and push:**
```
User: "帮我把这个项目推送到 GitHub"
```

**Create a formal release:**
```
User: "发布一个正式版本 v1.0.0"
User: "创建一个 release"
```

**Create a preview release:**
```
User: "发布一个预览版本"
User: "创建 preview release"
```
