-- V4__Add_List_Name.sql
-- Add list_name column to todos table
ALTER TABLE todos
    ADD COLUMN IF NOT EXISTS list_name VARCHAR(255);
