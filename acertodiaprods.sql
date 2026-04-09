SELECT
    thor_acdiaprods(cdproduto, '10'),
    cdproduto,
    s1, 
    qtlanca,
    s2
from
    (
        select
            cdproduto,
            qtlanca,
            thor_getqtsaldoinicial(
                cdproduto,
                (SELECT cast(nmcampo as date) FROM tabcd WHERE cdcampo = 'sysfile.aberta'),
                cast('10' as char(2))
            ) as s1,
            thor_getqtsaldofinal(cdproduto, current_date, '10') as s2
        from
            (
                select
                    cdproduto,
                    sum(qtde * qtsinal) as qtlanca
                from
                    kardexs
                where
                    status = '10'
                    and tpestoque = '10'
                    and dtmov > (SELECT cast(nmcampo as date) FROM tabcd WHERE cdcampo = 'sysfile.aberta')
                group by
                    cdproduto
            ) movimento
        where
            thor_getqtsaldoinicial(
                cdproduto,
                (SELECT cast(nmcampo as date) FROM tabcd WHERE cdcampo = 'sysfile.aberta'),
                cast('10' as char(2))
            ) + qtlanca <> thor_getqtsaldofinal(cdproduto, current_date, '10')
    ) diferenca;
