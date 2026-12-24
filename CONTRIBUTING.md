# ビルドと更新

データセットの概要は [README.md](README.md) にあります。ここにはこのリポジトリでデータセットをビルド・更新する手順を書きます。

```bash
git clone https://github.com/queria-io/dataset-shared.git shared  # 更新は git -C shared pull
uv sync
scripts/build.sh   # fdl checkout → python main.py → fdl commit
```

apps.bea.gov から、国民所得・生産勘定の一括ファイルと、地域経済勘定の ZIP を取得します（15 秒ほど）。API キーは要りません。毎週月曜に取り直します。

## 地域の統計表を足す

`pipelines/bea.py` の ZIP の一覧に、https://apps.bea.gov/regional/downloadzip.htm にある ZIP の名前を足します。
