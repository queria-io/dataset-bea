# 米国経済分析局（BEA）の GDP・所得統計

米国商務省の経済分析局（BEA）が公表する GDP と所得の統計です。全国の国民所得・生産勘定（GDP、個人消費、物価など、1929 年から）と、州・郡・都市圏ごとの GDP、個人所得、個人消費、物価水準を持ちます。

| テーブル | 内容 |
| --- | --- |
| `national.nipa_observations` | 全国の系列×時期の値（年・四半期・月） |
| `national.nipa_series` | 全国の系列の一覧（名前、指標の種類、単位の倍率） |
| `national.nipa_table_lines` | BEA の統計表と系列の対応 |
| `regional.observations` | 地域×項目×時期の値（年・四半期） |
| `regional.tables` | 地域の統計表の一覧 |
| `regional.lines` | 統計表ごとの項目と単位 |
| `regional.areas` | 地域の一覧（全国、8 地域、州、郡、都市圏） |

## 出典と利用条件

- 出典: U.S. Bureau of Economic Analysis（https://www.bea.gov/）
- BEA の統計は[パブリックドメイン](https://www.bea.gov/help/faq/145)で、許可なく使えます。BEA は出典として書くことを求めています
- 横に並んだ時期を縦長の表に直しています。値は変えていません

## 使い方

実質 GDP の前期比年率（%）:

```sql
SELECT period_start, value
FROM bea.national.nipa_observations
WHERE series_code = 'A191RL' AND frequency = 'quarterly'
ORDER BY period_start;
```

最新の年の州ごとの名目 GDP（百万ドル）:

```sql
SELECT a.name, o.period_start, o.value
FROM bea.regional.observations o
JOIN bea.regional.areas a USING (geo_fips)
WHERE o.table_code = 'SAGDP1' AND o.line_code = 3 AND a.area_type = 'state'
QUALIFY o.period_start = max(o.period_start) OVER ()
ORDER BY o.value DESC;
```

郡ごとの 1 人あたり個人所得（ドル）:

```sql
SELECT a.name, o.value
FROM bea.regional.observations o
JOIN bea.regional.areas a USING (geo_fips)
WHERE o.table_code = 'CAINC1' AND o.line_code = 3 AND a.area_type = 'county'
  AND o.period_start = DATE '2024-01-01' AND o.value IS NOT NULL
ORDER BY o.value DESC;
```

統計表の題名から項目を探す:

```sql
SELECT t.table_code, t.title, l.line_code, l.description, l.unit
FROM bea.regional.lines l
JOIN bea.regional.tables t USING (table_code)
WHERE t.title ILIKE '%price parities%';
```

## ライセンス

このリポジトリのコードのライセンスは [MIT](LICENSE.md) です。データには適用されません。データの利用条件は、出典の説明を確認してください。
