# Why do so many orders arrive late?

A SQL project on supply chain data: 65,752 orders placed from January 2015 to January 2018.

![Dashboard](images/dashboard.png)

## What I found

1. **57.3% of shipped orders were late** (36,048 of 62,897).
2. **First Class was late every single time.** It promises 1 day and always takes 2. The service is steady; the promise is wrong.
3. **Region makes little difference.** Late rates run from 53.3% to 58.8% across regions with at least 1,000 orders, and a chi-square test says gaps this small could be chance (p = 0.10). Between shipping methods the range is 39.8% to 100%.
4. **It isn't getting better.** The monthly late rate stays between 55.0% and 59.9% for three years.

## What I would tell the business

- **Promise 2 days for First Class.** The late rate falls from 57.3% to 42.0%, with nothing shipped any faster.
- **Promise 4 days for Second Class as well.** The late rate falls to 34.3%. This needs thought, because 4 days is the same promise as Standard Class.
- **Then look at why Second Class and Standard Class both take anything from 2 to 6 days.** Second Class customers get no faster delivery on average.

This assumes customers would still choose those services with a longer promise. The data can't show that.

## How it works

| Step | File | What it does |
|---|---|---|
| 1 | `sql/01_create_tables.sql` | Creates a raw table and four clean, linked tables |
| 2 | `sql/02_load_raw.sql` | Loads the CSV exactly as downloaded |
| 3 | `sql/03_clean_and_fill.sql` | Cleans the data and fills the tables |
| 4 | `sql/04_checks.sql` | Checks nothing was lost or changed by mistake |
| 5 | `sql/05_analysis.sql` | Answers ten questions |
| 6 | `python/region_test.py` | Tests whether region differences are chance |
| 7 | `dashboard/index.html` | Interactive dashboard: open it in any browser |

The tables: `customers` → `orders` → `order_items` ← `products`

## Problems I fixed in the data

- **One row is not one order.** The file has 180,519 rows, one for each product in an order. Counting rows would count most orders several times.
- **Cancelled orders have shipping times.** 2,855 cancelled or suspected fraud orders carry delivery days. I left them out of the late rate.
- **Three customers had their address in the wrong columns,** with the postcode in the state column.
- **Extra spaces** in region, product, category and department names.
- **Accents** that stop the file loading as UTF-8. It needs LATIN1.
- **Personal data** (names, streets, emails, passwords) was not carried into the clean tables.

## Run it yourself

You need PostgreSQL. Download `DataCoSupplyChainDataset.csv` from the link below and put it in this folder, then:

```bash
createdb supply
psql -d supply -f sql/01_create_tables.sql
psql -d supply -f sql/02_load_raw.sql
psql -d supply -f sql/03_clean_and_fill.sql
psql -d supply -f sql/04_checks.sql
psql -d supply -f sql/05_analysis.sql
```

## Limits

- The patterns are very regular, and each market only has orders in certain months. Treat this as practice data. I did not compare growth between markets for that reason.
- "Late" compares days to ship with days promised. The data has no separate date for when the customer received the order.
- The source doesn't say what currency the sales values are in.

## Data and credits

Constante, Fabian; Silva, Fernando; Pereira, António (2019), "DataCo SMART SUPPLY CHAIN FOR BIG DATA ANALYSIS", Mendeley Data, V5, doi: [10.17632/8gx2fvg2k6.5](https://data.mendeley.com/datasets/8gx2fvg2k6/5). Licence: CC BY 4.0. The files in `data/` are my cleaned version. The two larger ones are zipped.

Hassan Ijaz | [LinkedIn](https://www.linkedin.com/in/oohhassan)
