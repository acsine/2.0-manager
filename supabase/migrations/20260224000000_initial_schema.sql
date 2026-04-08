-- =====================================================
-- EXTENSIONS
-- =====================================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
-- Note: pg_cron and pg_net need to be enabled in Supabase dashboard

-- =====================================================
-- TABLE: MEMBRES
-- =====================================================
CREATE TABLE membres (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    
    -- Informations personnelles
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    sexe VARCHAR(10) CHECK (sexe IN ('Homme', 'Femme')) NOT NULL,
    date_naissance DATE,
    telephone VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE,
    photo_url TEXT,
    
    -- Informations sportives
    poste VARCHAR(30) CHECK (poste IN ('Gardien', 'Défenseur', 'Milieu', 'Attaquant')) NOT NULL,
    numero_maillot INTEGER,
    
    -- Informations financières
    solde_actuel DECIMAL(10, 2) DEFAULT 0.00,
    statut VARCHAR(20) CHECK (statut IN ('a_jour', 'non_a_jour')) DEFAULT 'a_jour',
    
    -- Métadonnées
    role VARCHAR(20) CHECK (role IN ('admin', 'membre')) DEFAULT 'membre',
    est_actif BOOLEAN DEFAULT TRUE,
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    
    CONSTRAINT check_solde_statut CHECK (
        (solde_actuel >= 0 AND statut = 'a_jour') OR
        (solde_actuel < 0 AND statut = 'non_a_jour')
    )
);

-- Index
CREATE INDEX idx_membres_statut ON membres(statut);
CREATE INDEX idx_membres_poste ON membres(poste);
CREATE INDEX idx_membres_telephone ON membres(telephone);

-- =====================================================
-- TABLE: TRANSACTIONS FINANCIÈRES
-- =====================================================
CREATE TABLE transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    membre_id UUID REFERENCES membres(id) ON DELETE CASCADE,
    
    type VARCHAR(30) CHECK (type IN (
        'cotisation', 
        'penalite_retard', 
        'penalite_absence', 
        'paiement', 
        'ajustement'
    )) NOT NULL,
    
    montant DECIMAL(10, 2) NOT NULL,
    solde_avant DECIMAL(10, 2) NOT NULL,
    solde_apres DECIMAL(10, 2) NOT NULL,
    
    motif TEXT,
    moyen_paiement VARCHAR(30), -- 'cash', 'orange_money', 'mtn_momo', etc.
    reference_externe VARCHAR(100),
    
    effectue_par UUID REFERENCES membres(id), -- Admin qui a fait l'opération
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Index
CREATE INDEX idx_transactions_membre ON transactions(membre_id, created_at DESC);
CREATE INDEX idx_transactions_type ON transactions(type);

-- =====================================================
-- TABLE: PRÉSENCES HEBDOMADAIRES
-- =====================================================
CREATE TABLE presences (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    membre_id UUID REFERENCES membres(id) ON DELETE CASCADE,
    
    semaine INTEGER NOT NULL, -- Numéro de semaine dans l'année
    annee INTEGER NOT NULL,
    
    statut_presence VARCHAR(30) CHECK (statut_presence IN (
        'present', 
        'retard', 
        'absent_non_justifie', 
        'absent_justifie'
    )) DEFAULT 'present',
    
    motif_absence TEXT,
    
    penalite_appliquee DECIMAL(10, 2) DEFAULT 0.00,
    traite BOOLEAN DEFAULT FALSE, -- Pénalité déjà appliquée ?
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    
    UNIQUE(membre_id, semaine, annee)
);

-- Index
CREATE INDEX idx_presences_semaine ON presences(semaine, annee);
CREATE INDEX idx_presences_traite ON presences(traite);

-- =====================================================
-- TABLE: SÉLECTIONS CAPITAINES
-- =====================================================
CREATE TABLE selections_capitaines (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    semaine INTEGER NOT NULL,
    annee INTEGER NOT NULL,
    
    capitaine_1_id UUID REFERENCES membres(id) ON DELETE SET NULL,
    capitaine_2_id UUID REFERENCES membres(id) ON DELETE SET NULL,
    
    statut VARCHAR(20) CHECK (statut IN (
        'en_attente',    -- Capitaines désignés, draft pas commencé
        'en_cours',      -- Draft en cours
        'complete',      -- Draft terminé
        'tirage_auto'    -- Tirage automatique effectué
    )) DEFAULT 'en_attente',
    
    draft_deadline TIMESTAMPTZ, -- Jeudi 23h59
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    
    UNIQUE(semaine, annee)
);

-- Index
CREATE INDEX idx_selections_semaine ON selections_capitaines(semaine, annee);

-- =====================================================
-- TABLE: ÉQUIPES (Draft)
-- =====================================================
CREATE TABLE equipes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    selection_id UUID REFERENCES selections_capitaines(id) ON DELETE CASCADE,
    
    equipe_numero INTEGER CHECK (equipe_numero IN (1, 2)) NOT NULL,
    capitaine_id UUID REFERENCES membres(id) ON DELETE SET NULL,
    
    ordre_selection INTEGER[], -- Ordre des tours de draft
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    
    UNIQUE(selection_id, equipe_numero)
);

