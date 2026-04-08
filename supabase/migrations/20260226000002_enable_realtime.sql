-- =====================================================
-- ENABLE REALTIME FOR SPECIFIC TABLES
-- =====================================================

-- En Supabase, la publication 'supabase_realtime' permet au service Realtime 
-- de diffuser les changements aux clients connectés via WebSockets.

-- On active le real-time pour toutes les tables qui impactent l'UI
ALTER PUBLICATION supabase_realtime ADD TABLE membres;
ALTER PUBLICATION supabase_realtime ADD TABLE matchs;
ALTER PUBLICATION supabase_realtime ADD TABLE transactions;
ALTER PUBLICATION supabase_realtime ADD TABLE presences;
ALTER PUBLICATION supabase_realtime ADD TABLE equipes;
ALTER PUBLICATION supabase_realtime ADD TABLE selections_capitaines;
ALTER PUBLICATION supabase_realtime ADD TABLE compositions_equipes;
ALTER PUBLICATION supabase_realtime ADD TABLE buts;
ALTER PUBLICATION supabase_realtime ADD TABLE messages;
