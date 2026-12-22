---
name: arxiv-download
description: arXiv論文の本文をローカルにダウンロードする。arxiv IDまたは論文タイトルを受け取り、HTML版(優先)→ar5iv→PDFのフォールバックで取得。レート制限(10秒/回)とキャッシュ付き。ユーザーが「arxivから論文をダウンロードして」「論文の本文を取得して」「<arxiv_id>をダウンロード」などと言ったときに使う。
---

# arXiv 論文ダウンロード

この SKILL.md と同じディレクトリにあるスクリプトを実行する。WebFetch で本文を取るより大幅に速い。

```bash
python <skill-dir>/arxiv_download.py 2501.00663
# → <skill-dir>/cache/2501.00663.html
```

stdout に出たパス（HTML または PDF）を Read で読む。タイトルしか分からない場合は、先に WebSearch で arxiv ID を特定する。

- `arxiv.org/html` → `ar5iv.labs.arxiv.org/html` → `arxiv.org/pdf` の順に試す。どれも取れなければ `FAILED` で終了するので、他のソースを探す。
- リクエストは10秒に1回に制限される。並列に呼び出しても直列化されるので安全。
- キャッシュ先は環境変数 `ARXIV_CACHE_DIR` で変更できる。
- 社内プロキシ環境では `export.arxiv.org`（API）に接続できないことがある。このスクリプトは使っていない。
