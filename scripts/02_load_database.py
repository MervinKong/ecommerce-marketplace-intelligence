#Step 25
# Import PostgreSQL connection library
import psycopg

# Import getpass to securely enter the database password
from getpass import getpass

# Establish a connection to our PostgreSQL database
conn = psycopg.connect(
    host="localhost",
    port=5432,
    dbname="ecommerce_analysis",
    user="postgres",
    password=getpass("Enter PostgreSQL password: ")
)

# Confirm successful connection
print("Database connected successfully!")

#Step 26
# Create a cursor to execute SQL commands
cursor = conn.cursor()

# Execute an SQL query
cursor.execute("SELECT current_database();")

# Retrieve the query result
result = cursor.fetchone()

print("Current database:", result)

#Step 27
# Retrieve all tables within our database
cursor.execute("""
    SELECT table_name
    FROM information_schema.tables
    WHERE table_schema = 'public'
      AND table_type = 'BASE TABLE'
    ORDER BY table_name;
""")

# Retrieve all query results
tables = cursor.fetchall()

# Display every table name
for table in tables:
    print(table[0])

#Step 28
# Import required libraries
import pandas as pd
import psycopg
from psycopg import sql
from pathlib import Path
from getpass import getpass

# Define the location of our raw datasets
raw_folder = Path("data/raw")

# Map SQL table names to their corresponding CSV files
table_mapping = {
    "customers": "olist_customers_dataset.csv",
    "categories": "product_category_name_translation.csv",
    "products": "olist_products_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "orders": "olist_orders_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "payments": "olist_order_payments_dataset.csv",
    "reviews": "olist_order_reviews_dataset.csv"
}

#Step 29
# Define a reusable data transformation function
def transform_data(table_name, df):

    # Standardise postal code prefixes
    if table_name == "customers":
        df["customer_zip_code_prefix"] = (
            df["customer_zip_code_prefix"].str.zfill(5)
        )

    elif table_name == "sellers":
        df["seller_zip_code_prefix"] = (
            df["seller_zip_code_prefix"].str.zfill(5)
        )

    # Convert product count and length fields to integers
    elif table_name == "products":

        integer_columns = [
            "product_name_lenght",
            "product_description_lenght",
            "product_photos_qty"
        ]

        for column in integer_columns:
            df[column] = pd.to_numeric(
                df[column].replace("", pd.NA)
            ).astype("Int64")

    return df

#Step 30
# Define a reusable function to load data into PostgreSQL
def load_table(cursor, table_name, df):

    # Prepare the SQL COPY command with explicit column names
    copy_command = sql.SQL(
        "COPY {} ({}) FROM STDIN WITH (FORMAT CSV, HEADER TRUE)"
    ).format(
        sql.Identifier(table_name),
        sql.SQL(", ").join(
            sql.Identifier(column) for column in df.columns
        )
    )

    # Transfer the DataFrame into PostgreSQL
    with cursor.copy(copy_command) as copy:
        copy.write(df.to_csv(index=False))

    print(f"{table_name}: {len(df)} rows loaded")

#Step 31
# Connect to PostgreSQL
with psycopg.connect(
    host="localhost",
    port=5432,
    dbname="ecommerce_analysis",
    user="postgres",
    password=getpass("Enter PostgreSQL password: ")
) as conn:

    with conn.cursor() as cursor:

        print("Database connected successfully!\n")

        # Process every dataset
        for table_name, file_name in table_mapping.items():

            # Check that the destination table is empty
            cursor.execute(
                sql.SQL("SELECT COUNT(*) FROM {}").format(
                    sql.Identifier(table_name)
                )
            )

            if cursor.fetchone()[0] != 0:
                raise ValueError(f"{table_name} is not empty.")

            # Extract data from CSV
            file_path = raw_folder / file_name

            df = pd.read_csv(
                file_path,
                dtype=str,
                keep_default_na=False
            )

            # Transform data
            df = transform_data(table_name, df)

            # Load data into PostgreSQL
            load_table(cursor, table_name, df)

            # Validate imported row count
            cursor.execute(
                sql.SQL("SELECT COUNT(*) FROM {}").format(
                    sql.Identifier(table_name)
                )
            )

            database_count = cursor.fetchone()[0]

            if database_count != len(df):
                raise ValueError("Row count mismatch!")

print("\nETL pipeline completed successfully!")

