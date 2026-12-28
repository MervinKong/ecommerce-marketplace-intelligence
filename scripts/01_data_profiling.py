# Step 2
# Import libraries
import pandas as pd
from pathlib import Path

# Define the folder containing our raw datasets
raw_folder = Path("data/raw")

# Find all CSV files within the folder
csv_files = list(raw_folder.glob("*.csv"))

# Display the number of CSV files found
print("Number of CSV files:", len(csv_files))

# Display the name of each CSV file
for file in csv_files:
    print(file.name)

# Step 3
# Create an empty dictionary to store our datasets
datasets = {}

# Load each CSV file into a DataFrame
for file in csv_files:
    datasets[file.stem] = pd.read_csv(file)

# Display the dimensions of each dataset
for name, df in datasets.items():
    print(name, df.shape)

# Step 5
# Retrieve the orders DataFrame from the dictionary
orders = datasets["olist_orders_dataset"]

# Inspect the first five orders
print(orders.head())

# Inspect the structure of the orders dataset
orders.info()

# Step 6
# Define a reusable function to profile a dataset
def profile_dataset(name, df):

    # Display the dataset name
    print("\n" + "=" * 60)
    print("Dataset:", name)
    print("=" * 60)

    # Display dataset dimensions
    print("Number of rows:", df.shape[0])
    print("Number of columns:", df.shape[1])

    # Count duplicate rows
    print("Duplicate rows:", df.duplicated().sum())

#Step 7
        # Create a column-level data quality summary
    summary = pd.DataFrame({
        "data_type": df.dtypes,
        "missing_count": df.isna().sum(),
        "missing_percentage": df.isna().mean() * 100,
        "unique_count": df.nunique()
    })

    # Round missing percentages to two decimal places
    summary["missing_percentage"] = (
        summary["missing_percentage"].round(2)
    )

    # Sort columns by missing percentage
    summary = summary.sort_values(
        by="missing_percentage",
        ascending=False
    )

    # Display the complete summary
    print(summary.to_string())

    # Return the summary for future use
    return summary

# Step 8
# Create a dictionary to store all profiling results
profiling_results = {}

# Run the profiling function on every dataset
for name, df in datasets.items():

    profiling_results[name] = profile_dataset(name, df)

# Step 9
# Define the folder for our data quality reports
report_folder = Path("reports/data_quality")

# Create the folder if it does not already exist
report_folder.mkdir(parents=True, exist_ok=True)

# Export each profiling summary as a CSV file
for name, summary in profiling_results.items():

    output_path = report_folder / f"{name}_profile.csv"

    summary.to_csv(output_path, index_label="column_name")

print("\nAll profiling reports exported successfully.")

# Step 10
# Define a function to validate potential primary keys
def validate_primary_key(name, df, columns):

    # Count rows with missing key values
    missing = df[columns].isna().any(axis=1).sum()

    # Count repeated combinations of key values
    duplicates = df.duplicated(subset=columns).sum()

    # Display validation results
    print("\nDataset:", name)
    print("Candidate key:", columns)
    print("Missing keys:", missing)
    print("Duplicate keys:", duplicates)

#Step 11
# Validate primary keys for individual datasets

validate_primary_key(
    "Customers",
    datasets["olist_customers_dataset"],
    ["customer_id"]
)

validate_primary_key(
    "Orders",
    datasets["olist_orders_dataset"],
    ["order_id"]
)

validate_primary_key(
    "Products",
    datasets["olist_products_dataset"],
    ["product_id"]
)

validate_primary_key(
    "Sellers",
    datasets["olist_sellers_dataset"],
    ["seller_id"]
)

# Validate composite primary keys

validate_primary_key(
    "Order Items",
    datasets["olist_order_items_dataset"],
    ["order_id", "order_item_id"]
)

validate_primary_key(
    "Payments",
    datasets["olist_order_payments_dataset"],
    ["order_id", "payment_sequential"]
)

validate_primary_key(
    "Reviews",
    datasets["olist_order_reviews_dataset"],
    ["order_id", "review_id"]
)

# Step 13
# Define a function to validate foreign key relationships
def validate_foreign_key(child, parent, column):

    # Identify non-missing keys absent from the parent table
    orphan_records = child[
        child[column].notna() &
        ~child[column].isin(parent[column])
    ]

    print("Foreign key:", column)
    print("Orphan records:", len(orphan_records))

# Step 14
# Store individual datasets for easier reference
orders = datasets["olist_orders_dataset"]
customers = datasets["olist_customers_dataset"]
items = datasets["olist_order_items_dataset"]
products = datasets["olist_products_dataset"]
sellers = datasets["olist_sellers_dataset"]

# Validate relationships between tables
print("\nOrders to Customers")
validate_foreign_key(orders, customers, "customer_id")

print("\nOrder Items to Orders")
validate_foreign_key(items, orders, "order_id")

print("\nOrder Items to Products")
validate_foreign_key(items, products, "product_id")

print("\nOrder Items to Sellers")
validate_foreign_key(items, sellers, "seller_id")

#Step 15
# Retrieve remaining datasets
payments = datasets["olist_order_payments_dataset"]
reviews = datasets["olist_order_reviews_dataset"]

# Validate remaining order relationships
print("\nPayments to Orders")
validate_foreign_key(payments, orders, "order_id")

print("\nReviews to Orders")
validate_foreign_key(reviews, orders, "order_id")

# Retrieve category translation dataset
categories = datasets["product_category_name_translation"]

# Validate category translation primary key
validate_primary_key(
    "Categories",
    categories,
    ["product_category_name"]
)

# Check whether all known product categories have translations
print("\nProducts to Categories")
validate_foreign_key(
    products,
    categories,
    "product_category_name"
)