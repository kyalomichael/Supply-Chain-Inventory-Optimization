# Supply Chain Delivery Performance Dashboard

A 3-page Power BI dashboard, backed by a Python and SQL analysis, of 180,519 order items (65,752 orders) from the public DataCo Smart Supply Chain dataset, covering January 2015 to January 2018. It shows how often deliveries are late, which shipping modes and regions drive the problem, and which fast-selling products are most exposed.

**Tools:** Power BI (DAX), Python (pandas), SQL (SQLite)

Built by Michael Kyalo ([LinkedIn](https://www.linkedin.com/in/kyalo-michael-7548483b5/))

**Data source:** *DataCo SMART SUPPLY CHAIN FOR BIG DATA ANALYSIS* by Constante, Silva and Pereira, Mendeley Data, DOI 10.17632/8gx2fvg2k6.5, licensed CC BY 4.0. The raw source CSV is not included; the cleaned export is available at `data/cleaned_supply_chain.csv`. You can [download the raw dataset from Mendeley Data](https://data.mendeley.com/datasets/8gx2fvg2k6/5).

> The dataset has no warehouse stock levels, so this project measures **delivery performance and sales velocity**, not inventory levels.

---

## Dashboard Preview

### Executive Overview
![Executive Overview](screenshots/Executive%20Overview.png)

### Regional Risk
![Regional Risk](screenshots/Regional%20Risk.png)

### SKU Velocity
![SKU Velocity](screenshots/SKU%20Inventory%20Velocity.png)

---

## Business Questions

1. How often are deliveries late, and which shipping modes are worst?
2. Which markets and regions have the most revenue tied up in late deliveries?
3. How do sales and late delivery rates change over time?
4. Which products sell fastest, and are they affected by late deliveries?

---

## Key Findings

**Scale:** 180,519 order items in 65,752 orders, with $36.78M in sales and $33.05M in net revenue. One order can contain several order items.

**1. More than half of deliveries are late.**
98,977 of 180,519 order items (54.8%) arrived late. Late items carry $18.08M of revenue, about 55% of net revenue. When a delivery is late, it is on average 1.62 days late.

**2. The premium shipping modes are the worst.**

| Shipping mode | Late rate |
|---|---|
| First Class | 95.3% |
| Second Class | 76.6% |
| Same Day | 45.7% |
| Standard Class | 38.1% |

First Class items ship on average 1.0 days later than scheduled and Second Class items about 2.0 days later. Standard Class, which carries most of the volume, is on schedule on average.

**3. It is not a regional or product problem.**
Late rates sit between 54.4% and 55.2% in all five markets, and the nine best-selling products are all between 54.5% and 55.2%. Shipping mode, not geography or product, is what separates good delivery from bad.

**4. Western Europe and Central America hold the most late revenue.**
Western Europe has $2.96M (16.4% of late revenue) and Central America $2.79M (15.5%), about 32% together. This follows their order volume rather than a worse late rate.

**5. A handful of products make up most of the business.**
Nine of 118 products sell more than 10 units a day and are late on more than half of their order items. Together they account for about 87% of all order items (156,434 of 180,519), so the delivery problem sits on the products that matter most.

| Product | Category | Units per day |
|---|---|---|
| Perfect Fitness Perfect Rip Deck | Cleats | 65.4 |
| Nike Men's Dri-FIT Victory Golf Polo | Women's Apparel | 55.9 |
| O'Brien Men's Neoprene Life Vest | Indoor/Outdoor Games | 51.3 |
| Nike Men's Free 5.0+ Running Shoe | Cardio Equipment | 32.6 |
| Under Armour Girls' Toddler Spine Surge Runni | Shop By Sport | 28.2 |
| Nike Men's CJ Elite 2 TD Football Cleat | Men's Footwear | 19.7 |
| Field & Stream Sportsman 16 Gun Fire Safe | Fishing | 15.4 |
| Pelican Sunstream 100 Kayak | Water Sports | 13.8 |
| Diamondback Women's Serene Classic Comfort Bi | Camping & Hiking | 12.2 |

(Product names are shortened in the source dataset.)

---

## Recommendations

These are hypotheses to test, based on the patterns above.

- **Audit the First Class and Second Class carrier agreements.** These modes are sold as faster options but are late 95% and 77% of the time. Either fix the delivery performance or stop promising the speed.
- **Check the scheduled delivery times.** Standard Class is on schedule on average while the premium modes are not, which suggests the promised times may be unrealistic.
- **Prioritise the nine high-velocity products.** They make up most of the volume, so a small improvement in how they ship has the largest effect.
- **Look at Western Europe and Central America first.** They hold the largest share of revenue on late deliveries.

---

## Method

1. **Clean and load (Python, pandas):** standardised column names, parsed dates, removed personal fields (emails, passwords, names, street and zip code), and loaded the data into SQLite as one fact table and two dimension tables. See `notebooks/01_supply_chain_etl_eda.ipynb`.
2. **Analyse (SQL):** seven queries answer the business questions. See `sql/analysis_queries.sql`.
3. **Visualise (Power BI):** a 3-page report built on one cleaned table, with DAX measures.

### Key measures

| Measure | Definition |
|---|---|
| Late Delivery Rate % | Share of order items flagged as late (`late_delivery_risk` = 1) |
| Revenue at Risk | Order item revenue on late items |
| Avg Days Late | Average of actual minus scheduled shipping days, for late items only |
| Units Sold per Day | Units sold divided by the number of days in the selected period |
| Priority SKUs | Products selling more than 10 units a day with a late rate above 50% |

---

## Data Notes

- **Order items vs orders:** the dataset has one row per order item. Counts of "order items" on the dashboard are rows, and counts of "orders" are distinct order IDs.
- **Late flag:** `late_delivery_risk` = 1 marks a late delivery in the source data.
- **Calendar months:** monthly charts group by calendar month across 2015 to 2018, so January (four years of data) looks larger than other months.
- **Late-period quirk:** from October 2017, monthly orders rise to about 2,100 while monthly sales fall from about $1.1M to $0.33M by January 2018. This looks like a quirk of the dataset and is not explained here.

---

## Files

- [`notebooks/01_supply_chain_etl_eda.ipynb`](notebooks/01_supply_chain_etl_eda.ipynb): cleaning, SQLite loading and SQL analysis
- [`sql/analysis_queries.sql`](sql/analysis_queries.sql): the SQL queries used in the analysis
- [`data/cleaned_supply_chain.csv`](data/cleaned_supply_chain.csv): cleaned dataset used for analysis and the Power BI report
- [`Supply chain and inventory optimization.pbix`](Supply%20chain%20and%20inventory%20optimization.pbix): the Power BI report (open with Power BI Desktop)
- [`screenshots/`](screenshots): dashboard page images

### How to reproduce

Download the raw dataset from Mendeley Data and save `DataCoSupplyChainDataset.csv` in the `data` folder next to `notebooks` and `sql`. Install pandas (`pip install pandas`), then run the notebook from top to bottom. It regenerates the checked-in cleaned CSV and builds a local SQLite database. The raw CSV and database are excluded from Git.

---

## About Me

I'm Michael Kyalo, an aspiring data analyst who enjoys turning raw operational data into clear answers for business teams. This project combines Python, SQL and Power BI, and I'm looking for a data analyst role where I can do the same with real business data.

**Tools:** SQL, Python (pandas), Power BI (DAX)

**Connect:** [LinkedIn](https://www.linkedin.com/in/kyalo-michael-7548483b5/) | [mikekyalo.c@gmail.com](mailto:mikekyalo.c@gmail.com)
