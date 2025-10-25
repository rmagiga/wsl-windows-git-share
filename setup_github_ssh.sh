#!/usr/bin/env bash
set -e

# ヘルプ表示関数
show_help() {
  cat << EOF
GitHub SSH設定スクリプト

使用方法:
  $0 [オプション] [WINDOWS_USERNAME]

引数:
  WINDOWS_USERNAME    WindowsユーザーのUser名（省略可、デフォルト: PowerShellから取得）

オプション:
  -h, --help         このヘルプを表示
  -u, --wsl-user     WSLユーザー名を指定（デフォルト: 現在のユーザー）

例:
  $0                    # デフォルトユーザー名を使用
  $0 myuser             # Windowsユーザー名を指定
  $0 -u myubuntu        # WSLユーザー名のみ指定
  $0 -u myubuntu myuser # 両方指定

EOF
}

# デフォルト値
EXPECTED_WSL_USER="$(whoami)"
# PowerShellからWindowsユーザー名を取得
DEFAULT_WIN_USER=$(powershell.exe -Command "[System.Environment]::UserName" 2>/dev/null | tr -d '\r\n' || echo "")
WIN_USER=""

# コマンドライン引数の解析
while [[ $# -gt 0 ]]; do
  case $1 in
    -h|--help)
      show_help
      exit 0
      ;;
    -u|--wsl-user)
      EXPECTED_WSL_USER="$2"
      shift
      shift
      ;;
    --wsl-user=*)
      EXPECTED_WSL_USER="${1#*=}"
      shift
      ;;
    -*)
      echo "エラー: 不明なオプション $1"
      show_help
      exit 1
      ;;
    *)
      if [ -z "$WIN_USER" ]; then
        WIN_USER="$1"
      else
        echo "エラー: 複数のWindowsユーザー名が指定されました"
        show_help
        exit 1
      fi
      shift
      ;;
  esac
done

# Windowsユーザー名のデフォルト値設定
if [ -z "$WIN_USER" ]; then
  if [ -n "$DEFAULT_WIN_USER" ]; then
    WIN_USER="$DEFAULT_WIN_USER"
    echo "デフォルトWindowsユーザー名を使用: $WIN_USER"
  else
    echo "エラー: Windowsユーザー名を取得できませんでした。手動で指定してください。"
    echo ""
    show_help
    exit 1
  fi
fi

# WSLユーザー名（確認用）
WSL_USER="$(whoami)"
if [ "$WSL_USER" != "$EXPECTED_WSL_USER" ]; then
  echo "警告: 現在のユーザーは $WSL_USER です（$EXPECTED_WSL_USER ではありません）"
fi

# Windows上のSSHディレクトリ
WIN_SSH_DIR="/mnt/c/Users/${WIN_USER}/.ssh"

# WSL上のSSHディレクトリ
WSL_SSH_DIR="$HOME/.ssh"

echo "==> WindowsからSSHキーをコピーします"
mkdir -p "$WSL_SSH_DIR"
cp -f "${WIN_SSH_DIR}/id_ed25519" "$WSL_SSH_DIR/"
cp -f "${WIN_SSH_DIR}/id_ed25519.pub" "$WSL_SSH_DIR/"

# SSH config も存在すればコピー
if [ -f "${WIN_SSH_DIR}/config" ]; then
  cp -f "${WIN_SSH_DIR}/config" "$WSL_SSH_DIR/"
fi

# パーミッションを修正
chmod 700 "$WSL_SSH_DIR"
chmod 600 "$WSL_SSH_DIR/id_ed25519"
chmod 644 "$WSL_SSH_DIR/id_ed25519.pub"
[ -f "$WSL_SSH_DIR/config" ] && chmod 600 "$WSL_SSH_DIR/config"

echo "==> GitHub接続テスト (ssh -T -o StrictHostKeyChecking=accept-new git@github.com)"
ssh -T -o StrictHostKeyChecking=accept-new git@github.com || echo "※GitHubへの初回接続時は 'yes' を入力してください。"

# === Gitのユーザー設定 ===
# WindowsのGit設定を参照
WIN_GIT_CONFIG="/mnt/c/Users/${WIN_USER}/.gitconfig"

if [ -f "$WIN_GIT_CONFIG" ]; then
  echo "==> WindowsのGit設定をWSLに反映します"
  NAME=$(grep -E '^\s*name\s*=' "$WIN_GIT_CONFIG" | head -n1 | cut -d= -f2- | xargs)
  EMAIL=$(grep -E '^\s*email\s*=' "$WIN_GIT_CONFIG" | head -n1 | cut -d= -f2- | xargs)
  
  if [ -n "$NAME" ] && [ -n "$EMAIL" ]; then
    git config --global user.name "$NAME"
    git config --global user.email "$EMAIL"
    echo "→ Gitユーザー設定を適用しました: $NAME <$EMAIL>"
  else
    echo "⚠️ WindowsのGit設定からユーザー情報を取得できませんでした。"
  fi
else
  echo "⚠️ Windows側の .gitconfig が見つかりませんでした。手動で設定してください。"
fi

echo "✅ 設定完了: SSH鍵とGitユーザー設定をWSLにコピーしました。"

