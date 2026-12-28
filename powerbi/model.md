
# Power BI Data Model

## Data Source

PostgreSQL database: ecommerce_analysis

## Imported Tables

| SQL View | Power BI Table | Granularity |
|---|---|---|
| vw_bi_orders | Orders | One row per order |
| vw_bi_items | Items | One row per order item |
| vw_bi_calendar | Calendar | One row per date |
| vw_customer_rfm | Customer RFM | One row per customer |

## Relationships

- Calendar[calendar_date] to Orders[purchase_date]
  - One-to-many
  - Single-direction filtering
  - Active

- Orders[order_id] to Items[order_id]
  - One-to-many
  - Single-direction filtering
  - Active

Customer RFM is intentionally disconnected because it
represents a historical customer snapshot.

## Measures

DAX measure definitions are available in `measures.dax`.

## Customer Segmentation

Customers are classified into five segments based on
recency, frequency and monetary value:

- Active Repeat
- Inactive Repeat
- High-Value One-Time
- Recent One-Time
- Other One-Time

The classification uses a 90-day recency threshold and
the 75th percentile of customer spending.

## Reporting Currency

Brazilian Real (BRL).

## Report Pages

1. Executive Overview
2. Product Performance
3. Customer Intelligence
4. Seller Performance
5. Logistics Performance

DEFINE
    MEASURE 'Orders'[Total Orders] = COUNTROWS('Orders')
    MEASURE 'Orders'[Delivered Orders] = CALCULATE(
    [Total Orders],
    'Orders'[order_status] = "delivered"
)
    MEASURE 'Orders'[Delivered GMV] = CALCULATE(
    SUM('Orders'[merchandise_value]),
    'Orders'[order_status] = "delivered"
)
    MEASURE 'Orders'[Average Order Value] = CALCULATE(
    AVERAGE('Orders'[merchandise_value]),
    'Orders'[order_status] = "delivered"
)
    MEASURE 'Orders'[Unique Customers] = CALCULATE(
    DISTINCTCOUNT('Orders'[customer_unique_id]),
    'Orders'[order_status] = "delivered"
)
    MEASURE 'Orders'[On-time Delivery Rate] = DIVIDE(
    CALCULATE(
        [Delivered Orders],
        'Orders'[delivery_status] = "On time"
    ),
    CALCULATE(
        [Delivered Orders],
        'Orders'[delivery_status] IN {"On time", "Late"}
    )
)
    MEASURE 'Orders'[Cancellation Rate] = DIVIDE(
    CALCULATE(
        [Total Orders],
        'Orders'[order_status] = "canceled"
    ),
    [Total Orders]
)
    MEASURE 'Orders'[Previous Month GMV] = CALCULATE(
    [Delivered GMV],
    PREVIOUSMONTH('Calendar'[calendar_date])
)
    MEASURE 'Orders'[MoM GMV Growth] = VAR CurrentGMV = [Delivered GMV]
VAR PreviousGMV = [Previous Month GMV]

RETURN
    IF(
        ISBLANK(CurrentGMV) ||
        ISBLANK(PreviousGMV),
        BLANK(),
        DIVIDE(
            CurrentGMV - PreviousGMV,
            PreviousGMV
        )
    )
    MEASURE 'Orders'[Average Delivery Days] = CALCULATE(
    AVERAGE('Orders'[delivery_days]),
    'Orders'[order_status] = "delivered"
)
    MEASURE 'Orders'[Late Delivery Rate] = IF(
    NOT ISBLANK([On-time Delivery Rate]),
    1 - [On-time Delivery Rate]
)
    MEASURE 'Orders'[Average Review Score] = CALCULATE(
    AVERAGE('Orders'[average_review_score]),
    'Orders'[order_status] = "delivered"
)
    MEASURE 'Orders'[Delivery Outcomes] = CALCULATE(
    [Delivered Orders],
    KEEPFILTERS(
        'Orders'[delivery_status] IN {"On time", "Late"}
    )
)
    MEASURE 'Orders'[Reviewed Orders] = CALCULATE(
    COUNT('Orders'[average_review_score]),
    'Orders'[order_status] = "delivered"
)
    MEASURE 'Items'[Item GMV] = CALCULATE(
    SUM('Items'[price]),
    'Orders'[order_status] = "delivered"
)
    MEASURE 'Items'[Items Sold] = CALCULATE(
    COUNTROWS('Items'),
    'Orders'[order_status] = "delivered"
)
    MEASURE 'Items'[Products Sold] = CALCULATE(
    DISTINCTCOUNT('Items'[product_id]),
    'Orders'[order_status] = "delivered"
)
    MEASURE 'Items'[Average Selling Price] = DIVIDE(
    [Item GMV],
    [Items Sold]
)
    MEASURE 'Items'[Category GMV Share] = DIVIDE(
    [Item GMV],
    CALCULATE(
        [Item GMV],
        REMOVEFILTERS('Items'[product_category])
    )
)
    MEASURE 'Items'[Category Rank] = IF(
    ISINSCOPE('Items'[product_category]) &&
    NOT ISBLANK([Item GMV]),
    RANKX(
        ALL('Items'[product_category]),
        [Item GMV],
        ,
        DESC,
        DENSE
    )
)
    MEASURE 'Items'[Active Sellers] = CALCULATE(
    DISTINCTCOUNT('Items'[seller_id]),
    'Orders'[order_status] = "delivered"
)
    MEASURE 'Items'[Seller Orders] = CALCULATE(
    DISTINCTCOUNT('Items'[order_id]),
    'Orders'[order_status] = "delivered"
)
    MEASURE 'Items'[Average Seller GMV] = DIVIDE(
    [Item GMV],
    [Active Sellers]
)
    MEASURE 'Items'[Top 10 Seller GMV Share] = VAR SellerSales =
    FILTER(
        ADDCOLUMNS(
            VALUES('Items'[seller_id]),
            "@SellerGMV", [Item GMV]
        ),
        NOT ISBLANK([@SellerGMV])
    )

