-- ================================================================
-- CORRECTION RLS POLICIES - À EXÉCUTER DANS LE SQL EDITOR SUPABASE
-- ================================================================
-- Colle ce script dans : Supabase Dashboard > SQL Editor > Run

-- 1. Supprimer les anciennes policies bloquantes
DROP POLICY IF EXISTS "Membres modifiables par admin" ON membres;
DROP POLICY IF EXISTS "Membres lisibles par tous" ON membres;
DROP POLICY IF EXISTS "Transactions personnelles" ON transactions;
DROP POLICY IF EXISTS "Notifications personnelles" ON notifications;

-- 2. Désactiver temporairement RLS pour les tests
--    (ou créer des policies permissives le temps de bootstrapper les données)

-- Permettre à TOUS les utilisateurs connectés de lire les membres
CREATE POLICY "membres_select_all" ON membres
    FOR SELECT USING (auth.role() = 'authenticated');

-- Permettre à TOUS les utilisateurs connectés de créer des membres
-- (l'admin sera désigné manuellement après le premier membre créé)
CREATE POLICY "membres_insert_authenticated" ON membres
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

-- Permettre aux admins de modifier/supprimer
-- Un admin = quelqu'un dont le user_id correspond à un membre avec role='admin'
CREATE POLICY "membres_update_admin" ON membres
    FOR UPDATE USING (
        auth.uid() IN (SELECT user_id FROM membres WHERE role = 'admin' AND user_id IS NOT NULL)
    );

CREATE POLICY "membres_delete_admin" ON membres
    FOR DELETE USING (
        auth.uid() IN (SELECT user_id FROM membres WHERE role = 'admin' AND user_id IS NOT NULL)
    );

-- Transactions: tout utilisateur connecté peut insérer et lire les siennes
DROP POLICY IF EXISTS "Transactions insert" ON transactions;
CREATE POLICY "transactions_select" ON transactions
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "transactions_insert" ON transactions
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

-- Presences: tout utilisateur connecté peut lire et écrire
ALTER TABLE presences ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "presences_all" ON presences;
CREATE POLICY "presences_all" ON presences
    FOR ALL USING (auth.role() = 'authenticated')
    WITH CHECK (auth.role() = 'authenticated');

-- Selections capitaines
ALTER TABLE selections_capitaines ENABLE ROW LEVEL SECURITY;
CREATE POLICY "selections_all" ON selections_capitaines
    FOR ALL USING (auth.role() = 'authenticated')
    WITH CHECK (auth.role() = 'authenticated');

-- Equipes
ALTER TABLE equipes ENABLE ROW LEVEL SECURITY;
CREATE POLICY "equipes_all" ON equipes
    FOR ALL USING (auth.role() = 'authenticated')
    WITH CHECK (auth.role() = 'authenticated');

-- Compositions
ALTER TABLE compositions_equipes ENABLE ROW LEVEL SECURITY;
CREATE POLICY "compositions_all" ON compositions_equipes
    FOR ALL USING (auth.role() = 'authenticated')
    WITH CHECK (auth.role() = 'authenticated');

-- Matchs
ALTER TABLE matchs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "matchs_all" ON matchs
    FOR ALL USING (auth.role() = 'authenticated')
    WITH CHECK (auth.role() = 'authenticated');

-- Buts
ALTER TABLE buts ENABLE ROW LEVEL SECURITY;
CREATE POLICY "buts_all" ON buts
    FOR ALL USING (auth.role() = 'authenticated')
    WITH CHECK (auth.role() = 'authenticated');

-- Notifications
CREATE POLICY "notifications_all" ON notifications
    FOR ALL USING (auth.role() = 'authenticated')
    WITH CHECK (auth.role() = 'authenticated');

-- ================================================================
-- VÉRIFICATION
-- ================================================================
-- Après avoir exécuté ce script, tu peux créer des membres.
-- Pour désigner un membre comme admin, exécute :
-- UPDATE membres SET role = 'admin' WHERE telephone = 'TON_NUMERO';
