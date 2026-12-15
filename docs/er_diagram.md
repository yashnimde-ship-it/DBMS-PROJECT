# ER Diagram

Rendered image (for the printed report): [er_diagram.png](er_diagram.png). Source: [er_diagram.mmd](er_diagram.mmd) (Mermaid; GitHub renders the block below).

![ER diagram](er_diagram.png)

```mermaid
erDiagram
    AUTHORS ||--o{ BOOKS : writes
    BOOKS ||--o{ BOOK_COPIES : "has copies"
    BOOK_COPIES ||--o{ LOANS : "is lent in"
    MEMBERS ||--o{ LOANS : borrows
    MEMBERS |o--o{ LOANS : "issues (staff)"
    LOANS ||--o| RETURNS : "is closed by"
    MEMBERS |o--o{ RETURNS : "receives (staff)"
    LOANS ||--o{ FINES : "may incur"
    MEMBERS ||--o{ FINES : owes

    AUTHORS {
        int author_id PK
        varchar first_name "NOT NULL, UNIQUE(first,last)"
        varchar last_name "NOT NULL"
        varchar nationality
        smallint birth_year "CHECK 1000-2025"
    }
    BOOKS {
        int book_id PK
        char isbn UK "CHECK ^97[89][0-9]{10}$"
        varchar title "NOT NULL"
        int author_id FK
        varchar genre "DEFAULT General"
        varchar publisher
        smallint publish_year "CHECK 1450-2100"
        int total_copies "trigger-maintained"
        int available_copies "trigger-maintained"
        date added_on
    }
    BOOK_COPIES {
        int copy_id PK
        int book_id FK
        varchar barcode UK
        enum copy_condition "new/good/fair/damaged"
        enum status "available/on_loan/maintenance/lost"
        varchar shelf_location
        date acquired_date
    }
    MEMBERS {
        int member_id PK
        varchar first_name "NOT NULL"
        varchar last_name "NOT NULL"
        varchar email UK "CHECK format"
        char phone "CHECK 10 digits"
        enum role "member/librarian/admin"
        enum status "active/suspended/expired"
        tinyint max_loans "CHECK 1-10"
        date membership_date
        char password_salt
        char password_hash "SHA-256"
    }
    LOANS {
        int loan_id PK
        int copy_id FK
        int member_id FK
        date loan_date "DEFAULT today"
        date due_date "CHECK > loan_date"
        enum status "active/returned"
        tinyint renewal_count
        int issued_by FK
        date reminder_sent_on
    }
    RETURNS {
        int return_id PK
        int loan_id FK "UNIQUE"
        date return_date
        enum condition_on_return "good/fair/damaged/lost"
        int received_by FK
        varchar remarks
    }
    FINES {
        int fine_id PK
        int loan_id FK "UNIQUE(loan,type)"
        int member_id FK
        enum fine_type "overdue/damage/lost"
        int days_overdue "CHECK >= 0"
        decimal amount "CHECK > 0"
        date issued_date
        enum status "unpaid/paid/waived"
        date paid_date
    }
    LIBRARY_SETTINGS {
        varchar setting_key PK
        decimal setting_value "CHECK >= 0"
        varchar description
    }
    AUDIT_LOG {
        bigint log_id PK
        varchar table_name
        varchar action
        int record_id
        varchar details
        timestamp changed_at
    }
```

Notation: `||` exactly one, `o|` zero or one, `o{` zero or more. `LIBRARY_SETTINGS` and `AUDIT_LOG` stand alone; they are read and written by triggers and procedures, not linked by foreign keys.
