-- Strapped App - Azure PostgreSQL Database Schema
-- Database: strapped_production
-- Host: strapped-db.postgres.database.azure.com
-- SSL Mode: require

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =====================================================
-- USERS TABLE
-- =====================================================
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    phone_number VARCHAR(20),
    profile_image_url TEXT,
    has_completed_onboarding BOOLEAN DEFAULT FALSE,
    is_verified BOOLEAN DEFAULT FALSE,
    verification_status VARCHAR(20) DEFAULT 'none'
        CHECK (verification_status IN ('none', 'pending_face', 'pending_id', 'pending_review', 'verified', 'rejected')),
    total_earnings DECIMAL(12, 2) DEFAULT 0.00,
    available_balance DECIMAL(12, 2) DEFAULT 0.00,
    rating DECIMAL(3, 2) DEFAULT 5.00,
    total_recordings INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_verification_status ON users(verification_status);

-- =====================================================
-- USER VERIFICATION TABLE
-- =====================================================
CREATE TABLE user_verifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    face_image_url TEXT,
    face_confidence DECIMAL(5, 4),
    id_type VARCHAR(50),
    id_front_image_url TEXT,
    id_back_image_url TEXT,
    id_document_number VARCHAR(100),
    id_expiry_date DATE,
    status VARCHAR(20) DEFAULT 'pending'
        CHECK (status IN ('pending', 'approved', 'rejected', 'expired')),
    rejection_reason TEXT,
    reviewed_at TIMESTAMP WITH TIME ZONE,
    reviewed_by UUID REFERENCES users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_verifications_user ON user_verifications(user_id);
CREATE INDEX idx_verifications_status ON user_verifications(status);

-- =====================================================
-- JOBS TABLE
-- =====================================================
CREATE TABLE jobs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    required_duration_minutes INTEGER NOT NULL,
    pay_amount DECIMAL(10, 2) NOT NULL,
    bonus_amount DECIMAL(10, 2),
    latitude DECIMAL(10, 7) NOT NULL,
    longitude DECIMAL(10, 7) NOT NULL,
    location_name VARCHAR(255),
    radius_meters DECIMAL(10, 2) DEFAULT 500,
    status VARCHAR(20) DEFAULT 'open'
        CHECK (status IN ('open', 'in_progress', 'completed', 'expired', 'cancelled')),
    category VARCHAR(50) NOT NULL
        CHECK (category IN ('Event Coverage', 'Street Survey', 'Tourism', 'Business Review', 'Content Creation', 'Site Inspection', 'Other')),
    posted_by VARCHAR(255) NOT NULL,
    poster_user_id UUID REFERENCES users(id),
    applicants_count INTEGER DEFAULT 0,
    max_applicants INTEGER DEFAULT 10,
    requirements JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_jobs_status ON jobs(status);
CREATE INDEX idx_jobs_category ON jobs(category);
CREATE INDEX idx_jobs_location ON jobs USING gist (
    point(longitude, latitude)
);
CREATE INDEX idx_jobs_expires ON jobs(expires_at);

