CREATE TABLE data_science.tbl_pmp_extracts (
    patient_id VARCHAR(255),           -- Original subscriber ID from loans
    phone_no VARCHAR(255),           -- Patient MSISDN (phone number)
    template_id INTEGER,                  -- Notification template identifier
    date_created TIMESTAMP NOT NULL,      -- When this record was created
    message_type INTEGER NOT NULL,        -- Type of message 
    amount_outstanding FLOAT,             -- Outstanding amount in kes
    expected_repay_time TIMESTAMP,        -- Expected repayment time
    loan_time TIMESTAMP,                  -- When the loan was issued
    days_past_due INTEGER,                -- Days past due date
    provider_name VARCHAR(255) NOT NULL,  -- Provider name (jireh-health)
    message_sender VARCHAR(255) NOT NULL, -- Message sender (000000)
    current_limit FLOAT,                  -- Current loan limit in dollars
    loan_id VARCHAR(255)                -- Reference to original loan
);

-- 4. Notifications table (same as before with added loan reference)
CREATE TABLE data_science.tbl_notifications_new (
    loan_id VARCHAR(255),                 -- Optional reference to loan
    destination VARCHAR(255) NOT NULL,    -- References subscriber_fk from tbl_pmp_extracts
    template_id INTEGER,                  -- Notification template identifier
    date_created TIMESTAMP NOT NULL,      -- When the notification was created
    message_type INTEGER NOT NULL,        -- Type of message/notification
    message_params JSONB NOT NULL,        -- Flexible parameters for the message
    provider_name VARCHAR(255) NOT NULL,  -- Name of the provider/service
    message_sender VARCHAR(255) NOT NULL,-- Sender identifier
    status VARCHAR(50) DEFAULT 'pending', -- Delivery status
    date_sent TIMESTAMP,                  -- When the notification was actually sent
    delivery_attempts INT DEFAULT 0,      -- Number of delivery attempts
    error_message TEXT                   -- If delivery failed
);

-- Indexes for performance
-- Indexes for performance
    CREATE INDEX idx_pmp_extracts_subscriber ON data_science.tbl_pmp_extracts(phone_no);
    CREATE INDEX idx_pmp_extracts_loan ON data_science.tbl_pmp_extracts(loan_id);
    CREATE INDEX idx_pmp_extracts_date ON data_science.tbl_pmp_extracts(date_created);
    CREATE INDEX idx_notifications_destination ON data_science.tbl_notifications_new(destination);
    CREATE INDEX idx_notifications_loan ON data_science.tbl_notifications_new(loan_id);
    CREATE INDEX idx_notifications_date ON data_science.tbl_notifications_new(date_created);