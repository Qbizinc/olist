# olist
Repository for dbt cloud, Omni, and Snowflake

## Layers

| Schema | Contents |
|---|---|
| `RAW` | Olist CSV sources (not built by dbt) |
| `BRONZE` | Staging views over `RAW` and the Airflow-landed `AF_*` tables |
| `SILVER` | Cleaned, integrated entities at their natural grain. Kept for the Looker and Omni views that read them |
| `GOLD` | Conformed star schema (`models/gold/core`, contracts enforced) and area marts (`models/gold/marts`) |

GOLD and SILVER both have `DIM_CUSTOMER`, `DIM_PRODUCT` and `FCT_ORDER_ITEMS`. dbt names the GOLD
ones `gold_*` and sets the table name with `alias`.

## Area metrics

Sales, Finance and Logistics each own a mart and a set of metrics (`models/_groups.yml`). The same
metric name means a different thing per area:

| Metric | Sales | Finance | Logistics |
|---|---|---|---|
| Revenue | Item price, every status, by purchase month | Payments on delivered orders, net of vouchers, by delivered month | — |
| Orders | Orders placed | Orders delivered | Orders handed to the carrier |
| Average Order Value | Revenue / orders | Revenue / orders | — |
| On-Time Rate | Seller handed items to the carrier by the shipping limit | — | Delivered by the date promised to the customer |
| Freight | — | Freight on delivered orders | Freight on orders handed to the carrier |

Semantic models and metrics are in `models/gold/_semantic.yml`, and BI exposures in
`models/_exposures.yml`.
