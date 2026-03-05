-- ================================================================
-- FIX COMPLET RLS - TOUTES LES TABLES
-- Copie-colle TOUT ce script dans Supabase > SQL Editor > Run
-- ================================================================

-- ============ MEMBRES ============
DROP POLICY IF EXISTS "Membres lisibles par tous" ON membres;
DROP POLICY IF EXISTS "Membres modifiables par admin" ON membres;
DROP POLICY IF EXISTS "membres_select_all" ON membres;
DROP POLICY IF EXISTS "membres_insert_authenticated" ON membres;
DROP POLICY IF EXISTS "membres_update_admin" ON membres;
DROP POLICY IF EXISTS "membres_delete_admin" ON membres;
DROP POLICY IF EXISTS "membres_full_access" ON membres;
ALTER TABLE membres ENABLE ROW LEVEL SECURITY;
CREATE POLICY "membres_all" ON membres FOR ALL
  USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- ============ TRANSACTIONS ============
DROP POLICY IF EXISTS "Transactions personnelles" ON transactions;
DROP POLICY IF EXISTS "transactions_select" ON transactions;
DROP POLICY IF EXISTS "transactions_insert" ON transactions;
DROP POLICY IF EXISTS "transactions_all" ON transactions;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "transactions_all" ON transactions FOR ALL
  USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- ============ PRESENCES ============
DROP POLICY IF EXISTS "presences_all" ON presences;
ALTER TABLE presences ENABLE ROW LEVEL SECURITY;
CREATE POLICY "presences_all" ON presences FOR ALL
  USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- ============ SELECTIONS CAPITAINES ============
DROP POLICY IF EXISTS "selections_all" ON selections_capitaines;
ALTER TABLE selections_capitaines ENABLE ROW LEVEL SECURITY;
CREATE POLICY "selections_all" ON selections_capitaines FOR ALL
  USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- ============ EQUIPES ============
DROP POLICY IF EXISTS "equipes_all" ON equipes;
ALTER TABLE equipes ENABLE ROW LEVEL SECURITY;
CREATE POLICY "equipes_all" ON equipes FOR ALL
  USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- ============ COMPOSITIONS EQUIPES ============
DROP POLICY IF EXISTS "compositions_all" ON compositions_equipes;
ALTER TABLE compositions_equipes ENABLE ROW LEVEL SECURITY;
CREATE POLICY "compositions_all" ON compositions_equipes FOR ALL
  USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- ============ MATCHS ============
DROP POLICY IF EXISTS "matchs_all" ON matchs;
ALTER TABLE matchs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "matchs_all" ON matchs FOR ALL
  USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- ============ BUTS ============
DROP POLICY IF EXISTS "buts_all" ON buts;
ALTER TABLE buts ENABLE ROW LEVEL SECURITY;
CREATE POLICY "buts_all" ON buts FOR ALL
  USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- ============ NOTIFICATIONS ============
DROP POLICY IF EXISTS "Notifications personnelles" ON notifications;
DROP POLICY IF EXISTS "notifications_all" ON notifications;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
CREATE POLICY "notifications_all" ON notifications FOR ALL
  USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- ============ VÉRIFICATION ============
SELECT tablename, policyname FROM pg_policies WHERE schemaname = 'public' ORDER BY tablename;
