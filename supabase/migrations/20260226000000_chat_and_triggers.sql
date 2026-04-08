-- Migration: Chat system and balance trigger update
-- Add messages table for real-time chat
CREATE TABLE IF NOT EXISTS messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    sender_id UUID REFERENCES membres(id) ON DELETE CASCADE,
    text TEXT NOT NULL,
    is_system BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_messages_created_at ON messages(created_at DESC);

ALTER TABLE messages ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies WHERE tablename = 'messages' AND policyname = 'Messages lisibles par tous'
    ) THEN
        CREATE POLICY "Messages lisibles par tous" ON messages FOR SELECT USING (true);
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies WHERE tablename = 'messages' AND policyname = 'Messages inserables par les membres'
    ) THEN
        CREATE POLICY "Messages inserables par les membres" ON messages
            FOR INSERT WITH CHECK (
                auth.uid() IN (SELECT user_id FROM membres WHERE id = sender_id)
                OR is_system = TRUE
            );
    END IF;
END
$$;

-- First, ensure all existing rows comply with the new rule
-- This converts anyone with balance below 500 to 'non_a_jour', 
-- and anyone with >= 500 to 'a_jour'
UPDATE membres SET statut = 'non_a_jour' WHERE solde_actuel < 500;
UPDATE membres SET statut = 'a_jour' WHERE solde_actuel >= 500;

-- Update the trigger logic to use >= 500 instead of >= 0
CREATE OR REPLACE FUNCTION update_membre_statut()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.solde_actuel >= 500 THEN
        NEW.statut = 'a_jour';
    ELSE
        NEW.statut = 'non_a_jour';
    END IF;
    
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Update the default value for the statut column so future inserts default properly
ALTER TABLE membres ALTER COLUMN statut SET DEFAULT 'non_a_jour';

-- Make sure check constraint is also updated
ALTER TABLE membres DROP CONSTRAINT IF EXISTS check_solde_statut;
ALTER TABLE membres ADD CONSTRAINT check_solde_statut CHECK (
    -- A user can be 'non_a_jour' even if balance is > 500 if they were manually excluded
    -- But if they are 'a_jour', they MUST have >= 500
    (statut = 'a_jour' AND solde_actuel >= 500) OR
    (statut = 'non_a_jour')
);

-- =====================================================
-- FONCTION: Prélever 100 FCFA après un match
-- =====================================================
CREATE OR REPLACE FUNCTION prelever_frais_match()
RETURNS void AS $$
DECLARE
    rec RECORD;
BEGIN
    FOR rec IN 
        SELECT id, solde_actuel
        FROM membres
        WHERE est_actif = TRUE
    LOOP
        -- Débiter le membre de 100 FCFA
        UPDATE membres
        SET solde_actuel = solde_actuel - 100
        WHERE id = rec.id;
        
        -- Le trigger enregistrer_transaction_auto s'occupera automatiquement 
        -- d'insérer la transaction de type 'ajustement' dans l'historique de chaque membre.
    END LOOP;
END;
$$ LANGUAGE plpgsql;
