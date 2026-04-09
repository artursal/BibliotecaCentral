"""
Reporter — Projeto Galatea 2026

Gera três saídas:
  1. HTML Dashboard — relatório visual premium (dark mode)
  2. Markdown — documentação estrutural do banco
  3. otimizacoes.sql — script SQL puro, comentado, pronto para revisão e aplicação manual
"""

import os
import json
from datetime import datetime
from typing import Any


SEVERITY_ORDER   = {'CRITICAL': 0, 'HIGH': 1, 'MEDIUM': 2, 'LOW': 3, 'OK': 4, 'INFO': 5}
SEVERITY_COLOR   = {
    'CRITICAL': '#ff4757',
    'HIGH':     '#ff6b35',
    'MEDIUM':   '#ffa502',
    'LOW':      '#70a1ff',
    'OK':       '#2ed573',
    'INFO':     '#a4b0be',
}
SEVERITY_EMOJI = {
    'CRITICAL': '🔴',
    'HIGH':     '🟠',
    'MEDIUM':   '🟡',
    'LOW':      '🔵',
    'OK':       '✅',
    'INFO':     'ℹ️',
}


class GalateaReporter:

    def __init__(self, all_results: list[dict], output_dir: str = 'reports'):
        self.all_results = all_results
        self.output_dir  = output_dir
        self.timestamp   = datetime.now().strftime('%Y%m%d_%H%M%S')
        os.makedirs(output_dir, exist_ok=True)

    # ==================================================================
    # 1. HTML Dashboard
    # ==================================================================
    def generate_html(self) -> str:
        path = os.path.join(self.output_dir, f'galatea_audit_{self.timestamp}.html')
        html = self._build_html()
        with open(path, 'w', encoding='utf-8') as f:
            f.write(html)
        return path

    def _build_html(self) -> str:
        sections_html = ''
        for result in self.all_results:
            sections_html += self._render_schema_section(result)

        total_findings = sum(
            len(r.get('bloat', [])) + len(r.get('indexes', [])) +
            len(r.get('triggers', [])) + len(r.get('table_stats', []))
            for r in self.all_results
        )

        return f'''<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Galatea 2026 — Auditoria Estrutural PostgreSQL</title>
<style>
  @import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap');

  :root {{
    --bg-primary:   #0d0d14;
    --bg-secondary: #13131f;
    --bg-card:      #1a1a2e;
    --bg-card2:     #16213e;
    --border:       #2a2a45;
    --text-primary: #e8e8f0;
    --text-muted:   #7a7a9a;
    --accent:       #7c5cbf;
    --accent2:      #5c7abf;
    --critical:     #ff4757;
    --high:         #ff6b35;
    --medium:       #ffa502;
    --low:          #70a1ff;
    --ok:           #2ed573;
    --info:         #a4b0be;
    --font-mono:    'JetBrains Mono', monospace;
  }}

  * {{ box-sizing: border-box; margin: 0; padding: 0; }}

  body {{
    font-family: 'Inter', sans-serif;
    background: var(--bg-primary);
    color: var(--text-primary);
    line-height: 1.6;
    min-height: 100vh;
  }}

  /* ── Header ── */
  .header {{
    background: linear-gradient(135deg, #0d0d14 0%, #1a1040 50%, #0d0d14 100%);
    border-bottom: 1px solid var(--border);
    padding: 40px 48px 32px;
    position: sticky;
    top: 0;
    z-index: 100;
  }}
  .header-inner {{
    max-width: 1400px;
    margin: 0 auto;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 24px;
  }}
  .logo {{ display: flex; align-items: center; gap: 16px; }}
  .logo-icon {{
    width: 48px; height: 48px;
    background: linear-gradient(135deg, var(--accent), var(--accent2));
    border-radius: 12px;
    display: flex; align-items: center; justify-content: center;
    font-size: 24px;
  }}
  .logo-text h1 {{
    font-size: 22px; font-weight: 700;
    background: linear-gradient(90deg, #c084fc, #818cf8);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
  }}
  .logo-text span {{
    font-size: 12px; color: var(--text-muted); letter-spacing: 2px;
    text-transform: uppercase;
  }}
  .header-meta {{
    text-align: right;
    font-size: 13px; color: var(--text-muted);
  }}
  .header-meta .readonly-badge {{
    display: inline-flex; align-items: center; gap: 6px;
    background: rgba(46,213,115,0.15);
    border: 1px solid rgba(46,213,115,0.3);
    color: var(--ok);
    padding: 4px 12px;
    border-radius: 20px;
    font-size: 12px; font-weight: 600;
    margin-bottom: 6px;
  }}

  /* ── Main layout ── */
  .container {{ max-width: 1400px; margin: 0 auto; padding: 40px 48px; }}

  /* ── Summary cards ── */
  .summary-grid {{
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
    gap: 16px;
    margin-bottom: 48px;
  }}
  .summary-card {{
    background: var(--bg-card);
    border: 1px solid var(--border);
    border-radius: 16px;
    padding: 24px;
    text-align: center;
    transition: transform .2s, border-color .2s;
  }}
  .summary-card:hover {{ transform: translateY(-2px); border-color: var(--accent); }}
  .summary-card .metric {{
    font-size: 36px; font-weight: 700; margin-bottom: 4px;
    background: linear-gradient(135deg, #c084fc, #818cf8);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
  }}
  .summary-card .label {{ font-size: 12px; color: var(--text-muted); text-transform: uppercase; letter-spacing: 1px; }}

  /* ── Section ── */
  .section {{ margin-bottom: 56px; }}
  .section-title {{
    font-size: 20px; font-weight: 700;
    border-left: 4px solid var(--accent);
    padding-left: 16px;
    margin-bottom: 24px;
    color: var(--text-primary);
  }}

  /* ── Schema block ── */
  .schema-header {{
    background: var(--bg-card2);
    border: 1px solid var(--border);
    border-radius: 12px;
    padding: 20px 28px;
    margin-bottom: 24px;
    display: flex; align-items: center; gap: 12px;
    font-size: 16px; font-weight: 600;
  }}
  .schema-badge {{
    background: linear-gradient(135deg, var(--accent), var(--accent2));
    padding: 4px 12px; border-radius: 20px;
    font-size: 12px; font-weight: 700; color: white;
  }}

  /* ── Table audit card ── */
  .table-card {{
    background: var(--bg-card);
    border: 1px solid var(--border);
    border-radius: 16px;
    margin-bottom: 20px;
    overflow: hidden;
  }}
  .table-card-header {{
    padding: 20px 28px;
    display: flex; align-items: center; gap: 16px;
    cursor: pointer;
    user-select: none;
    border-bottom: 1px solid transparent;
    transition: background .15s;
  }}
  .table-card-header:hover {{ background: rgba(124,92,191,0.08); }}
  .table-card.open .table-card-header {{ border-bottom-color: var(--border); }}
  .table-name {{
    font-size: 16px; font-weight: 700;
    font-family: var(--font-mono);
    color: #c084fc;
  }}
  .table-meta {{ flex: 1; display: flex; gap: 16px; flex-wrap: wrap; }}
  .meta-pill {{
    font-size: 12px; color: var(--text-muted);
    background: rgba(255,255,255,0.05);
    padding: 2px 10px; border-radius: 10px;
  }}
  .chevron {{
    font-size: 16px; color: var(--text-muted);
    transition: transform .25s;
  }}
  .table-card.open .chevron {{ transform: rotate(180deg); }}
  .table-card-body {{
    padding: 24px 28px;
    display: none;
  }}
  .table-card.open .table-card-body {{ display: block; }}

  /* ── Severity badge ── */
  .sev {{
    display: inline-flex; align-items: center; gap: 5px;
    padding: 3px 10px; border-radius: 20px;
    font-size: 11px; font-weight: 700;
    text-transform: uppercase; letter-spacing: .5px;
  }}
  .sev-CRITICAL {{ background: rgba(255,71,87,.2); color: var(--critical); border: 1px solid var(--critical); }}
  .sev-HIGH     {{ background: rgba(255,107,53,.2); color: var(--high); border: 1px solid var(--high); }}
  .sev-MEDIUM   {{ background: rgba(255,165,2,.2);  color: var(--medium); border: 1px solid var(--medium); }}
  .sev-LOW      {{ background: rgba(112,161,255,.2);color: var(--low); border: 1px solid var(--low); }}
  .sev-OK       {{ background: rgba(46,213,115,.2); color: var(--ok); border: 1px solid var(--ok); }}
  .sev-INFO     {{ background: rgba(164,176,190,.2);color: var(--info); border: 1px solid var(--info); }}

  /* ── Findings ── */
  .findings-list {{ list-style: none; margin-bottom: 20px; }}
  .finding-item {{
    padding: 12px 16px;
    border-radius: 8px;
    background: rgba(255,255,255,0.03);
    border-left: 3px solid var(--border);
    margin-bottom: 8px;
    font-size: 14px;
    line-height: 1.6;
  }}
  .finding-item.finding-CRITICAL {{ border-left-color: var(--critical); }}
  .finding-item.finding-HIGH     {{ border-left-color: var(--high); }}
  .finding-item.finding-MEDIUM   {{ border-left-color: var(--medium); }}

  /* ── Recommendations ── */
  .rec-card {{
    background: #0f1320;
    border: 1px solid var(--border);
    border-radius: 12px;
    margin-bottom: 16px;
    overflow: hidden;
  }}
  .rec-header {{
    padding: 14px 20px;
    display: flex; align-items: center; gap: 12px;
    border-bottom: 1px solid var(--border);
  }}
  .rec-title {{ font-size: 14px; font-weight: 600; flex: 1; }}
  .rec-body {{ padding: 16px 20px; }}
  .rec-impact {{
    font-size: 13px; color: var(--text-muted);
    margin-bottom: 12px;
    font-style: italic;
  }}
  .tenant-safe {{
    font-size: 11px;
    padding: 2px 8px; border-radius: 10px;
    font-weight: 600;
  }}
  .tenant-safe.safe   {{ background: rgba(46,213,115,.15); color: var(--ok); }}
  .tenant-safe.unsafe {{ background: rgba(255,71,87,.15);  color: var(--critical); }}

  /* ── Code block ── */
  pre {{
    background: #080c14;
    border: 1px solid #1e2a40;
    border-radius: 8px;
    padding: 16px 20px;
    overflow-x: auto;
    font-family: var(--font-mono);
    font-size: 13px;
    line-height: 1.7;
    color: #a8d8ea;
    margin: 0;
  }}
  pre .comment {{ color: #4a5568; }}
  pre .keyword {{ color: #63b3ed; font-weight: 600; }}
  pre .string  {{ color: #68d391; }}

  /* ── Slow Queries table ── */
  .data-table {{ width: 100%; border-collapse: collapse; font-size: 13px; }}
  .data-table th {{
    text-align: left; padding: 10px 14px;
    background: var(--bg-card2);
    color: var(--text-muted); font-weight: 600;
    font-size: 11px; text-transform: uppercase; letter-spacing: .5px;
    border-bottom: 1px solid var(--border);
  }}
  .data-table td {{
    padding: 10px 14px;
    border-bottom: 1px solid rgba(42,42,69,0.5);
    vertical-align: top;
  }}
  .data-table tr:last-child td {{ border-bottom: none; }}
  .data-table tr:hover td {{ background: rgba(124,92,191,0.05); }}
  .query-text {{
    font-family: var(--font-mono);
    font-size: 11px;
    color: #9ecfe8;
    white-space: pre-wrap;
    word-break: break-word;
  }}

  /* ── Columns grid ── */
  .col-grid {{
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
    gap: 8px;
    margin-top: 12px;
  }}
  .col-item {{
    background: rgba(255,255,255,0.03);
    border: 1px solid var(--border);
    border-radius: 8px;
    padding: 8px 12px;
    font-size: 12px;
    font-family: var(--font-mono);
  }}
  .col-name {{ color: #c084fc; font-weight: 600; }}
  .col-type {{ color: var(--text-muted); font-size: 11px; margin-top: 2px; }}

  /* ── Footer ── */
  .footer {{
    border-top: 1px solid var(--border);
    padding: 24px 48px;
    text-align: center;
    color: var(--text-muted);
    font-size: 13px;
    margin-top: 64px;
  }}

  /* ── Divider ── */
  .divider {{ border: none; border-top: 1px solid var(--border); margin: 24px 0; }}

  /* ── Tab nav ── */
  .tab-nav {{ display: flex; gap: 4px; margin-bottom: 20px; }}
  .tab-btn {{
    padding: 8px 18px; border-radius: 8px;
    background: transparent; border: 1px solid var(--border);
    color: var(--text-muted); cursor: pointer;
    font-size: 13px; font-weight: 500;
    transition: all .15s;
  }}
  .tab-btn.active, .tab-btn:hover {{
    background: var(--accent); color: white; border-color: var(--accent);
  }}
  .tab-pane {{ display: none; }}
  .tab-pane.active {{ display: block; }}

  /* Animations */
  @keyframes fadeIn {{ from {{ opacity:0; transform: translateY(8px); }} to {{ opacity:1; transform: translateY(0); }} }}
  .table-card {{ animation: fadeIn .3s ease; }}
</style>
</head>
<body>

<header class="header">
  <div class="header-inner">
    <div class="logo">
      <div class="logo-icon">🔬</div>
      <div class="logo-text">
        <h1>Projeto Galatea 2026</h1>
        <span>Auditoria Estrutural PostgreSQL 16</span>
      </div>
    </div>
    <div class="header-meta">
      <div class="readonly-badge">🔒 READ-ONLY — Nenhuma modificação</div>
      <div>Gerado em: {datetime.now().strftime('%d/%m/%Y às %H:%M')}</div>
      <div>Schemas: {len(self.all_results)}</div>
    </div>
  </div>
</header>

<div class="container">
  {self._render_summary_cards()}
  {sections_html}
</div>

<footer class="footer">
  Galatea 2026 — Auditoria gerada em modo READ-ONLY &mdash; todas as sugestões devem ser revisadas manualmente antes da aplicação em produção.
</footer>

<script>
// Accordion
document.querySelectorAll('.table-card-header').forEach(h => {{
  h.addEventListener('click', () => {{
    h.closest('.table-card').classList.toggle('open');
  }});
}});

// Highlight SQL keywords
document.querySelectorAll('pre').forEach(pre => {{
  const keywords = ['SELECT','FROM','WHERE','JOIN','LEFT','RIGHT','INNER','OUTER','ON',
    'CREATE','DROP','ALTER','INDEX','TABLE','FUNCTION','TRIGGER','CONCURRENTLY',
    'UPDATE','DELETE','INSERT','SET','BEGIN','END','RETURN','IF','THEN','ELSE',
    'ANALYZE','VACUUM','EXPLAIN','WHEN','EXECUTE','STABLE','VOLATILE','PARALLEL',
    'SAFE','UNSAFE','AND','OR','NOT','AS','IN','IS','NULL','DISTINCT','ORDER','BY',
    'GROUP','HAVING','LIMIT','OFFSET'];
  let html = pre.innerHTML;
  const commentRegex = /(--.+?)(?=\\n|$)/g;
  html = html.replace(commentRegex, '<span class="comment">$1</span>');
  keywords.forEach(kw => {{
    const re = new RegExp('\\\\b(' + kw + ')\\\\b', 'g');
    html = html.replace(re, '<span class="keyword">$1</span>');
  }});
  pre.innerHTML = html;
}});

// Tab navigation
document.querySelectorAll('.tab-btn').forEach(btn => {{
  btn.addEventListener('click', () => {{
    const group = btn.closest('[data-tabs]');
    group.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
    group.querySelectorAll('.tab-pane').forEach(p => p.classList.remove('active'));
    btn.classList.add('active');
    const target = document.getElementById(btn.dataset.target);
    if (target) target.classList.add('active');
  }});
}});

// Open all critical/high cards by default
document.querySelectorAll('.table-card[data-severity="CRITICAL"], .table-card[data-severity="HIGH"]')
  .forEach(c => c.classList.add('open'));
</script>
</body>
</html>'''

    def _render_summary_cards(self) -> str:
        n_schemas = len(self.all_results)
        n_critical = n_high = n_medium = n_ok = 0

        for r in self.all_results:
            for item in r.get('bloat', []) + r.get('table_stats', []):
                sev = getattr(item, 'severity', 'INFO')
                if sev == 'CRITICAL': n_critical += 1
                elif sev == 'HIGH':   n_high += 1
                elif sev == 'MEDIUM': n_medium += 1
                elif sev == 'OK':     n_ok += 1

        n_indexes = sum(
            sum(len(ir.unused) for ir in r.get('indexes', []))
            for r in self.all_results
        )
        n_triggers = sum(
            sum(len(tr.findings) for tr in r.get('triggers', []))
            for r in self.all_results
        )

        return f'''
        <div class="summary-grid">
          <div class="summary-card">
            <div class="metric">{n_schemas}</div>
            <div class="label">Schemas Auditados</div>
          </div>
          <div class="summary-card">
            <div class="metric" style="-webkit-text-fill-color: var(--critical)">{n_critical}</div>
            <div class="label">Críticos</div>
          </div>
          <div class="summary-card">
            <div class="metric" style="-webkit-text-fill-color: var(--high)">{n_high}</div>
            <div class="label">Altos</div>
          </div>
          <div class="summary-card">
            <div class="metric" style="-webkit-text-fill-color: var(--medium)">{n_medium}</div>
            <div class="label">Médios</div>
          </div>
          <div class="summary-card">
            <div class="metric" style="-webkit-text-fill-color: var(--critical)">{n_indexes}</div>
            <div class="label">Índices Inúteis</div>
          </div>
          <div class="summary-card">
            <div class="metric" style="-webkit-text-fill-color: var(--medium)">{n_triggers}</div>
            <div class="label">Problemas em Triggers</div>
          </div>
          <div class="summary-card">
            <div class="metric" style="-webkit-text-fill-color: var(--ok)">{n_ok}</div>
            <div class="label">Objetos OK</div>
          </div>
        </div>'''

    def _render_schema_section(self, result: dict) -> str:
        schema = result.get('schema', 'public')
        bloat  = result.get('bloat', [])
        stats  = result.get('table_stats', [])
        idxs   = result.get('indexes', [])
        trigs  = result.get('triggers', [])
        funcs  = result.get('functions')
        slow   = result.get('slow_queries')

        # Map by table name for merging
        bloat_map = {b.table_name: b for b in bloat}
        stats_map = {s.table_name: s for s in stats}
        idx_map   = {i.table_name: i for i in idxs}
        trig_map  = {t.table_name: t for t in trigs}

        all_tables = list(dict.fromkeys(
            list(bloat_map) + list(stats_map) + list(idx_map) + list(trig_map)
        ))

        tables_html = ''
        for tname in all_tables:
            tables_html += self._render_table_card(
                tname, schema,
                bloat_map.get(tname),
                stats_map.get(tname),
                idx_map.get(tname),
                trig_map.get(tname),
            )

        # Functions section
        funcs_html = self._render_functions(funcs) if funcs else ''

        # Slow queries
        slow_html = self._render_slow_queries(slow) if slow else ''

        return f'''
        <div class="section">
          <div class="schema-header">
            <span class="schema-badge">SCHEMA</span>
            <code style="font-family:var(--font-mono)">{schema}</code>
          </div>
          {tables_html}
          {funcs_html}
          {slow_html}
        </div>'''

    def _render_table_card(self, tname, schema, bloat, stats, idx, trig) -> str:
        # Determinar severidade geral
        sevs = [
            getattr(bloat, 'severity', 'INFO'),
            getattr(stats, 'severity', 'INFO'),
            getattr(idx,   'severity', 'INFO'),
            getattr(trig,  'severity', 'INFO'),
        ]
        worst = min(sevs, key=lambda s: SEVERITY_ORDER.get(s, 99))

        # Métricas resumidas para o pill
        pills = []
        if bloat:
            pills.append(f"Bloat: {bloat.bloat_pct:.1f}% | Tamanho: {bloat.total_size}")
        if stats:
            pills.append(f"Seq Scan: {stats.seq_scan_pct:.0f}% | {stats.column_count} colunas")
        if idx:
            pills.append(f"Índices inúteis: {len(idx.unused)}")
        if trig:
            pills.append(f"Triggers: {len(trig.triggers)}")

        pills_html = ''.join(f'<span class="meta-pill">{p}</span>' for p in pills)

        # Body tabs
        body_parts = []
        # Tab 1: Bloat + Stats
        body_parts.append(self._render_bloat_stats_tab(tname, bloat, stats))
        # Tab 2: Indexes
        body_parts.append(self._render_index_tab(tname, idx))
        # Tab 3: Triggers
        body_parts.append(self._render_trigger_tab(tname, trig))
        # Tab 4: Columns structure
        body_parts.append(self._render_columns_tab(stats))

        uid = tname.replace(' ', '_')
        tabs_nav = f'''
          <div data-tabs>
            <div class="tab-nav">
              <button class="tab-btn active" data-target="tab-bloat-{uid}">📊 Bloat & Stats</button>
              <button class="tab-btn" data-target="tab-idx-{uid}">🗂️ Índices</button>
              <button class="tab-btn" data-target="tab-trig-{uid}">⚡ Triggers</button>
              <button class="tab-btn" data-target="tab-cols-{uid}">🏗️ Estrutura</button>
            </div>
            <div id="tab-bloat-{uid}" class="tab-pane active">{body_parts[0]}</div>
            <div id="tab-idx-{uid}"   class="tab-pane">{body_parts[1]}</div>
            <div id="tab-trig-{uid}"  class="tab-pane">{body_parts[2]}</div>
            <div id="tab-cols-{uid}"  class="tab-pane">{body_parts[3]}</div>
          </div>'''

        return f'''
        <div class="table-card" data-severity="{worst}">
          <div class="table-card-header">
            <span class="table-name">{tname}</span>
            <div class="table-meta">{pills_html}</div>
            <span class="sev sev-{worst}">{SEVERITY_EMOJI.get(worst,'')} {worst}</span>
            <span class="chevron">▼</span>
          </div>
          <div class="table-card-body">
            {tabs_nav}
          </div>
        </div>'''

    def _render_bloat_stats_tab(self, tname, bloat, stats) -> str:
        html = ''

        if bloat:
            sev_color = SEVERITY_COLOR.get(bloat.severity, '#a4b0be')
            html += f'''
              <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(160px,1fr));gap:12px;margin-bottom:20px;">
                <div style="background:#0f1320;border:1px solid var(--border);border-radius:10px;padding:14px 18px;">
                  <div style="font-size:11px;color:var(--text-muted);margin-bottom:4px;text-transform:uppercase">Dead Tuples</div>
                  <div style="font-size:22px;font-weight:700;color:{sev_color}">{bloat.n_dead_tup:,}</div>
                </div>
                <div style="background:#0f1320;border:1px solid var(--border);border-radius:10px;padding:14px 18px;">
                  <div style="font-size:11px;color:var(--text-muted);margin-bottom:4px;text-transform:uppercase">Live Tuples</div>
                  <div style="font-size:22px;font-weight:700;color:var(--ok)">{bloat.n_live_tup:,}</div>
                </div>
                <div style="background:#0f1320;border:1px solid var(--border);border-radius:10px;padding:14px 18px;">
                  <div style="font-size:11px;color:var(--text-muted);margin-bottom:4px;text-transform:uppercase">Bloat %</div>
                  <div style="font-size:22px;font-weight:700;color:{sev_color}">{bloat.bloat_pct:.1f}%</div>
                </div>
                <div style="background:#0f1320;border:1px solid var(--border);border-radius:10px;padding:14px 18px;">
                  <div style="font-size:11px;color:var(--text-muted);margin-bottom:4px;text-transform:uppercase">Tamanho Total</div>
                  <div style="font-size:22px;font-weight:700;color:var(--text-primary)">{bloat.total_size}</div>
                </div>
                <div style="background:#0f1320;border:1px solid var(--border);border-radius:10px;padding:14px 18px;">
                  <div style="font-size:11px;color:var(--text-muted);margin-bottom:4px;text-transform:uppercase">Último Vacuum</div>
                  <div style="font-size:14px;font-weight:600;color:var(--text-primary)">{bloat.last_autovacuum or bloat.last_vacuum or 'Nunca'}</div>
                </div>
              </div>'''
            html += self._render_findings_and_recs(bloat.findings, bloat.recommendations, bloat.severity)

        if stats:
            html += f'<hr class="divider">'
            sev_color = SEVERITY_COLOR.get(stats.severity, '#a4b0be')
            html += f'''
              <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(160px,1fr));gap:12px;margin-bottom:20px;margin-top:8px;">
                <div style="background:#0f1320;border:1px solid var(--border);border-radius:10px;padding:14px 18px;">
                  <div style="font-size:11px;color:var(--text-muted);margin-bottom:4px;text-transform:uppercase">Seq Scans</div>
                  <div style="font-size:22px;font-weight:700;color:{sev_color}">{stats.seq_scan:,}</div>
                </div>
                <div style="background:#0f1320;border:1px solid var(--border);border-radius:10px;padding:14px 18px;">
                  <div style="font-size:11px;color:var(--text-muted);margin-bottom:4px;text-transform:uppercase">% Seq Scan</div>
                  <div style="font-size:22px;font-weight:700;color:{sev_color}">{stats.seq_scan_pct:.1f}%</div>
                </div>
                <div style="background:#0f1320;border:1px solid var(--border);border-radius:10px;padding:14px 18px;">
                  <div style="font-size:11px;color:var(--text-muted);margin-bottom:4px;text-transform:uppercase">HOT Update %</div>
                  <div style="font-size:22px;font-weight:700;color:var(--ok)">{stats.hot_upd_pct:.1f}%</div>
                </div>
                <div style="background:#0f1320;border:1px solid var(--border);border-radius:10px;padding:14px 18px;">
                  <div style="font-size:11px;color:var(--text-muted);margin-bottom:4px;text-transform:uppercase">INSERT/UPDATE/DELETE</div>
                  <div style="font-size:14px;font-weight:600;color:var(--text-primary)">{stats.n_tup_ins:,} / {stats.n_tup_upd:,} / {stats.n_tup_del:,}</div>
                </div>
              </div>'''
            html += self._render_findings_and_recs(stats.findings, stats.recommendations, stats.severity)

        return html or '<p style="color:var(--text-muted)">Nenhum dado disponível.</p>'

    def _render_index_tab(self, tname, idx) -> str:
        if not idx:
            return '<p style="color:var(--text-muted)">Nenhum dado de índice disponível.</p>'

        rows_html = ''
        for i in idx.indexes:
            scan_color = 'var(--critical)' if (i.idx_scan == 0 and not i.is_primary and not i.is_unique) else 'var(--ok)'
            rows_html += f'''
              <tr>
                <td><code style="font-family:var(--font-mono);font-size:12px;color:#c084fc">{i.index_name}</code></td>
                <td>{'🔑 PK' if i.is_primary else ('🔒 UNIQUE' if i.is_unique else '📋')}</td>
                <td style="color:{scan_color};font-weight:600">{i.idx_scan:,}</td>
                <td>{i.index_size}</td>
                <td style="font-size:11px;font-family:var(--font-mono);color:#9ecfe8">{', '.join(i.columns)}</td>
              </tr>'''

        html = f'''
          <div style="overflow-x:auto;margin-bottom:20px;">
            <table class="data-table">
              <thead>
                <tr>
                  <th>Nome do Índice</th><th>Tipo</th><th>Scans</th>
                  <th>Tamanho</th><th>Colunas</th>
                </tr>
              </thead>
              <tbody>{rows_html}</tbody>
            </table>
          </div>'''

        html += self._render_findings_and_recs(idx.findings, idx.recommendations, idx.severity)
        return html

    def _render_trigger_tab(self, tname, trig) -> str:
        if not trig:
            return '<p style="color:var(--text-muted)">Nenhum trigger encontrado.</p>'

        trig_list = ''
        for ti in trig.triggers:
            when_badge = (
                '<span style="background:rgba(46,213,115,.15);color:var(--ok);padding:2px 8px;border-radius:10px;font-size:11px">✓ tem WHEN</span>'
                if ti.has_when_clause else
                '<span style="background:rgba(255,71,87,.15);color:var(--critical);padding:2px 8px;border-radius:10px;font-size:11px">⚠ sem WHEN</span>'
            )
            events_str = ' | '.join(ti.events)
            trig_list += f'''
              <div style="background:#0f1320;border:1px solid var(--border);border-radius:10px;padding:14px 18px;margin-bottom:10px;">
                <div style="display:flex;align-items:center;gap:10px;margin-bottom:8px;">
                  <code style="font-family:var(--font-mono);color:#c084fc;font-size:14px;font-weight:600">{ti.trigger_name}</code>
                  <span style="color:var(--text-muted);font-size:12px">{ti.timing} {events_str} FOR EACH {ti.level}</span>
                  {when_badge}
                </div>
                <div style="font-size:12px;color:var(--text-muted)">
                  Função: <code style="color:#9ecfe8">{ti.function_name}</code>
                </div>
              </div>'''

        html = trig_list
        html += self._render_findings_and_recs(trig.findings, trig.recommendations, trig.severity)
        return html

    def _render_columns_tab(self, stats) -> str:
        if not stats or not stats.columns_detail:
            return '<p style="color:var(--text-muted)">Estrutura de colunas não disponível.</p>'

        cols_html = ''
        for col in stats.columns_detail:
            max_len = f'({col["max_length"]})' if col.get('max_length') else ''
            null_indicator = '' if col.get('nullable') == 'YES' else '<span style="color:var(--medium);font-size:10px;margin-left:4px">NOT NULL</span>'
            cols_html += f'''
              <div class="col-item">
                <div class="col-name">{col["name"]}{null_indicator}</div>
                <div class="col-type">{col["type"]}{max_len}</div>
              </div>'''

        return f'''
          <div style="margin-bottom:10px;font-size:13px;color:var(--text-muted)">
            Total: <strong style="color:var(--text-primary)">{stats.column_count} colunas</strong>
          </div>
          <div class="col-grid">{cols_html}</div>'''

    def _render_functions(self, funcs) -> str:
        if not funcs or not funcs.findings:
            return ''
        html = '''
          <div class="table-card" style="margin-top:20px;">
            <div class="table-card-header" onclick="this.closest('.table-card').classList.toggle('open')">
              <span class="table-name">⚙️ Functions</span>
              <div class="table-meta"><span class="meta-pill">Volatilidade & Paralelismo</span></div>
              <span class="chevron">▼</span>
            </div>
            <div class="table-card-body">'''
        html += self._render_findings_and_recs(funcs.findings, funcs.recommendations, funcs.severity)
        html += '</div></div>'
        return html

    def _render_slow_queries(self, slow) -> str:
        if not slow:
            return ''
        if not slow.available:
            return f'''
              <div style="background:rgba(255,165,2,.1);border:1px solid rgba(255,165,2,.3);
                          border-radius:12px;padding:16px 20px;margin-top:20px;color:var(--medium);">
                ⚠️ {slow.findings[0] if slow.findings else "pg_stat_statements não disponível"}
              </div>'''

        queries = slow.table_specific or slow.top_by_mean_time
        if not queries:
            return ''

        rows_html = ''
        for i, q in enumerate(queries[:10]):
            sev_color = SEVERITY_COLOR.get(q.severity, '#a4b0be')
            rows_html += f'''
              <tr>
                <td style="font-weight:700;color:{sev_color}">{q.mean_exec_time_ms:.1f}ms</td>
                <td style="color:var(--text-muted)">{q.calls:,}</td>
                <td style="font-weight:600">{q.total_exec_time_ms/1000:.1f}s</td>
                <td style="color:var(--ok)">{q.cache_hit_pct:.1f}%</td>
                <td><code class="query-text">{self._esc(q.query_preview[:150])}</code></td>
              </tr>'''

        return f'''
          <div class="table-card" style="margin-top:20px;">
            <div class="table-card-header" onclick="this.closest('.table-card').classList.toggle('open')">
              <span class="table-name">🐌 Queries Lentas (pg_stat_statements)</span>
              <div class="table-meta"><span class="meta-pill">Top 10 por tempo médio</span></div>
              <span class="chevron">▼</span>
            </div>
            <div class="table-card-body">
              <div style="overflow-x:auto">
                <table class="data-table">
                  <thead>
                    <tr><th>Mean Time</th><th>Calls</th><th>Total Time</th><th>Cache Hit</th><th>Query</th></tr>
                  </thead>
                  <tbody>{rows_html}</tbody>
                </table>
              </div>
            </div>
          </div>'''

    def _render_findings_and_recs(self, findings, recs, severity) -> str:
        if not findings and not recs:
            return ''

        html = '<ul class="findings-list">'
        for f in findings:
            sev_class = 'finding-' + severity if severity in ('CRITICAL', 'HIGH', 'MEDIUM') else ''
            html += f'<li class="finding-item {sev_class}">{self._esc(f)}</li>'
        html += '</ul>'

        for rec in recs:
            tenant = (
                '<span class="tenant-safe safe">✓ Seguro para todos os tenants</span>'
                if rec.get('tenant_safe')
                else '<span class="tenant-safe unsafe">⚠ Revisar por tenant</span>'
            )
            sql_esc = self._esc(rec.get('sql', ''))
            html += f'''
              <div class="rec-card">
                <div class="rec-header">
                  <span style="font-size:18px">🔧</span>
                  <span class="rec-title">{self._esc(rec.get("title",""))}</span>
                  {tenant}
                </div>
                <div class="rec-body">
                  <div class="rec-impact">💡 {self._esc(rec.get("impact",""))}</div>
                  <pre>{sql_esc}</pre>
                </div>
              </div>'''
        return html

    def _esc(self, text: str) -> str:
        return (str(text)
                .replace('&', '&amp;')
                .replace('<', '&lt;')
                .replace('>', '&gt;'))

    # ==================================================================
    # 2. Markdown — Documentação Estrutural
    # ==================================================================
    def generate_markdown(self) -> str:
        path = os.path.join(self.output_dir, f'galatea_audit_{self.timestamp}.md')
        md   = self._build_markdown()
        with open(path, 'w', encoding='utf-8') as f:
            f.write(md)
        return path

    def _build_markdown(self) -> str:
        lines = [
            '# Projeto Galatea 2026 — Relatório de Auditoria Estrutural',
            f'',
            f'**Data:** {datetime.now().strftime("%d/%m/%Y %H:%M")}  ',
            f'**Modo:** 🔒 READ-ONLY — Nenhuma modificação foi feita  ',
            f'**Schemas:** {len(self.all_results)}  ',
            f'',
            '---',
            '',
        ]

        for result in self.all_results:
            schema = result.get('schema', 'public')
            lines += [f'## Schema: `{schema}`', '']

            # Bloat
            for b in result.get('bloat', []):
                lines += [
                    f'### Tabela `{b.table_name}` — Bloat & Vacuum',
                    '',
                    f'| Métrica | Valor |',
                    f'|---|---|',
                    f'| Live tuples | {b.n_live_tup:,} |',
                    f'| Dead tuples | {b.n_dead_tup:,} |',
                    f'| Bloat % | **{b.bloat_pct:.1f}%** |',
                    f'| Tamanho total | {b.total_size} |',
                    f'| Último VACUUM | {b.last_vacuum or b.last_autovacuum or "Nunca"} |',
                    f'| Severidade | {SEVERITY_EMOJI.get(b.severity,"")} {b.severity} |',
                    '',
                ]
                for finding in b.findings:
                    lines.append(f'> ⚠️ {finding}')
                lines.append('')
                for rec in b.recommendations:
                    lines += [
                        f'**🔧 {rec["title"]}**',
                        f'',
                        f'*{rec["impact"]}*',
                        f'',
                        f'```sql',
                        rec['sql'],
                        f'```',
                        f'',
                    ]

            # Indexes
            for ir in result.get('indexes', []):
                if not ir.findings:
                    continue
                lines += [f'### Tabela `{ir.table_name}` — Índices', '']

                # Table of all indexes
                lines += ['| Índice | Tipo | Scans | Tamanho | Colunas |', '|---|---|---|---|---|']
                for idx in ir.indexes:
                    tipo = 'PK' if idx.is_primary else ('UNIQUE' if idx.is_unique else 'Normal')
                    lines.append(
                        f'| `{idx.index_name}` | {tipo} | {idx.idx_scan:,} | {idx.index_size} | {", ".join(idx.columns)} |'
                    )
                lines.append('')

                for finding in ir.findings:
                    lines.append(f'> ⚠️ {finding}')
                lines.append('')
                for rec in ir.recommendations:
                    lines += [f'**🔧 {rec["title"]}**', '', f'```sql', rec['sql'], f'```', '']

            # Triggers
            for tr in result.get('triggers', []):
                if not tr.findings:
                    continue
                lines += [f'### Tabela `{tr.table_name}` — Triggers', '']
                for finding in tr.findings:
                    lines.append(f'> ⚠️ {finding}')
                lines.append('')
                for rec in tr.recommendations:
                    lines += [f'**🔧 {rec["title"]}**', '', f'```sql', rec['sql'], f'```', '']

            # Functions
            funcs = result.get('functions')
            if funcs and funcs.findings:
                lines += ['### Functions', '']
                for finding in funcs.findings:
                    lines.append(f'> ⚠️ {finding}')
                lines.append('')
                for rec in funcs.recommendations:
                    lines += [f'**🔧 {rec["title"]}**', '', f'```sql', rec['sql'], f'```', '']

        lines += ['', '---', '*Relatório gerado pelo Projeto Galatea 2026 — modo READ-ONLY*']
        return '\n'.join(lines)

    # ==================================================================
    # 3. otimizacoes.sql — Script de aplicação manual
    # ==================================================================
    def generate_optimization_script(self) -> str:
        path = os.path.join(self.output_dir, f'otimizacoes_{self.timestamp}.sql')
        sql  = self._build_sql_script()
        with open(path, 'w', encoding='utf-8') as f:
            f.write(sql)
        return path

    def _build_sql_script(self) -> str:
        now   = datetime.now().strftime('%d/%m/%Y %H:%M')
        lines = [
            '-- ============================================================',
            '--  PROJETO GALATEA 2026 — Script de Otimizações',
            f'--  Gerado em: {now}',
            '--',
            '--  ⚠️  INSTRUÇÕES OBRIGATÓRIAS:',
            '--  1. Revisar CADA bloco individualmente antes de executar.',
            '--  2. Executar em ambiente de HOMOLOGAÇÃO primeiro.',
            '--  3. Fazer backup antes de qualquer ALTER/DROP.',
            '--  4. Blocos marcados com [REVISAR POR TENANT] precisam de',
            '--     ajuste de schema antes de rodar nos outros 34 tenants.',
            '--  5. Nenhuma modificação de tipo de dado (compatibilidade Java 7).',
            '-- ============================================================',
            '',
        ]

        # Agrupar por prioridade: CRITICAL, HIGH, MEDIUM, LOW
        priority_buckets: dict[str, list] = {
            'CRITICAL': [], 'HIGH': [], 'MEDIUM': [], 'LOW': [],
        }

        for result in self.all_results:
            schema = result.get('schema', 'public')

            def collect(items, sev_attr='severity'):
                for item in items:
                    sev = getattr(item, sev_attr, 'INFO')
                    recs = getattr(item, 'recommendations', [])
                    tname = getattr(item, 'table_name', '') or getattr(item, 'schema', schema)
                    for rec in recs:
                        if sev in priority_buckets:
                            priority_buckets[sev].append((schema, tname, item, rec))

            collect(result.get('bloat', []))
            collect(result.get('table_stats', []))
            collect(result.get('indexes', []))
            collect(result.get('triggers', []))
            funcs = result.get('functions')
            if funcs:
                for rec in getattr(funcs, 'recommendations', []):
                    sev = getattr(funcs, 'severity', 'INFO')
                    if sev in priority_buckets:
                        priority_buckets[sev].append((schema, 'functions', funcs, rec))

        priority_labels = {
            'CRITICAL': '🔴 CRÍTICO — Aplicar com urgência',
            'HIGH':     '🟠 ALTO — Aplicar no próximo ciclo de manutenção',
            'MEDIUM':   '🟡 MÉDIO — Planejar para as próximas semanas',
            'LOW':      '🔵 BAIXO — Aplicar quando conveniente',
        }

        for priority, items in priority_buckets.items():
            if not items:
                continue
            label = priority_labels[priority]
            lines += [
                '',
                f'-- ============================================================',
                f'-- {label}',
                f'-- ============================================================',
                '',
            ]
            for schema, tname, item, rec in items:
                tenant_note = (
                    '-- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]'
                    if rec.get('tenant_safe')
                    else '-- [REVISAR POR TENANT — ajustar schema conforme necessário]'
                )
                lines += [
                    f'-- ──────────────────────────────────────────────────────',
                    f'-- Schema: {schema}  |  Objeto: {tname}',
                    f'-- Otimização: {rec.get("title","")}',
                    f'-- Impacto: {rec.get("impact","")}',
                    f'-- {tenant_note}',
                    f'--',
                    rec.get('sql', '-- (sem SQL gerado)'),
                    '',
                ]

        # Apêndice: duplicar para todos os tenants
        lines += [
            '',
            '-- ============================================================',
            '-- APÊNDICE: Replicação para múltiplos tenants',
            '-- Para aplicar o mesmo script em outros schemas, use:',
            '-- SET search_path TO tenant_XX, public;',
            '-- ... (bloco da otimização) ...',
            '-- RESET search_path;',
            '-- ============================================================',
            '',
            '-- Fim do arquivo — Projeto Galatea 2026',
        ]

        return '\n'.join(lines)