-- =====================================================
-- JOB APPLICATIONS TABLE
-- =====================================================
CREATE TABLE job_applications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    job_id UUID NOT NULL REFERENCES jobs(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    status VARCHAR(20) DEFAULT 'pending'
        CHECK (status IN ('pending', 'accepted', 'rejected', 'completed', 'cancelled')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(job_id, user_id)
);

CREATE INDEX idx_applications_job ON job_applications(job_id);
CREATE INDEX idx_applications_user ON job_applications(user_id);

-- =====================================================
-- RECORDINGS TABLE
-- =====================================================
CREATE TABLE recordings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    job_id UUID REFERENCES jobs(id),
    title VARCHAR(255),
    description TEXT,
    duration_seconds INTEGER DEFAULT 0,
    video_url TEXT,
    thumbnail_url TEXT,
    status VARCHAR(20) DEFAULT 'pending'
        CHECK (status IN ('pending', 'recording', 'uploading', 'processing', 'validated', 'rejected', 'paid')),
    earnings DECIMAL(10, 2) DEFAULT 0.00,
    latitude DECIMAL(10, 7),
    longitude DECIMAL(10, 7),
    location_name VARCHAR(255),
    gyroscope_validated BOOLEAN DEFAULT FALSE,
    forehead_position_confirmed BOOLEAN DEFAULT FALSE,
    gyroscope_data JSONB,
    video_metadata JSONB,
    rejection_reason TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    completed_at TIMESTAMP WITH TIME ZONE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_recordings_user ON recordings(user_id);
CREATE INDEX idx_recordings_job ON recordings(job_id);
CREATE INDEX idx_recordings_status ON recordings(status);
CREATE INDEX idx_recordings_created ON recordings(created_at DESC);

-- =====================================================
-- TRANSACTIONS TABLE
-- =====================================================
CREATE TABLE transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    amount DECIMAL(10, 2) NOT NULL,
    type VARCHAR(20) NOT NULL
        CHECK (type IN ('earning', 'withdrawal', 'bonus', 'refund')),
    status VARCHAR(20) DEFAULT 'pending'
        CHECK (status IN ('pending', 'completed', 'failed')),
    description TEXT,
    recording_id UUID REFERENCES recordings(id),
    job_id UUID REFERENCES jobs(id),
    payment_method VARCHAR(50),
    external_transaction_id VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_transactions_user ON transactions(user_id);
CREATE INDEX idx_transactions_type ON transactions(type);
CREATE INDEX idx_transactions_status ON transactions(status);
CREATE INDEX idx_transactions_created ON transactions(created_at DESC);

-- =====================================================
-- PAYMENT METHODS TABLE
-- =====================================================
CREATE TABLE payment_methods (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(20) NOT NULL
        CHECK (type IN ('bank_account', 'paypal', 'venmo')),
    is_default BOOLEAN DEFAULT FALSE,
    account_name VARCHAR(255),
    account_last_four VARCHAR(4),
    account_details_encrypted TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_payment_methods_user ON payment_methods(user_id);

-- =====================================================
-- NOTIFICATIONS TABLE
-- =====================================================
CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    body TEXT NOT NULL,
    type VARCHAR(50) NOT NULL,
    data JSONB,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_notifications_user ON notifications(user_id);
CREATE INDEX idx_notifications_read ON notifications(user_id, is_read);

-- =====================================================
-- REFRESH TOKENS TABLE
-- =====================================================
CREATE TABLE refresh_tokens (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token VARCHAR(500) UNIQUE NOT NULL,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    revoked_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_refresh_tokens_user ON refresh_tokens(user_id);
CREATE INDEX idx_refresh_tokens_token ON refresh_tokens(token);

-- =====================================================
-- UPDATED_AT TRIGGER
-- =====================================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply trigger to all tables with updated_at
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_verifications_updated_at BEFORE UPDATE ON user_verifications
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_jobs_updated_at BEFORE UPDATE ON jobs
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_applications_updated_at BEFORE UPDATE ON job_applications
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_recordings_updated_at BEFORE UPDATE ON recordings
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_transactions_updated_at BEFORE UPDATE ON transactions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_payment_methods_updated_at BEFORE UPDATE ON payment_methods
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =====================================================
-- HELPER VIEWS
-- =====================================================

-- User earnings summary
CREATE VIEW user_earnings_summary AS
SELECT
    u.id AS user_id,
    u.full_name,
    u.email,
    COALESCE(SUM(CASE WHEN t.type = 'earning' AND t.status = 'completed' THEN t.amount ELSE 0 END), 0) AS total_earned,
    COALESCE(SUM(CASE WHEN t.type = 'withdrawal' AND t.status = 'completed' THEN t.amount ELSE 0 END), 0) AS total_withdrawn,
    COALESCE(SUM(CASE WHEN t.type = 'bonus' AND t.status = 'completed' THEN t.amount ELSE 0 END), 0) AS total_bonuses,
    u.available_balance,
    u.total_recordings,
    u.rating
FROM users u
LEFT JOIN transactions t ON t.user_id = u.id
GROUP BY u.id, u.full_name, u.email, u.available_balance, u.total_recordings, u.rating;

-- Active jobs with distance calculation (parameterized via function)
CREATE OR REPLACE FUNCTION nearby_jobs(user_lat DECIMAL, user_lon DECIMAL, radius_km DECIMAL DEFAULT 10)
RETURNS TABLE (
    job_id UUID,
    title VARCHAR,
    pay_amount DECIMAL,
    distance_km DECIMAL,
    category VARCHAR,
    location_name VARCHAR,
    applicants_count INTEGER,
    max_applicants INTEGER
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        j.id,
        j.title,
        j.pay_amount,
        ROUND(
            (6371 * acos(
                cos(radians(user_lat)) * cos(radians(j.latitude)) *
                cos(radians(j.longitude) - radians(user_lon)) +
                sin(radians(user_lat)) * sin(radians(j.latitude))
            ))::DECIMAL, 2
        ) AS distance_km,
        j.category,
        j.location_name,
        j.applicants_count,
        j.max_applicants
    FROM jobs j
    WHERE j.status = 'open'
      AND j.expires_at > NOW()
      AND j.applicants_count < j.max_applicants
    HAVING
        (6371 * acos(
            cos(radians(user_lat)) * cos(radians(j.latitude)) *
            cos(radians(j.longitude) - radians(user_lon)) +
            sin(radians(user_lat)) * sin(radians(j.latitude))
        )) <= radius_km
    ORDER BY distance_km ASC;
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- SEED DATA (Development)
-- =====================================================
INSERT INTO users (id, email, password_hash, full_name, phone_number, has_completed_onboarding, is_verified, verification_status, total_earnings, available_balance, rating, total_recordings) VALUES
    ('a0000000-0000-0000-0000-000000000001', 'demo@strapped.app', crypt('demo1234', gen_salt('bf')), 'Demo User', '+14155551234', true, true, 'verified', 1250.00, 340.50, 4.8, 42),
    ('a0000000-0000-0000-0000-000000000002', 'poster@strapped.app', crypt('poster1234', gen_salt('bf')), 'Job Poster', '+14155555678', true, true, 'verified', 0.00, 0.00, 5.0, 0);

INSERT INTO jobs (title, description, required_duration_minutes, pay_amount, bonus_amount, latitude, longitude, location_name, status, category, posted_by, poster_user_id, max_applicants, requirements, expires_at) VALUES
    ('Record Downtown Music Festival', 'Walk through the downtown music festival and capture the atmosphere.', 30, 25.00, 5.00, 37.7849, -122.4094, 'Union Square, SF', 'open', 'Event Coverage', 'EventCo Inc.', 'a0000000-0000-0000-0000-000000000002', 10, '["Walk all areas", "Min 720p", "Steady pace"]'::jsonb, NOW() + INTERVAL '2 days'),
    ('Restaurant Row Review Walk', 'Walk down restaurant row capturing storefronts, menus, and ambiance.', 20, 15.00, NULL, 37.7749, -122.4194, 'North Beach, SF', 'open', 'Business Review', 'FoodieApp', 'a0000000-0000-0000-0000-000000000002', 5, '["Cover at least 10 restaurants", "Include menu boards"]'::jsonb, NOW() + INTERVAL '3 days'),
    ('Golden Gate Park Nature Walk', 'Capture a first-person walking tour through Golden Gate Park.', 45, 35.00, 10.00, 37.7694, -122.4862, 'Golden Gate Park', 'open', 'Tourism', 'SF Tourism Board', 'a0000000-0000-0000-0000-000000000002', 8, '["Full park loop", "Narrate if possible", "Daylight hours only"]'::jsonb, NOW() + INTERVAL '5 days');