-- =====================================================
-- TABLE: COMPOSITIONS ÉQUIPES (Joueurs sélectionnés)
-- =====================================================
CREATE TABLE compositions_equipes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    equipe_id UUID REFERENCES equipes(id) ON DELETE CASCADE,
    membre_id UUID REFERENCES membres(id) ON DELETE CASCADE,
    
    tour_selection INTEGER, -- À quel tour a été sélectionné (1, 2, 3...)
    methode_selection VARCHAR(20) CHECK (methode_selection IN ('draft', 'tirage_auto')) DEFAULT 'draft',
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    
    UNIQUE(equipe_id, membre_id)
);

-- Index
CREATE INDEX idx_compositions_equipe ON compositions_equipes(equipe_id);

-- =====================================================
-- TABLE: MATCHS
-- =====================================================
CREATE TABLE matchs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    selection_id UUID REFERENCES selections_capitaines(id) ON DELETE CASCADE,
    
    semaine INTEGER NOT NULL,
    annee INTEGER NOT NULL,
    date_match DATE NOT NULL,
    
    equipe_1_id UUID REFERENCES equipes(id) ON DELETE SET NULL,
    equipe_2_id UUID REFERENCES equipes(id) ON DELETE SET NULL,
    
    score_equipe_1 INTEGER,
    score_equipe_2 INTEGER,
    
    equipe_gagnante INTEGER CHECK (equipe_gagnante IN (1, 2, NULL)), -- NULL = match nul
    
    -- Récompenses équipe 1
    homme_match_eq1_id UUID REFERENCES membres(id) ON DELETE SET NULL,
    femme_match_eq1_id UUID REFERENCES membres(id) ON DELETE SET NULL,
    fair_play_eq1_id UUID REFERENCES membres(id) ON DELETE SET NULL,
    
    -- Récompenses équipe 2
    homme_match_eq2_id UUID REFERENCES membres(id) ON DELETE SET NULL,
    femme_match_eq2_id UUID REFERENCES membres(id) ON DELETE SET NULL,
    fair_play_eq2_id UUID REFERENCES membres(id) ON DELETE SET NULL,
    
    notes TEXT, -- Commentaires sur le match
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    
    UNIQUE(semaine, annee)
);

-- Index
CREATE INDEX idx_matchs_semaine ON matchs(semaine, annee);

-- =====================================================
-- TABLE: BUTS
-- =====================================================
CREATE TABLE buts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    match_id UUID REFERENCES matchs(id) ON DELETE CASCADE,
    membre_id UUID REFERENCES membres(id) ON DELETE CASCADE,
    equipe_id UUID REFERENCES equipes(id) ON DELETE CASCADE,
    
    minute INTEGER CHECK (minute > 0 AND minute <= 90),
    type_but VARCHAR(20) CHECK (type_but IN ('normal', 'penalty', 'coup_franc', 'contre_son_camp')) DEFAULT 'normal',
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Index
CREATE INDEX idx_buts_membre ON buts(membre_id);
CREATE INDEX idx_buts_match ON buts(match_id);

-- =====================================================
-- TABLE: NOTIFICATIONS
-- =====================================================
CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    membre_id UUID REFERENCES membres(id) ON DELETE CASCADE,
    
    type VARCHAR(30) CHECK (type IN (
        'solde_faible',
        'statut_change',
        'selection_capitaine',
        'equipes_publiees',
        'match_resultat'
    )) NOT NULL,
    
    titre VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    
    est_lue BOOLEAN DEFAULT FALSE,
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Index
CREATE INDEX idx_notifications_membre ON notifications(membre_id, created_at DESC);

-- =====================================================
-- TRIGGERS
-- =====================================================

-- Trigger: Mise à jour automatique du statut membre
CREATE OR REPLACE FUNCTION update_membre_statut()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.solde_actuel >= 0 THEN
        NEW.statut = 'a_jour';
    ELSE
        NEW.statut = 'non_a_jour';
    END IF;
    
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_membre_statut
    BEFORE UPDATE OF solde_actuel ON membres
    FOR EACH ROW
    EXECUTE FUNCTION update_membre_statut();

-- Trigger: Enregistrer transaction automatiquement
CREATE OR REPLACE FUNCTION enregistrer_transaction_auto()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.solde_actuel IS DISTINCT FROM NEW.solde_actuel THEN
        INSERT INTO transactions (
            membre_id,
            type,
            montant,
            solde_avant,
            solde_apres,
            motif
        ) VALUES (
            NEW.id,
            'ajustement',
            NEW.solde_actuel - OLD.solde_actuel,
            OLD.solde_actuel,
            NEW.solde_actuel,
            'Ajustement automatique'
        );
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_enregistrer_transaction
    AFTER UPDATE OF solde_actuel ON membres
    FOR EACH ROW
    EXECUTE FUNCTION enregistrer_transaction_auto();

-- =====================================================
-- FONCTIONS UTILITAIRES
-- =====================================================

