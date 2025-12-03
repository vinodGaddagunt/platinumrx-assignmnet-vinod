# PlatinumRx Assignment

Contents:
- SQL/  -> Hotel & Clinic schemas + queries (Postgres-compatible; works in MySQL 8+ with tiny changes)
- Python/ -> Two small scripts (time converter, remove duplicates)
- Spreadsheet/ -> Instructions & formulas for ticket/feedback tasks

How to use:
1. SQL: Run `01_*_Schema_and_Data.sql` to create tables and insert sample data. Then run `02_*_Queries.sql` and `04_Clinic_Queries.sql` to execute the answers.
2. Python: Run `python 01_time_converter.py` and `python 02_remove_duplicates.py`.
3. Spreadsheet: Follow the steps in `Spreadsheet/Instructions_and_Formulas.txt` to build Ticket and Feedback sheets.

Notes & Assumptions:
- SQL TIMESTAMP columns are used for booking_date / bill_date / datetime fields.
- Queries use Postgres functions like DATE_TRUNC and ::date. For MySQL 8+, replace DATE_TRUNC with DATE_FORMAT or appropriate expressions; replace '::date' with DATE('YYYY-MM-DD').
- For multi-row ties in “most/least” or rank-based questions, queries use RANK() so ties are included. Use ROW_NUMBER() if you prefer single-row tie-breaks.
