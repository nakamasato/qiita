---
name: qiita-articles
description: nakamasato が過去に Qiita に書いた記事（docs/ 配下の Markdown）を検索・参照する。「過去の Qiita 記事を探して」「以前書いた〜の記事」や、新しい記事・ブログを書き始めるとき（関連記事のリンク、重複確認、過去記事との整合性チェック）に使う。
allowed-tools: Bash(${CLAUDE_SKILL_DIR}/scripts/search.sh:*), Bash(curl -s https://qiita.com/api/v2/*), Read, Grep
---

# Qiita 過去記事の参照

記事は `${CLAUDE_SKILL_DIR}/../../docs/<YYYYMMDD>_<id>.md` に保存されている。先頭は frontmatter（title / tags）で、記事 URL は `https://qiita.com/nakamasato/items/<id>`。

## 検索

```bash
${CLAUDE_SKILL_DIR}/scripts/search.sh <キーワード> [キーワード...]   # 複数指定は OR、大文字小文字を区別しない
${CLAUDE_SKILL_DIR}/scripts/search.sh --tag <タグ>                 # frontmatter の tags 行だけを検索
${CLAUDE_SKILL_DIR}/scripts/search.sh --tags                       # 全タグの使用回数（多い順）
${CLAUDE_SKILL_DIR}/scripts/search.sh --list                       # 全記事のタイトル一覧
```

出力は `ヒット数<TAB>日付<TAB>タイトル<TAB>タグ<TAB>URL` をヒット数の多い順に最大 10 件。本文が必要な記事だけ Read で開く。

## 新しい記事を書くとき

1. 記事のテーマから検索キーワードを 3〜5 個選び（製品名、技術名、タグ）、検索する。
2. 上位の記事のタイトルとタグを見て、本文を読む記事を最大 3 件に絞る。
3. 次を報告する。
   - 関連記事: タイトル・URL・関連する理由を 1 行ずつ
   - 重複: 同じ内容を既に書いていれば、新規に書く価値があるかの判断
   - 矛盾: 過去記事の手順やバージョンが古くなっていそうな箇所
4. 新しい記事から過去記事へ貼るリンク候補（`[タイトル](URL)`）を示す。

過去記事の内容は書かれた時点のものなので、日付を添えて引用し、現在も有効だとは断定しない。

## 注意

- `docs/` は月次の自動更新 PR で更新されるため、直近に書いた記事は含まれないことがある。見つからないときは Qiita API で直接探す（認証なしで 1 時間 60 リクエストまで）。

  ```bash
  curl -s "https://qiita.com/api/v2/items?per_page=10&query=user:nakamasato+<キーワード>" | jq -r '.[] | [.created_at[:10], .title, (.tags|map(.name)|join(" ")), .url] | @tsv'
  ```

  本文は `.body` に Markdown で入っている。
