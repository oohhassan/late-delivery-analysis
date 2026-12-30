# Build the same dashboard in Power BI

Power BI Desktop only runs on Windows, so do this on a Windows PC. It is free and you don't need to sign in to build a report.

## 1. Load the data
Unzip `orders.csv.zip` and `order_items.csv.zip` first. Then go to Home > Get data > Text/CSV. Load these four files from `data/`: `customers`, `products`, `orders`, `order_items`.

## 2. Check the links (Model view)
Each should be one-to-many. Drag to create any that are missing.
- `customers[customer_id]` to `orders[customer_id]`
- `orders[order_id]` to `order_items[order_id]`
- `products[product_id]` to `order_items[product_id]`

## 3. Add the measures (Home > New measure, one at a time)

```DAX
Shipped Orders = CALCULATE(COUNTROWS(orders), orders[is_cancelled] = FALSE())

Late Orders = CALCULATE(COUNTROWS(orders), orders[is_late] = TRUE())

Late Rate = DIVIDE([Late Orders], [Shipped Orders])

Average Days Taken = CALCULATE(AVERAGE(orders[days_actual]), orders[is_cancelled] = FALSE())

Late Value = CALCULATE(SUM(order_items[line_total]), orders[is_late] = TRUE())
```

Set `Late Rate` to percentage with one decimal place.

## 4. Check before you draw anything
Put each measure on a card. You should see **62,897** shipped, **36,048** late, **57.3%** late rate and about **18.08 million** late value. If a number is different, check the links in step 2.

## 5. Page 1: Overview
- Four cards: Shipped Orders, Late Orders, Late Rate, Late Value
- Bar chart: `orders[shipping_mode]` by Late Rate, sorted high to low
- Line chart: `orders[order_date]` by month, with Late Rate. Start the axis at 0.
- Slicers: `orders[market]` and the year of `orders[order_date]`

## 6. Page 2: Causes
- Table: `shipping_mode`, `days_promised` (set to Minimum), Average Days Taken, Late Rate
- Bar chart: `orders[region]` by Late Rate
- What-if: Modeling > New parameter > Numeric range. Name it `First Class Promise`, whole number, 0 to 6, step 1, default 1. Then add:

```DAX
Late Rate With New Promise =
VAR NewPromise = SELECTEDVALUE('First Class Promise'[First Class Promise], 1)
VAR StillLate =
    COUNTROWS(
        FILTER(
            orders,
            orders[is_cancelled] = FALSE()
                && orders[days_actual]
                    > IF(orders[shipping_mode] = "First Class", NewPromise, orders[days_promised])
        )
    )
RETURN DIVIDE(StillLate, [Shipped Orders])
```

Move the slider to 2. The card should show **42.0%**.

## 7. Save proof
Save the `.pbix`, take a screenshot of each page and add both to the project folder. Only then add Power BI to this project on your CV.
