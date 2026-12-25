#!/usr/bin/env bash
# 将当前已提交的站点运行文件发布到已授权的生产站点根目录。
#
# 用法（Git Bash / Linux / GitHub Actions）：
#   scripts/deploy-production.sh
#   DEPLOY_SHA=<full-sha> scripts/deploy-production.sh
#
# 前置条件：~/.ssh/config 已配置 Host amemoes-prod，或通过 PROD_SSH_TARGET 指定别名。
# 目标目录与备份位置不写入仓库：环境变量 PROD_SITE_ROOTS（每行一个已授权的站点 index
# 目录）和 PROD_DEPLOY_BASE（服务器私有 staging/备份基目录）由 GitHub Actions Secrets
# 注入；本机可从 ~/.ssh/amemoes-production.env 读取。

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SSH_TARGET="${PROD_SSH_TARGET:-amemoes-prod}"
SSH_OPTS=(-o BatchMode=yes -o ConnectTimeout=15 -o ServerAliveInterval=30 -o ServerAliveCountMax=3)

if [[ -z "${PROD_SITE_ROOTS:-}" || -z "${PROD_DEPLOY_BASE:-}" ]]; then
  LOCAL_CONFIG_FILE="${PROD_LOCAL_CONFIG_FILE:-$HOME/.ssh/amemoes-production.env}"
  if [[ -f "$LOCAL_CONFIG_FILE" ]]; then
    # shellcheck disable=SC1090
    source "$LOCAL_CONFIG_FILE"
  fi
fi
: "${PROD_SITE_ROOTS:?缺少 PROD_SITE_ROOTS（每行一个已授权的站点根目录）}"
: "${PROD_DEPLOY_BASE:?缺少 PROD_DEPLOY_BASE（服务器私有 staging 与备份目录）}"
PROD_DEPLOY_BASE="$(printf '%s' "$PROD_DEPLOY_BASE" | tr -d '\r\n')"
PROD_DEPLOY_BASE="${PROD_DEPLOY_BASE%/}"
if [[ "$PROD_DEPLOY_BASE" != /* || "$PROD_DEPLOY_BASE" == "/" ]]; then
  echo "PROD_DEPLOY_BASE 必须是非根目录的绝对路径。" >&2
  exit 1
fi

for tool in git tar ssh scp sha256sum mktemp find diff sed grep; do
  command -v "$tool" >/dev/null 2>&1 || { echo "缺少命令：$tool" >&2; exit 1; }
done

if [[ -n "$(git -C "$REPO_ROOT" status --porcelain)" ]]; then
  echo "工作区有未提交改动，请先提交并推送后再部署。" >&2
  exit 1
fi

COMMIT="${DEPLOY_SHA:-$(git -C "$REPO_ROOT" rev-parse HEAD)}"
COMMIT="$(printf '%s' "$COMMIT" | tr '[:upper:]' '[:lower:]')"
if [[ ! "$COMMIT" =~ ^[0-9a-f]{40}$ ]]; then
  echo "无效的提交哈希：$COMMIT" >&2
  exit 1
fi
if [[ "$(git -C "$REPO_ROOT" rev-parse HEAD)" != "$COMMIT" ]]; then
  echo "当前检出的 HEAD 与 DEPLOY_SHA 不一致，已中止。" >&2
  exit 1
fi
SHORT_SHA="${COMMIT:0:7}"

WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT
BUILD_DIR="$WORK_DIR/site"
ARCHIVE="$WORK_DIR/amemoes-site-production.tar.gz"
mkdir -p "$BUILD_DIR"

ROOTS_FILE="$WORK_DIR/site-roots.txt"
: > "$ROOTS_FILE"
ROOT_COUNT=0
while IFS= read -r root || [[ -n "$root" ]]; do
  root="${root%$'\r'}"
  [[ -z "$root" ]] && continue
  if [[ "$root" != /* || "$root" != */index ]]; then
    echo "PROD_SITE_ROOTS 中有无效的站点根目录；只接受以 /index 结尾的绝对路径。" >&2
    exit 1
  fi
  printf '%s\n' "$root" >> "$ROOTS_FILE"
  ROOT_COUNT=$((ROOT_COUNT + 1))
done <<< "$PROD_SITE_ROOTS"
if (( ROOT_COUNT != 4 )); then
  echo "PROD_SITE_ROOTS 应当恰好包含四个已授权站点目录。" >&2
  exit 1
fi

cp "$REPO_ROOT/index.html" "$REPO_ROOT/links.html" "$REPO_ROOT/changelog.html" \
   "$REPO_ROOT/appearance.css" "$REPO_ROOT/appearance.js" "$BUILD_DIR/"
cp -R "$REPO_ROOT/images" "$BUILD_DIR/images"

# 与 Pages 部署一致：把版本徽标的回退短哈希替换为本次提交的前 7 位。
for page in index.html links.html changelog.html; do
  sed -i -E "s|(data-commit-hash[^>]*>)[0-9a-f]{7}<|\1${SHORT_SHA}<|g" "$BUILD_DIR/$page"
  grep -Eq "data-commit-hash[^>]*>${SHORT_SHA}<" "$BUILD_DIR/$page"
done

