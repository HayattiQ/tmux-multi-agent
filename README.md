# tmux-multi-agent

PC ごとに tmux 環境をそろえるための最小構成です。  
このリポジトリには秘密情報を置かず、共通設定だけを管理します。

## 含まれるもの

- `.tmux.conf`: 全 PC で共通化する設定
- `.tmux.local.conf.example`: PC 依存の上書き例
- `bootstrap.sh`: tmux / TPM の導入と設定ファイル配置

## セットアップ

```bash
git clone https://github.com/HayattiQ/tmux-multi-agent.git
cd tmux-multi-agent
chmod +x bootstrap.sh
./bootstrap.sh
```

## 運用

1. `~/.tmux.local.conf` を PC ごとに編集
2. tmux 起動後、`Ctrl-a` `I` で TPM プラグインをインストール
3. 設定変更後は `Ctrl-a` `r` で再読み込み

## 注意

- 機密情報（API キー、トークンなど）はこのリポジトリに保存しない
- マシン依存値は `~/.tmux.local.conf` 側に置く
