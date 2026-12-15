-- =====================================================================
-- 01_schema.sql  -  tables, keys and constraints
-- Requires MySQL 8.0.16+ (CHECK constraints are enforced from 8.0.16).
-- Run inside the target database (USE library_db; is done by script 00).
-- =====================================================================

-- ---------------------------------------------------------------------
-- library_settings : business rules kept as data so an admin can change
-- them without editing code (loan period, fine per day, ...).
-- ---------------------------------------------------------------------
CREATE TABLE library_settings (
    setting_key    VARCHAR(40)   NOT NULL,
    setting_value  DECIMAL(10,2) NOT NULL,
    description    VARCHAR(255)  NOT NULL,
    CONSTRAINT pk_library_settings PRIMARY KEY (setting_key),
    CONSTRAINT chk_setting_non_negative CHECK (setting_value >= 0),
    CONSTRAINT chk_setting_loan_period CHECK (setting_key <> 'loan_period_days' OR setting_value >= 1)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- authors
-- ---------------------------------------------------------------------
CREATE TABLE authors (
    author_id    INT          NOT NULL AUTO_INCREMENT,
    first_name   VARCHAR(50)  NOT NULL,
    last_name    VARCHAR(50)  NOT NULL,
    nationality  VARCHAR(50)  NULL,
    birth_year   SMALLINT     NULL,
    CONSTRAINT pk_authors PRIMARY KEY (author_id),
    CONSTRAINT uq_author_name UNIQUE (first_name, last_name),
    CONSTRAINT chk_author_birth_year CHECK (birth_year IS NULL OR birth_year BETWEEN 1000 AND 2025),
    CONSTRAINT chk_author_names CHECK (TRIM(first_name) <> '' AND TRIM(last_name) <> '')
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- books : one row per title. total_copies / available_copies are kept
-- in sync automatically by the triggers on book_copies.
-- ---------------------------------------------------------------------
CREATE TABLE books (
    book_id           INT           NOT NULL AUTO_INCREMENT,
    isbn              CHAR(13)      NOT NULL,
    title             VARCHAR(200)  NOT NULL,
    author_id         INT           NOT NULL,
    genre             VARCHAR(40)   NOT NULL DEFAULT 'General',
    publisher         VARCHAR(100)  NULL,
    publish_year      SMALLINT      NULL,
    total_copies      INT           NOT NULL DEFAULT 0,
    available_copies  INT           NOT NULL DEFAULT 0,
    added_on          DATE          NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT pk_books PRIMARY KEY (book_id),
    CONSTRAINT uq_books_isbn UNIQUE (isbn),
    CONSTRAINT fk_books_author FOREIGN KEY (author_id)
        REFERENCES authors (author_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_books_isbn CHECK (REGEXP_LIKE(isbn, '^97[89][0-9]{10}$')),
    CONSTRAINT chk_books_title CHECK (TRIM(title) <> ''),
    CONSTRAINT chk_books_copies CHECK (total_copies >= 0 AND available_copies BETWEEN 0 AND total_copies),
    CONSTRAINT chk_books_publish_year CHECK (publish_year IS NULL OR publish_year BETWEEN 1450 AND 2100)
) ENGINE = InnoDB;

CREATE INDEX idx_books_title ON books (title);
CREATE INDEX idx_books_genre ON books (genre);

-- ---------------------------------------------------------------------
-- book_copies : each physical copy on the shelf (has its own barcode).
-- ---------------------------------------------------------------------
CREATE TABLE book_copies (
    copy_id         INT          NOT NULL AUTO_INCREMENT,
    book_id         INT          NOT NULL,
    barcode         VARCHAR(20)  NOT NULL,
    copy_condition  ENUM('new','good','fair','damaged') NOT NULL DEFAULT 'new',
    status          ENUM('available','on_loan','maintenance','lost') NOT NULL DEFAULT 'available',
    shelf_location  VARCHAR(20)  NULL,
    acquired_date   DATE         NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT pk_book_copies PRIMARY KEY (copy_id),
    CONSTRAINT uq_book_copies_barcode UNIQUE (barcode),
    CONSTRAINT fk_copies_book FOREIGN KEY (book_id)
        REFERENCES books (book_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_copies_barcode CHECK (REGEXP_LIKE(barcode, '^[A-Z0-9-]{4,20}$'))
) ENGINE = InnoDB;

CREATE INDEX idx_copies_book_status ON book_copies (book_id, status);

-- ---------------------------------------------------------------------
-- members : library users. role decides what the app lets them do.
-- Passwords are stored as SHA-256(salt + password), never in plain text.
-- ---------------------------------------------------------------------
CREATE TABLE members (
    member_id        INT          NOT NULL AUTO_INCREMENT,
    first_name       VARCHAR(50)  NOT NULL,
    last_name        VARCHAR(50)  NOT NULL,
    email            VARCHAR(100) NOT NULL,
    phone            CHAR(10)     NULL,
    role             ENUM('member','librarian','admin') NOT NULL DEFAULT 'member',
    status           ENUM('active','suspended','expired') NOT NULL DEFAULT 'active',
    max_loans        TINYINT      NOT NULL DEFAULT 3,
    membership_date  DATE         NOT NULL DEFAULT (CURRENT_DATE),
    password_salt    CHAR(16)     NOT NULL,
    password_hash    CHAR(64)     NOT NULL,
    CONSTRAINT pk_members PRIMARY KEY (member_id),
    CONSTRAINT uq_members_email UNIQUE (email),
    CONSTRAINT chk_members_email CHECK (REGEXP_LIKE(email, '^[^@ ]+@[^@ ]+\\.[a-z]{2,}$')),
    CONSTRAINT chk_members_phone CHECK (phone IS NULL OR REGEXP_LIKE(phone, '^[0-9]{10}$')),
    CONSTRAINT chk_members_max_loans CHECK (max_loans BETWEEN 1 AND 10)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- loans : one row each time a copy is issued.
-- loan_date / due_date default inside trg_loans_before_insert.
-- ---------------------------------------------------------------------
CREATE TABLE loans (
    loan_id           INT      NOT NULL AUTO_INCREMENT,
    copy_id           INT      NOT NULL,
    member_id         INT      NOT NULL,
    loan_date         DATE     NOT NULL DEFAULT (CURRENT_DATE),
    due_date          DATE     NULL,
    status            ENUM('active','returned') NOT NULL DEFAULT 'active',
    renewal_count     TINYINT  NOT NULL DEFAULT 0,
    issued_by         INT      NULL,
    reminder_sent_on  DATE     NULL,
    CONSTRAINT pk_loans PRIMARY KEY (loan_id),
    CONSTRAINT fk_loans_copy FOREIGN KEY (copy_id)
        REFERENCES book_copies (copy_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_loans_member FOREIGN KEY (member_id)
        REFERENCES members (member_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_loans_issued_by FOREIGN KEY (issued_by)
        REFERENCES members (member_id) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT chk_loans_due_after_loan CHECK (due_date > loan_date),
    CONSTRAINT chk_loans_renewals CHECK (renewal_count BETWEEN 0 AND 10)
) ENGINE = InnoDB;

CREATE INDEX idx_loans_member_status ON loans (member_id, status);
CREATE INDEX idx_loans_status_due ON loans (status, due_date);

-- ---------------------------------------------------------------------
-- returns : one row when a loan is closed (at most one per loan).
-- ---------------------------------------------------------------------
CREATE TABLE returns (
    return_id            INT          NOT NULL AUTO_INCREMENT,
    loan_id              INT          NOT NULL,
    return_date          DATE         NOT NULL DEFAULT (CURRENT_DATE),
    condition_on_return  ENUM('good','fair','damaged','lost') NOT NULL DEFAULT 'good',
    received_by          INT          NULL,
    remarks              VARCHAR(255) NULL,
    CONSTRAINT pk_returns PRIMARY KEY (return_id),
    CONSTRAINT uq_returns_loan UNIQUE (loan_id),
    CONSTRAINT fk_returns_loan FOREIGN KEY (loan_id)
        REFERENCES loans (loan_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_returns_received_by FOREIGN KEY (received_by)
        REFERENCES members (member_id) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- fines : created automatically by trg_returns_after_insert.
-- ---------------------------------------------------------------------
CREATE TABLE fines (
    fine_id       INT           NOT NULL AUTO_INCREMENT,
    loan_id       INT           NOT NULL,
    member_id     INT           NOT NULL,
    fine_type     ENUM('overdue','damage','lost') NOT NULL DEFAULT 'overdue',
    days_overdue  INT           NOT NULL DEFAULT 0,
    amount        DECIMAL(8,2)  NOT NULL,
    issued_date   DATE          NOT NULL DEFAULT (CURRENT_DATE),
    status        ENUM('unpaid','paid','waived') NOT NULL DEFAULT 'unpaid',
    paid_date     DATE          NULL,
    CONSTRAINT pk_fines PRIMARY KEY (fine_id),
    CONSTRAINT uq_fines_loan_type UNIQUE (loan_id, fine_type),
    CONSTRAINT fk_fines_loan FOREIGN KEY (loan_id)
        REFERENCES loans (loan_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_fines_member FOREIGN KEY (member_id)
        REFERENCES members (member_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_fines_amount CHECK (amount > 0),
    CONSTRAINT chk_fines_days CHECK (days_overdue >= 0),
    CONSTRAINT chk_fines_payment CHECK (
        (status = 'unpaid' AND paid_date IS NULL) OR
        (status <> 'unpaid' AND paid_date IS NOT NULL AND paid_date >= issued_date))
) ENGINE = InnoDB;

CREATE INDEX idx_fines_member_status ON fines (member_id, status);

-- ---------------------------------------------------------------------
-- audit_log : written by triggers for sensitive changes.
-- ---------------------------------------------------------------------
CREATE TABLE audit_log (
    log_id      BIGINT       NOT NULL AUTO_INCREMENT,
    table_name  VARCHAR(40)  NOT NULL,
    action      VARCHAR(20)  NOT NULL,
    record_id   INT          NOT NULL,
    details     VARCHAR(500) NULL,
    changed_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_audit_log PRIMARY KEY (log_id)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- default business rules
-- ---------------------------------------------------------------------
INSERT INTO library_settings (setting_key, setting_value, description) VALUES
    ('loan_period_days',      14.00, 'Days a book may be kept before it is due'),
    ('fine_per_day',           5.00, 'Overdue fine per day (Rs.)'),
    ('max_overdue_fine',     500.00, 'Maximum overdue fine for one loan (Rs.)'),
    ('damage_fee',           150.00, 'Fee when a copy is returned damaged (Rs.)'),
    ('lost_book_fee',        800.00, 'Replacement fee when a copy is lost (Rs.)'),
    ('fine_block_threshold', 200.00, 'Unpaid fines at or above this block new loans (Rs.)'),
    ('reminder_days',          3.00, 'Remind members this many days before the due date'),
    ('max_renewals',           2.00, 'How many times one loan can be renewed');
