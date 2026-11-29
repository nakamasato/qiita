# Claude Code plugin

過去記事の検索と、新しい記事を書くときの関連記事の取得ができる plugin。

```
/plugin marketplace add nakamasato/qiita
/plugin install qiita@nakamasato-qiita
```

「Qiita の過去記事から〇〇に関連するものを探して」のように頼むと `qiita-articles` skill が使われる。
`docs/` は月次更新 PR で更新されるので、新しい記事を反映するには plugin を更新する。