-- Fonction: Appliquer pénalités hebdomadaires
CREATE OR REPLACE FUNCTION appliquer_penalites_hebdomadaires()
RETURNS void AS $$
DECLARE
    rec RECORD;
    penalite DECIMAL(10, 2);
BEGIN
    FOR rec IN 
        SELECT 
            p.id as presence_id,
            p.membre_id,
            p.statut_presence,
            m.solde_actuel
        FROM presences p
        JOIN membres m ON m.id = p.membre_id
        WHERE p.traite = FALSE
        AND p.semaine = EXTRACT(WEEK FROM CURRENT_DATE)
        AND p.annee = EXTRACT(YEAR FROM CURRENT_DATE)
    LOOP
        -- Calculer pénalité
        penalite := CASE 
            WHEN rec.statut_presence = 'retard' THEN 200
            WHEN rec.statut_presence = 'absent_non_justifie' THEN 300
            ELSE 0
        END;
        
        IF penalite > 0 THEN
            -- Débiter le membre
            UPDATE membres
            SET solde_actuel = solde_actuel - penalite
            WHERE id = rec.membre_id;
            
            -- Enregistrer transaction
            INSERT INTO transactions (
                membre_id,
                type,
                montant,
                solde_avant,
                solde_apres,
                motif
            ) VALUES (
                rec.membre_id,
                CASE 
                    WHEN rec.statut_presence = 'retard' THEN 'penalite_retard'
                    ELSE 'penalite_absence'
                END,
                -penalite,
                rec.solde_actuel,
                rec.solde_actuel - penalite,
                'Pénalité hebdomadaire automatique'
            );
            
            -- Marquer présence comme traitée
            UPDATE presences
            SET 
                penalite_appliquee = penalite,
                traite = TRUE,
                updated_at = NOW()
            WHERE id = rec.presence_id;
        END IF;
    END LOOP;
END;
$$ LANGUAGE plpgsql;

-- Fonction: Tirage au sort automatique équipes
CREATE OR REPLACE FUNCTION tirage_auto_equipes(p_selection_id UUID)
RETURNS void AS $$
DECLARE
    membres_eligibles UUID[];
    equipe_1_id UUID;
    equipe_2_id UUID;
    membre UUID;
    tour INT := 1;
BEGIN
    -- Récupérer membres à jour non encore sélectionnés
    SELECT ARRAY_AGG(m.id ORDER BY RANDOM())
    INTO membres_eligibles
    FROM membres m
    WHERE m.statut = 'a_jour'
    AND m.est_actif = TRUE
    AND m.id NOT IN (
        SELECT ce.membre_id 
        FROM compositions_equipes ce
        JOIN equipes e ON e.id = ce.equipe_id
        WHERE e.selection_id = p_selection_id
    );
    
    -- Récupérer IDs des équipes
    SELECT e1.id, e2.id
    INTO equipe_1_id, equipe_2_id
    FROM equipes e1, equipes e2
    WHERE e1.selection_id = p_selection_id
    AND e2.selection_id = p_selection_id
    AND e1.equipe_numero = 1
    AND e2.equipe_numero = 2;
    
    -- Distribuer aléatoirement
    IF membres_eligibles IS NOT NULL THEN
        FOREACH membre IN ARRAY membres_eligibles
        LOOP
            IF tour % 2 = 1 THEN
                -- Équipe 1
                INSERT INTO compositions_equipes (equipe_id, membre_id, tour_selection, methode_selection)
                VALUES (equipe_1_id, membre, tour, 'tirage_auto');
            ELSE
                -- Équipe 2
                INSERT INTO compositions_equipes (equipe_id, membre_id, tour_selection, methode_selection)
                VALUES (equipe_2_id, membre, tour, 'tirage_auto');
            END IF;
            
            tour := tour + 1;
        END LOOP;
    END IF;
    
    -- Mettre à jour statut sélection
    UPDATE selections_capitaines
    SET 
        statut = 'tirage_auto',
        updated_at = NOW()
    WHERE id = p_selection_id;
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- ROW LEVEL SECURITY (RLS)
-- =====================================================

-- Activer RLS
ALTER TABLE membres ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE presences ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- Policy: Membres - Tous peuvent voir tous les membres
CREATE POLICY "Membres lisibles par tous" ON membres
    FOR SELECT USING (true);

-- Policy: Membres - Seuls admins peuvent modifier
CREATE POLICY "Membres modifiables par admin" ON membres
    FOR ALL USING (
        auth.uid() IN (SELECT user_id FROM membres WHERE role = 'admin')
    );

-- Policy: Transactions - Chacun voit ses propres transactions
CREATE POLICY "Transactions personnelles" ON transactions
    FOR SELECT USING (
        membre_id IN (SELECT id FROM membres WHERE user_id = auth.uid())
        OR
        auth.uid() IN (SELECT user_id FROM membres WHERE role = 'admin')
    );

-- Policy: Notifications - Chacun voit ses propres notifications
CREATE POLICY "Notifications personnelles" ON notifications
    FOR SELECT USING (
        membre_id IN (SELECT id FROM membres WHERE user_id = auth.uid())
    );
