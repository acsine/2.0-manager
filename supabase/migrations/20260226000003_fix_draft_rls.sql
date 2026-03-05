-- =====================================================
-- FIX RLS: DRAFT CAPTAINS (Droit de modification)
-- =====================================================
-- EXÉCUTEZ CE CODE DANS LE SQL EDITOR DE SUPABASE :

-- 1. Forcer l'activation de RLS
ALTER TABLE selections_capitaines ENABLE ROW LEVEL SECURITY;
ALTER TABLE equipes ENABLE ROW LEVEL SECURITY;
ALTER TABLE compositions_equipes ENABLE ROW LEVEL SECURITY;

-- 2. Permettre à TOUS les utilisateurs de lire (indispensable pour voir les joueurs)
DROP POLICY IF EXISTS "selections_read_all" ON selections_capitaines;
CREATE POLICY "selections_read_all" ON selections_capitaines FOR SELECT USING (true);

DROP POLICY IF EXISTS "equipes_read_all" ON equipes;
CREATE POLICY "equipes_read_all" ON equipes FOR SELECT USING (true);

DROP POLICY IF EXISTS "compo_read_all" ON compositions_equipes;
CREATE POLICY "compo_read_all" ON compositions_equipes FOR SELECT USING (true);

-- 3. Donner tous les droits aux admins
DROP POLICY IF EXISTS "selections_admin_all" ON selections_capitaines;
CREATE POLICY "selections_admin_all" ON selections_capitaines
    FOR ALL USING (
        auth.uid() IN (SELECT user_id FROM membres WHERE role = 'admin')
    );

DROP POLICY IF EXISTS "equipes_admin_all" ON equipes;
CREATE POLICY "equipes_admin_all" ON equipes
    FOR ALL USING (
        auth.uid() IN (SELECT user_id FROM membres WHERE role = 'admin')
    );

DROP POLICY IF EXISTS "compo_admin_all" ON compositions_equipes;
CREATE POLICY "compo_admin_all" ON compositions_equipes
    FOR ALL USING (
        auth.uid() IN (SELECT user_id FROM membres WHERE role = 'admin')
    );

-- 4. AUTORISER LES CAPITAINES À METTRE À JOUR LE STATUT DU DRAFT
DROP POLICY IF EXISTS "selections_cap_update" ON selections_capitaines;
CREATE POLICY "selections_cap_update" ON selections_capitaines
    FOR UPDATE USING (
        auth.uid() IN (
            SELECT user_id FROM membres 
            WHERE id = capitaine_1_id OR id = capitaine_2_id
        )
    );

-- 5. AUTORISER LES CAPITAINES À INSÉRER DES JOUEURS DANS LEURS EQUIPES
DROP POLICY IF EXISTS "compo_cap_insert" ON compositions_equipes;
CREATE POLICY "compo_cap_insert" ON compositions_equipes
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM equipes e
            JOIN membres m ON m.id = e.capitaine_id
            WHERE e.id = compositions_equipes.equipe_id
            AND m.user_id = auth.uid()
        )
    );