for required in index.html links.html changelog.html appearance.css appearance.js images/mascot.webp; do
  test -f "$BUILD_DIR/$required"
done
test "$(find "$BUILD_DIR" -type f | wc -l)" -eq 14

tar -czf "$ARCHIVE" -C "$BUILD_DIR" .
ARCHIVE_SHA="$(sha256sum "$ARCHIVE" | cut -d' ' -f1)"
STAMP="$(date -u +%Y%m%d-%H%M%S)-${GITHUB_RUN_ID:-$$}"
REMOTE_STAGE="$PROD_DEPLOY_BASE/staging-$STAMP"
REMOTE_BACKUP="$PROD_DEPLOY_BASE/backups/$STAMP"
REMOTE_ARCHIVE="$REMOTE_STAGE/amemoes-site-production.tar.gz"

echo "提交：$COMMIT（短哈希 $SHORT_SHA）"
echo "上传目标：$SSH_TARGET（私有 staging 目录）"
ssh "${SSH_OPTS[@]}" "$SSH_TARGET" "set -euo pipefail; umask 077; mkdir -p '$REMOTE_STAGE'"
scp -q "${SSH_OPTS[@]}" "$ARCHIVE" "$SSH_TARGET:$REMOTE_ARCHIVE"
scp -q "${SSH_OPTS[@]}" "$ROOTS_FILE" "$SSH_TARGET:$REMOTE_STAGE/site-roots.txt"

REMOTE_SHA="$(ssh "${SSH_OPTS[@]}" "$SSH_TARGET" "sha256sum '$REMOTE_ARCHIVE' | cut -d' ' -f1")"
if [[ "$REMOTE_SHA" != "$ARCHIVE_SHA" ]]; then
  echo "上传后校验失败：本地 $ARCHIVE_SHA，远端 $REMOTE_SHA" >&2
  exit 1
fi
echo "上传校验通过：$ARCHIVE_SHA"

# 远端流程：先完整备份并验证旧站，再解压新站，最后逐目录替换并 diff。
# 目标根目录由 Secrets 注入并只传给远端脚本；日志不输出服务器路径。
ssh "${SSH_OPTS[@]}" "$SSH_TARGET" bash -s -- \
  "$REMOTE_STAGE" "$REMOTE_BACKUP" "$REMOTE_ARCHIVE" "$COMMIT" "$ARCHIVE_SHA" <<'REMOTE_SCRIPT'
set -euo pipefail
STAGE="$1"
BACKUP="$2"
ARCHIVE="$3"
COMMIT="$4"
ARCHIVE_SHA="$5"
SHORT_SHA="${COMMIT:0:7}"

mapfile -t ROOTS < "$STAGE/site-roots.txt"
if (( ${#ROOTS[@]} != 4 )); then
  echo "站点目标列表数量异常，已中止。" >&2
  exit 1
fi

for root in "${ROOTS[@]}"; do
  case "$root" in
    /*/index) ;;
    *) echo "站点目标配置无效，已中止。" >&2; exit 1 ;;
  esac
  test -d "$root" || { echo "站点目标目录不可用，已中止。" >&2; exit 1; }
done

umask 077
mkdir -p "$BACKUP"
for root in "${ROOTS[@]}"; do
  slug="$(basename "$(dirname "$root")")"
  tar -czpf "$BACKUP/$slug.tar.gz" -C "$(dirname "$root")" "$(basename "$root")"
  tar -tzf "$BACKUP/$slug.tar.gz" >/dev/null
done
( cd "$BACKUP" && sha256sum ./*.tar.gz > MANIFEST.sha256 )

mkdir -p "$STAGE/extracted"
tar --no-same-owner -xzf "$ARCHIVE" -C "$STAGE/extracted"
for required in index.html links.html changelog.html appearance.css appearance.js images/mascot.webp; do
  test -f "$STAGE/extracted/$required"
done
test "$(find "$STAGE/extracted" -type f | wc -l)" -eq 14
for page in index.html links.html changelog.html; do
  grep -Eq "data-commit-hash[^>]*>${SHORT_SHA}<" "$STAGE/extracted/$page"
done
find "$STAGE/extracted" -type d -exec chmod 755 {} +
find "$STAGE/extracted" -type f -exec chmod 644 {} +

deployed=0
for root in "${ROOTS[@]}"; do
  find "$root" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +
  cp -a "$STAGE/extracted/." "$root/"
  find "$root" -type d -exec chmod 755 {} +
  find "$root" -type f -exec chmod 644 {} +
  diff -qr "$STAGE/extracted" "$root" >/dev/null
  deployed=$((deployed + 1))
  echo "DEPLOYED site $deployed"
done

{
  printf 'DEPLOYED_AT=%s\n' "$(date -Is)"
  printf 'COMMIT=%s\n' "$COMMIT"
  printf 'ARCHIVE_SHA256=%s\n' "$ARCHIVE_SHA"
} > "$BACKUP/DEPLOYED.txt"
rm -rf "$STAGE"
printf 'PRODUCTION_DEPLOYED commit=%s sites=%d archives=%s\n' "$COMMIT" "$deployed" "$ARCHIVE_SHA"
REMOTE_SCRIPT

echo "生产部署完成：$ROOT_COUNT 个站点已更新；旧站备份已保存在服务器私有备份目录。"
