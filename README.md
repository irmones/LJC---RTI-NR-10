# RTI NR-10 — Sistema de Relatório Técnico de Inspeção Elétrica

> Sistema web desenvolvido por **Danilo da Silva** para digitalizar o fluxo completo de inspeções elétricas conforme **NR-10 (2026)** e **NBR 5410**, eliminando formulários físicos e gerando laudos PDF profissionais.

---

## Problema resolvido

Empresas de engenharia elétrica realizavam inspeções com formulários em papel — processo lento, sujeito a perda e difícil de padronizar. Este sistema digitaliza todo o fluxo: do preenchimento em campo pelo técnico até a geração do laudo PDF enviado ao cliente.

---

## Funcionalidades

- **Login seguro** — autenticação via Supabase Auth (email + senha)
- **Wizard em 4 passos** — guia o técnico pelo preenchimento completo da inspeção
- **Checklist NR-10 completo** — 50+ itens organizados em 6 categorias normativas
- **Quadros elétricos** — cadastro individual com status (Aprovado / Parcial / Reprovado) e registro de não conformidades
- **Captura de fotos** — direto pela câmera do celular, upload automático para armazenamento seguro
- **Geração de PDF** — laudo profissional com capa, tabelas, fotos e assinaturas
- **Dashboard** — lista todos os relatórios com status, data e acesso rápido
- **PWA-ready** — instalável na tela inicial do celular (iOS e Android), funciona como app nativo

---

## Stack técnica

| Camada | Tecnologia |
|---|---|
| Frontend | HTML + CSS + JavaScript puro (SPA) |
| Autenticação | Supabase Auth |
| Banco de dados | Supabase PostgreSQL + RLS |
| Armazenamento de fotos | Supabase Storage |
| Geração de PDF | html2pdf.js |
| Deploy | Vercel / GitHub Pages |

**Zero dependências de build** — arquivo único `index.html`, sem npm, webpack ou framework. Roda em qualquer servidor estático ou direto no navegador.

---

## Arquitetura

```
index.html     ← SPA completa (HTML + CSS + JS em arquivo único)
schema.sql     ← Schema do banco (4 tabelas + RLS + Storage policies)
```

### Modelo de dados

```
reports
  ├── checklist_items   ← 50+ itens avaliados por relatório
  └── panels            ← Quadros elétricos inspecionados
        └── photos      ← Fotos por quadro (Supabase Storage)
```

**Row Level Security (RLS)** garante que cada técnico acessa somente seus próprios relatórios, sem nenhuma lógica de autorização no frontend.

---

## Normas contempladas

`NR-10 (2026)` · `NBR 5410` · `NBR 13570` · `NR-7` · `NR-6` · `NBR 10898` · `NFPA 70E`

---

## Como rodar

### Pré-requisitos

- Conta gratuita no [Supabase](https://supabase.com)

### Passos

1. Crie um projeto no Supabase (região South America — São Paulo)
2. Execute `schema.sql` no SQL Editor do Supabase
3. Crie o bucket `report-photos` em **Storage** (modo Private)
4. Em `index.html`, substitua as variáveis de configuração:

```javascript
const SUPABASE_URL  = 'https://SEU_PROJETO.supabase.co';
const SUPABASE_ANON = 'SUA_ANON_KEY_AQUI';
```

5. Faça deploy no Vercel, GitHub Pages ou abra diretamente no navegador

### Criar usuários

No Supabase: **Authentication → Users → Invite User** — cada técnico recebe um e-mail para definir sua senha.

---

## Mobile-first

Desenvolvido para uso em campo via celular:

- Captura de fotos com `capture="environment"` (câmera traseira)
- Navegação por modal sheet (estilo nativo iOS/Android)
- FAB (Floating Action Button) para criação rápida de novos relatórios
- Auto-save a cada troca de passo do wizard
- Instalável como PWA via Safari (iOS) e Chrome (Android)

---

## Estrutura do projeto

```
├── index.html    ← Aplicação completa
├── schema.sql    ← Schema do banco Supabase
└── README.md     ← Este arquivo
```

---

## Sobre o desenvolvedor

**Danilo da Silva** — Desenvolvedor de sistemas web com foco em automação de processos para engenharia, inspeções técnicas e geração de documentos.

Este projeto foi desenvolvido para um cliente real da área de engenharia elétrica e faz parte do meu portfólio de sistemas entregues em produção.
