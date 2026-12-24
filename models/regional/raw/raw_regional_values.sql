select * from read_parquet('data/regional/*.parquet', union_by_name = true)
