# Advanced Sales Analytics: Project Report

End-to-end sales analytics on a star-schema data warehouse (`DataWarehouseAnalytics`, Gold layer), covering sales trends, product performance, customer segmentation and two reusable SQL reporting views.

## Key Results

| Metric | Value |
|---|---|
| Total revenue | $29.35M |
| Units sold | 60,404 |
| Orders | 27,657 |
| Active customers | 18,482 |
| Average order value | $1,061 |

- Bikes generate **96.5%** of revenue; Road Bikes alone are about half of all sales.
- 2013 revenue reached **$16.3M**, with sales climbing steadily into December.
- VIP customers are **9%** of the base but deliver about **37%** of revenue.
- **79%** of customers are new, so repeat-purchase conversion is the largest growth lever.

## Analysis Covered

- Change-over-time analysis (monthly and yearly trends, seasonality)
- Cumulative analysis (running totals and moving averages)
- Performance analysis (product vs. its average and prior year)
- Part-to-whole analysis (category contribution)
- Data segmentation (product cost bands, customer VIP / Regular / New)
- Reporting views: `gold.report_customers` and `gold.report_products`

## Repository Structure

```
client-project-report/
├── README.md
├── report/
│   └── Project_Report_Presentation.pdf
├── data/
│   ├── dim_customers.csv
│   ├── dim_products.csv
│   └── fact_sales.csv
└── sql/
    └── SQLquery_ADVANCE_ANALYTICS.sql
```

## Tools

SQL Server (T-SQL): CTEs, window functions, date aggregation, views.

## Author

**Roshan Adepu**, Enthusiast Analyst
Email: roshanadeapu@gmail.com
LinkedIn: [linkedin.com/in/roshanadepu](https://www.linkedin.com/in/roshanadepu)
