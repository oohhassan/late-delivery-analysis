-- STEP 2: load the downloaded file into raw_orders
-- Run this with psql from the folder that holds the CSV.
-- LATIN1 matters: the file has accents in it and fails to load as UTF-8.

\copy raw_orders FROM 'DataCoSupplyChainDataset.csv' WITH (FORMAT csv, HEADER true, ENCODING 'LATIN1')

SELECT count(*) AS rows_loaded FROM raw_orders;   -- should be 180519
