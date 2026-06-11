-- ============================================================
-- LJC SERVIÇOS TÉCNICOS — Sistema de Relatório Técnico RTI NR-10
-- Schema Supabase — Execute no SQL Editor do seu projeto
-- ============================================================

-- 1. ENABLE UUID EXTENSION
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. REPORTS
CREATE TABLE reports (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at      TIMESTAMPTZ DEFAULT NOW(),
  updated_at      TIMESTAMPTZ DEFAULT NOW(),
  user_id         UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  status          TEXT DEFAULT 'rascunho' CHECK (status IN ('rascunho','em_andamento','finalizado')),

  -- Identificação do Laudo
  laudo_numero    TEXT,
  cliente         TEXT,
  cnpj            TEXT,
  endereco        TEXT,
  contato         TEXT,
  objeto          TEXT,
  justificativa   TEXT,
  art_numero      TEXT,
  periodo_inicio  DATE,
  periodo_fim     DATE,

  -- Responsável técnico principal
  resp1_nome      TEXT,
  resp1_titulo    TEXT,
  resp1_registro  TEXT,

  -- Responsável técnico 2
  resp2_nome      TEXT,
  resp2_titulo    TEXT,
  resp2_registro  TEXT,

  -- Considerações finais
  consideracoes   TEXT,
  local_data      TEXT
);

-- 3. CHECKLIST ITEMS
CREATE TABLE checklist_items (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  report_id   UUID REFERENCES reports(id) ON DELETE CASCADE,
  categoria   TEXT NOT NULL,
  codigo      TEXT,
  descricao   TEXT NOT NULL,
  norma_ref   TEXT,
  resultado   TEXT DEFAULT 'na' CHECK (resultado IN ('sim','nao','na','conforme','nao_conforme','em_elaboracao')),
  comentarios TEXT
);

-- 4. ELECTRICAL PANELS
CREATE TABLE panels (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  report_id       UUID REFERENCES reports(id) ON DELETE CASCADE,
  ordem           INTEGER DEFAULT 0,
  panel_id        TEXT,
  identificacao   TEXT,
  local_area      TEXT,
  status          TEXT DEFAULT 'reprovado' CHECK (status IN ('aprovado','aprovado_parcialmente','reprovado')),
  nao_conformidades  TEXT,
  recomendacoes      TEXT,
  created_at      TIMESTAMPTZ DEFAULT NOW()
);

-- 5. PHOTOS
CREATE TABLE photos (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  report_id     UUID REFERENCES reports(id) ON DELETE CASCADE,
  panel_id      UUID REFERENCES panels(id) ON DELETE CASCADE,
  tipo          TEXT DEFAULT 'detalhe' CHECK (tipo IN ('externa','interna','detalhe','geral')),
  storage_path  TEXT NOT NULL,
  legenda       TEXT,
  ordem         INTEGER DEFAULT 0,
  created_at    TIMESTAMPTZ DEFAULT NOW()
);

-- 6. UPDATED_AT TRIGGER
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER reports_updated_at
  BEFORE UPDATE ON reports
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- 7. ROW LEVEL SECURITY
ALTER TABLE reports         ENABLE ROW LEVEL SECURITY;
ALTER TABLE checklist_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE panels           ENABLE ROW LEVEL SECURITY;
ALTER TABLE photos           ENABLE ROW LEVEL SECURITY;

CREATE POLICY "users_own_reports"    ON reports    FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "users_own_checklist"  ON checklist_items FOR ALL USING (report_id IN (SELECT id FROM reports WHERE user_id = auth.uid()));
CREATE POLICY "users_own_panels"     ON panels     FOR ALL USING (report_id IN (SELECT id FROM reports WHERE user_id = auth.uid()));
CREATE POLICY "users_own_photos"     ON photos     FOR ALL USING (report_id IN (SELECT id FROM reports WHERE user_id = auth.uid()));

-- 8. STORAGE POLICIES (após criar bucket "report-photos" no painel Storage)
CREATE POLICY "users_upload_photos" ON storage.objects
  FOR INSERT WITH CHECK (bucket_id = 'report-photos' AND auth.uid()::text = (storage.foldername(name))[1]);
CREATE POLICY "users_read_photos" ON storage.objects
  FOR SELECT USING (bucket_id = 'report-photos' AND auth.uid()::text = (storage.foldername(name))[1]);
CREATE POLICY "users_delete_photos" ON storage.objects
  FOR DELETE USING (bucket_id = 'report-photos' AND auth.uid()::text = (storage.foldername(name))[1]);
