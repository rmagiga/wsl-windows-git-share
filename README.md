# WSL Windows Git Share

Windows と WSL (Windows Subsystem for Linux) 間で GitHub SSH 設定を共有するためのスクリプトです。

## 概要

このスクリプトは、Windows 上で設定済みの SSH キーペアを WSL 環境にコピーし、GitHub への SSH 接続とGit設定を自動的にセットアップします。Windows と WSL で同じ Git 環境を共有したい場合に便利です。

## 機能

- **SSH キーの共有**: Windows の `~/.ssh/` ディレクトリから WSL に SSH キーをコピー
- **パーミッション設定**: SSH キーの適切なパーミッション設定（600/644/700）
- **SSH 設定ファイルのコピー**: SSH config ファイルが存在する場合は自動でコピー
- **GitHub 接続テスト**: SSH 接続が正常に機能するかのテスト
- **Git ユーザー設定の同期**: Windows の `.gitconfig` から名前とメールアドレスを取得し、WSL に適用
- **コマンドライン引数サポート**: WSL ユーザー名や Windows ユーザー名の指定が可能

## 前提条件

1. Windows 上で既に GitHub 用の SSH キーが生成・設定済みであること
2. WSL (Ubuntu など) が正常に動作していること
3. Windows と WSL 間でファイルシステムがマウントされていること（`/mnt/c/` 経由でアクセス可能）

> 事前に [Github公式](https://docs.github.com/ja/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent) を参考にして、**id_ed25519** のSSHキー作成と **config**のgit接続設定ファイルを作成しておいてください。
> /mnt/c/Users/**Windowsユーザーフォルダ**/.ssh 内にファイルが存在する必要があります。

## 使用方法

### 基本的な使用法

```bash
# デフォルト設定で実行（推奨）
./setup_github_ssh.sh

# Windows ユーザー名を指定して実行
./setup_github_ssh.sh myusername

# WSL ユーザー名を指定して実行
./setup_github_ssh.sh -u myubuntu

# 両方のユーザー名を指定して実行
./setup_github_ssh.sh -u myubuntu mywindowsuser
```

### オプション

| オプション | 説明 |
|-----------|------|
| `-h, --help` | ヘルプメッセージを表示 |
| `-u, --wsl-user` | WSL ユーザー名を指定（デフォルト: 現在のユーザー） |

### 引数

| 引数 | 説明 |
|------|------|
| `WINDOWS_USERNAME` | Windows ユーザー名（省略可、PowerShell から自動取得） |

## 処理の流れ

1. **引数解析**: コマンドライン引数を解析し、ユーザー名を決定
2. **Windows ユーザー名の取得**: PowerShell を使用して自動取得（指定がない場合）
3. **SSH キーのコピー**: Windows の SSH キー（`id_ed25519`）を WSL にコピー
4. **SSH 設定のコピー**: SSH config ファイルが存在する場合はコピー
5. **パーミッション設定**: SSH ディレクトリとファイルに適切な権限を設定
6. **GitHub 接続テスト**: `ssh -T git@github.com` で接続確認
7. **Git 設定の同期**: Windows の `.gitconfig` から名前とメールアドレスを取得し、WSL に設定

## エラー対処

### よくある問題

1. **Windows ユーザー名を取得できない場合**
   ```bash
   ./setup_github_ssh.sh [WindowsUsername]
   ```
   として Windows ユーザー名を明示的に指定してください。

2. **SSH キーが見つからない場合**
   - Windows 上で SSH キーが正しく生成されているか確認
   - SSH キーのパスが `C:\Users\[Username]\.ssh\` にあることを確認

3. **GitHub 接続に失敗する場合**
   - 初回接続時は `yes` を入力してホストキーを受け入れる
   - SSH キーが GitHub に正しく登録されているか確認

## ファイル構成

```
.
├── setup_github_ssh.sh    # メインスクリプト
└── README.md              # このファイル
```

## 対象ファイル

### コピーされるファイル
- `~/.ssh/id_ed25519` (秘密鍵)
- `~/.ssh/config` (SSH 設定ファイル、存在する場合)

### 参照されるファイル
- `C:\Users\[Username]\.gitconfig` (Git ユーザー設定)

## セキュリティ注意事項

- SSH 秘密鍵は機密情報です。適切なパーミッション（600）が自動で設定されます
- WSL 環境のセキュリティ確保に注意してください
- 共有環境では使用前にセキュリティポリシーを確認してください

## ライセンス

このスクリプトはオープンソースです。自由に使用・改変してください。
