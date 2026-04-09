SELECT c.relname AS index_name, i.indisunique, pg_get_indexdef(i.indexrelid) AS def
FROM pg_index i
JOIN pg_class c ON c.oid = i.indexrelid
WHERE c.relname IN (
    'fins_kdtemi', 'fins_idx6', 'fins_idx4',
    'produtos_k_cdproduto', 'produtos_k2',
    'nfiscais_k0', 'idx_nfiscais_status_entrada', 'fki_dwnfiscais_finalidades_fk',
    'peds_cnped', 'itpeds_cnitped', 'itpeds_k2',
    'clis_idx4', 'clis_idx', 'clis_cdcnpjlike',
    'dialocalmovs_k_cdlocal_cdproduto_cnlote_dtmov', 'dialocalmovs_k_cdlocal',
    'similares_cdprodutos_unique', 'finalidades_pk'
);
