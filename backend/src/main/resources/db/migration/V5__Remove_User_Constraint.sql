-- V5__Remove_User_Constraint.sql
-- Remove user_id foreign key constraint and make it nullable
-- This allows todos to be created without user authentication

-- Drop NOT NULL constraint on user_id
ALTER TABLE todos ALTER COLUMN user_id DROP NOT NULL;

-- Drop foreign key constraint
ALTER TABLE todos DROP CONSTRAINT IF EXISTS todos_user_id_fkey;
