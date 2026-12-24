"""米国経済分析局（BEA）の国民所得・生産勘定（NIPA）と地域経済勘定の一括ファイルを取得する。

- NIPA: 系列・表の一覧と、年・四半期・月の値のテキスト。値は縦長
- 地域経済勘定: 表ごとの zip。中の CSV は 1 列が 1 時期の横長なので、縦長の Parquet に直す
"""

import csv
import logging
import re
import zipfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import duckdb

from shared.fetch import download

logger = logging.getLogger("pipelines")

USER_AGENT = "dataset-bea"
NIPA = "https://apps.bea.gov/national/Release/TXT"
NIPA_FILES = ["SeriesRegister", "TablesRegister", "NipaDataA", "NipaDataQ", "NipaDataM"]
REGIONAL = "https://apps.bea.gov/regional/zip"
WORKERS = 4

# 地域経済勘定の zip。州の表は全部、郡の表は GDP と個人所得の主なもの
REGIONAL_ZIPS = [
    "SAGDP",  # 州の GDP（年）
    "SQGDP",  # 州の GDP（四半期）
    "SAINC",  # 州の個人所得・雇用（年）
    "SQINC",  # 州の個人所得（四半期）
    "SAPCE",  # 州の個人消費支出
    "SASUMMARY",  # 州の主要な指標
    "SARPP",  # 州の物価水準と実質個人所得
    "MARPP",  # 都市圏の物価水準と実質個人所得
    "PARPP",  # 州のうち都市圏と都市圏の外の物価水準
    "CAGDP1",  # 郡の GDP の概要
    "CAGDP2",  # 郡の産業別の名目 GDP
    "CAGDP9",  # 郡の産業別の実質 GDP
    "CAINC1",  # 郡の個人所得の概要
    "CAINC4",  # 郡の個人所得と雇用
    "CAINC30",  # 郡の経済の概要
]
# 全地域が入ったファイルだけを読む（同じ zip に州ごとのファイルもある）
ALL_AREAS = re.compile(r"_(ALL_AREAS|STATE|MSA|PORT)_\d{4}_\d{4}\.csv$")


def convert(name: str, body: bytes, out: Path) -> list[str]:
    """横長の CSV を縦長の Parquet に直し、表のコード・題名・更新日の記載を返す。"""
    lines = body.decode("latin-1").splitlines()
    # 末尾の注記は 1 列だけの行。表の題名と更新日がここにある
    rows = [line for line in lines if len(next(csv.reader([line]), [])) > 1]
    notes = [line.strip('" ') for line in lines[-6:] if line not in rows]
    code = next(csv.reader([rows[1]]))[3].strip()
    title = next((n.split(":", 1)[1].strip() for n in notes if n.startswith(f"{code}:")), None)
    updated = next((n for n in notes if n.startswith("Last updated")), None)
    if title is None or updated is None:
        raise RuntimeError(f"{name}: 題名か更新日の注記が見つからない: {notes}")
    source = out / f"{code}.csv"
    source.write_text("\n".join(rows))
    with duckdb.connect() as con:
        con.sql(f"""
            copy (
                unpivot (select * from read_csv('{source}', header = true, all_varchar = true, quote = '"'))
                on columns('^[0-9]{{4}}(:Q[1-4])?$') into name period value value
            ) to '{out / f"{code}.parquet"}' (format parquet)
        """)
    source.unlink()
    return [code, title, updated]


def fetch_regional(zip_name: str, out: Path) -> list[list[str]]:
    path = out / f"{zip_name}.zip"
    download(f"{REGIONAL}/{zip_name}.zip", path, user_agent=USER_AGENT, timeout=300)
    # 無い zip を頼むと、200 で HTML が返る
    if not zipfile.is_zipfile(path):
        raise RuntimeError(f"{zip_name}: zip ではない応答が返った")
    with zipfile.ZipFile(path) as archive:
        tables = [convert(n, archive.read(n), out) for n in archive.namelist() if ALL_AREAS.search(n)]
    path.unlink()
    logger.info("%s: %d 表", zip_name, len(tables))
    return [[*t, zip_name] for t in tables]


def fetch_all(out: Path) -> None:
    regional = out / "regional"
    regional.mkdir(parents=True, exist_ok=True)
    with ThreadPoolExecutor(WORKERS) as pool:
        nipa = [
            pool.submit(download, f"{NIPA}/{n}.txt", out / f"{n}.txt", user_agent=USER_AGENT, timeout=300)
            for n in NIPA_FILES
        ]
        tables = [t for found in pool.map(lambda z: fetch_regional(z, regional), REGIONAL_ZIPS) for t in found]
        for f in nipa:
            f.result()
    with (out / "regional_tables.csv").open("w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["table_code", "title", "updated", "zip_name"])
        writer.writerows(tables)