VAR TopSellers =
    TOPN(
        10,
        SellerSales,
        [@SellerGMV], DESC,
        'Items'[seller_id], ASC
    )

RETURN
    DIVIDE(
        SUMX(TopSellers, [@SellerGMV]),
        [Item GMV]
    )
    MEASURE 'Customer RFM'[RFM Customers] = COUNTROWS('Customer RFM')
    MEASURE 'Customer RFM'[Repeat Customers] = CALCULATE(
    [RFM Customers],
    KEEPFILTERS('Customer RFM'[frequency] >= 2)
)
    MEASURE 'Customer RFM'[Repeat Customer Rate] = DIVIDE(
    COALESCE([Repeat Customers], 0),
    [RFM Customers]
)
    MEASURE 'Customer RFM'[Customer GMV] = SUM('Customer RFM'[monetary])
    MEASURE 'Customer RFM'[Average Customer Spend] = DIVIDE(
    [Customer GMV],
    [RFM Customers]
)
    MEASURE 'Customer RFM'[Average Purchase Frequency] = AVERAGE('Customer RFM'[frequency])
    MEASURE 'Customer RFM'[Customer GMV Share] = DIVIDE(
    [Customer GMV],
    CALCULATE(
        [Customer GMV],
        REMOVEFILTERS('Customer RFM'[Customer Segment])
    )
)

EVALUATE
    SUMMARIZECOLUMNS(
        "Total Orders", [Total Orders],
        "Delivered Orders", [Delivered Orders],
        "Delivered GMV", [Delivered GMV],
        "Average Order Value", [Average Order Value],
        "Unique Customers", [Unique Customers],
        "On-time Delivery Rate", [On-time Delivery Rate],
        "Cancellation Rate", [Cancellation Rate],
        "Previous Month GMV", [Previous Month GMV],
        "MoM GMV Growth", [MoM GMV Growth],
        "Average Delivery Days", [Average Delivery Days],
        "Late Delivery Rate", [Late Delivery Rate],
        "Average Review Score", [Average Review Score],
        "Delivery Outcomes", [Delivery Outcomes],
        "Reviewed Orders", [Reviewed Orders],
        "Item GMV", [Item GMV],
        "Items Sold", [Items Sold],
        "Products Sold", [Products Sold],
        "Average Selling Price", [Average Selling Price],
        "Category GMV Share", [Category GMV Share],
        "Category Rank", [Category Rank],
        "Active Sellers", [Active Sellers],
        "Seller Orders", [Seller Orders],
        "Average Seller GMV", [Average Seller GMV],
        "Top 10 Seller GMV Share", [Top 10 Seller GMV Share],
        "RFM Customers", [RFM Customers],
        "Repeat Customers", [Repeat Customers],
        "Repeat Customer Rate", [Repeat Customer Rate],
        "Customer GMV", [Customer GMV],
        "Average Customer Spend", [Average Customer Spend],
        "Average Purchase Frequency", [Average Purchase Frequency],
        "Customer GMV Share", [Customer GMV Share]
    )