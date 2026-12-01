# library-management-db

A PostgreSQL-based library management system with a Python script for running queries.
## Database Relationships

The following diagram represents the relationships between the tables
in the Library Management Database.

![Database Relationship Diagram](image/relationship_table.png)

## Tables

- `authors`: author details
- `books`: book details with ISBN, year and copy counts
- `members`: library members
- `book_authors`: links books to authors (many-to-many)
- `borrowings`: tracks which member borrowed which book

## Query Performance Optimization

An index was created on the `borrowings` table to improve query performance.

### Before Indexing

Query execution before creating the index.

![Before Index](image/before1.png)

### After Indexing

Query execution after creating the index.

![After Index](image/after2.png)

## Setup

1. Install PostgreSQL and Python 3.
2. Install the dependency:
   ```bash
   pip install psycopg2-binary python-dotenv
   ```
3. Create a database and run the schema:
   ```bash
   psql -U <username> -d <database> -f schema.sql
   ```
4. Create a `.env` file in the project folder:
   ```
   DB_HOST=localhost
   DB_NAME=<database>
   DB_USER=<username>
   DB_PASSWORD=<password>
   DB_PORT=5432
   ```
5. 5. Run the script:
   ```bash
   python library.py
   ```

## Files

- `schema.sql`: table definitions
- `library.py`: Python script to connect and run queries
- `.env`: database credentials (not committed)
