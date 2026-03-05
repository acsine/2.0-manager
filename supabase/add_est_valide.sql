-- ================================================================
-- MIGRATION: Ajouter la colonne est_valide aux membres
-- À exécuter dans le SQL Editor de Supabase
-- ================================================================

-- 1. Ajouter la colonne (true par défaut pour les membres existants)
ALTER TABLE membres ADD COLUMN IF NOT EXISTS est_valide BOOLEAN DEFAULT TRUE;

-- 2. Mettre à jour les membres existants (déjà là) comme validés
UPDATE membres SET est_valide = TRUE WHERE est_valide IS NULL;

-- 3. Vérification
SELECT id, nom, prenom, role, est_valide FROM membres;
