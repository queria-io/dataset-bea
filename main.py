"""米国経済分析局（BEA）のデータパイプライン。

1. bea: 国民所得・生産勘定と地域経済勘定の一括ファイルを取得して data/ に書く
2. dbt: dbt ビルド
"""

import logging
from pathlib import Path

from dbt.cli.main import dbtRunner

from pipelines import bea

logging.basicConfig(level=logging.INFO, format="%(message)s")


def dbt_build():
    dbt = dbtRunner()
    for command in (["deps"], ["build"], ["docs", "generate"]):
        if not dbt.invoke(command).success:
            raise SystemExit(f"dbt {' '.join(command)} failed")


def fetch():
    bea.fetch_all(Path("data"))


def main():
    fetch()
    dbt_build()


if __name__ == "__main__":
    main()
