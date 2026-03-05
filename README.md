# docker-ubuntu-rdp

## 1. プロジェクト概要
Docker を利用して Ubuntu 24.04 + XFCE4 の RDP 環境を提供するコンテナイメージです。

## 2. 使い方
### 2.1. Dockerイメージのビルド
プロジェクトのルートディレクトリで以下のコマンドを実行し, Docker イメージをビルドします。  
イメージ名やタグは適宜変更してください。

```bash
docker build -t docker-ubuntu-rdp .
```

#### 2.2. コンテナの起動
以下のコマンドでコンテナを実行します。

```bash
docker run -d \
    -p 13389:3389 \
    --name my-docker-ubuntu-rdp \
    -e USERNAME=user \
    -e USER_PASSWORD=password \
    docker-ubuntu-rdp
```

or

```bash
docker run -d \
    -p 13389:3389 \
    --name my-docker-ubuntu-rdp \
    --env-file .env  \
    docker-ubuntu-rdp
```

#### 2.2.1 公開ポート
コンテナが公開するポートは以下の通りです。

| ポート番号 | 説明 |
| --- | --- |
| `3389` | RDP 接続用ポート |

#### 2.2.2 環境変数
`-e` オプションや `--env-file` オプションで環境変数を設定することでコンテナの構成を変更できます。

| 環境変数名 | 説明 | 例 | デフォルト値 |
| --- | --- | --- | --- |
| `USERNAME` | ログインユーザー名 | `ubuntu` | `user` |
| `USER_PASSWORD` | ログインパスワード | `penguin` | `password` |

### 3. 既知の不具合
- RDP 接続時日本語入力できない(Mozcに変更できない)
    - ibus を restart することでできるようになる場合もあり
- RDP 接続時音声が出力されない
