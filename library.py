import os
import psycopg2
from dotenv import load_dotenv

load_dotenv()

conn = psycopg2.connect(
    host=os.getenv("DB_HOST", "localhost"),
    dbname=os.getenv("DB_NAME", "library"),
    user=os.getenv("DB_USER"),
    password=os.getenv("DB_PASSWORD"),
    port=os.getenv("DB_PORT", 5432),
)

author_name = input("Author name: ")

query = """
    SELECT b.title
    FROM books b
    JOIN book_authors ba ON ba.book_id = b.book_id
    JOIN authors a       ON a.author_id = ba.author_id
    WHERE a.name = %s;
"""

try:
    with conn, conn.cursor() as cur:
        cur.execute(query, (author_name,)) 
        rows = cur.fetchall()
        if rows:
            for (title,) in rows:
                print(title)
        else:
            print("No books found.")
finally:
    conn.close()

