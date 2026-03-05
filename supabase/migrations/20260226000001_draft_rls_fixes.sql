-- =====================================================
-- FIX RLS: DRAFT CAPTAINS
-- =====================================================

-- 1. Enable RLS on remaining tables explicitly (if not already enabled)
ALTER TABLE selections_capitaines ENABLE ROW LEVEL SECURITY;
ALTER TABLE equipes ENABLE ROW LEVEL SECURITY;
ALTER TABLE compositions_equipes ENABLE ROW LEVEL SECURITY;

-- 2. Allow ALL users to READ draft data
CREATE POLICY IF NOT EXISTS "selections_read_all" ON selections_capitaines FOR SELECT USING (true);
CREATE POLICY IF NOT EXISTS "equipes_read_all" ON equipes FOR SELECT USING (true);
CREATE POLICY IF NOT EXISTS "compo_read_all" ON compositions_equipes FOR SELECT USING (true);

-- 3. Allow admins to do EVERYTHING on draft tables
CREATE POLICY IF NOT EXISTS "selections_admin_all" ON selections_capitaines
    FOR ALL USING (
        auth.uid() IN (SELECT user_id FROM membres WHERE role = 'admin')
    );
CREATE POLICY IF NOT EXISTS "equipes_admin_all" ON equipes
    FOR ALL USING (
        auth.uid() IN (SELECT user_id FROM membres WHERE role = 'admin')
    );
CREATE POLICY IF NOT EXISTS "compo_admin_all" ON compositions_equipes
    FOR ALL USING (
        auth.uid() IN (SELECT user_id FROM membres WHERE role = 'admin')
    );

-- 4. Allow designated CAPTAINS to UPDATE their draft status
CREATE POLICY IF NOT EXISTS "selections_cap_update" ON selections_capitaines
    FOR UPDATE USING (
        auth.uid() IN (
            SELECT user_id FROM membres 
            WHERE id = capitaine_1_id OR id = capitaine_2_id
        )
    );

-- 5. Allow designated CAPTAINS to INSERT into compositions_equipes for THEIR assigned equipe
CREATE POLICY IF NOT EXISTS "compo_cap_insert" ON compositions_equipes
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM equipes e
            JOIN membres m ON m.id = e.capitaine_id
            WHERE e.id = compositions_equipes.equipe_id
            AND m.user_id = auth.uid()
        )
    );

-- 6. Messages - Everyone reading / Everyone writing to chat
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies WHERE tablename = 'messages' AND policyname = 'Messages Lisibles'
    ) THEN
        CREATE POLICY "Messages Lisibles" ON messages FOR SELECT USING (true);
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies WHERE tablename = 'messages' AND policyname = 'Messages Inserables'
    ) THEN
        CREATE POLICY "Messages Inserables" ON messages FOR INSERT WITH CHECK (
            auth.uid() IN (SELECT user_id FROM membres)
        );
    END IF;
END $$;
