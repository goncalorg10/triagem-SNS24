import os
os.chdir(os.path.dirname(os.path.abspath(__file__)))

import pandas as pd
import random

random.seed(42)

casos = []

def caso(incons, dif_resp, hemorr, entrou, covid, febre, febre_alta, febre_grave,
         conv_febril, desidrat, sinais_mening, dispneia, obstr_via,
         resp_ruidosa, tosse_nova, expector, outros_sint, cond_risco,
         perda_olfato, causa_olfato, perda_paladar, causa_paladar,
         cond_casa, teste_pos, resultado):
    casos.append({
        'inconsciente':                  incons,
        'dificuldade_respiratoria_grave': dif_resp,
        'hemorragia_grave':              hemorr,
        'entrou_algoritmo':              entrou,
        'covid_180_dias':                covid,
        'febre':                         febre,
        'febre_muito_alta':              febre_alta,
        'febre_grave':                   febre_grave,
        'convulsao_febril':              conv_febril,
        'desidratacao':                  desidrat,
        'sinais_meningite':              sinais_mening,
        'dispneia':                      dispneia,
        'obstrucao_via_aerea':           obstr_via,
        'respiracao_ruidosa':            resp_ruidosa,
        'tosse_nova':                    tosse_nova,
        'expectoracao':                  expector,
        'outros_sintomas':               outros_sint,
        'condicao_risco':                cond_risco,
        'perda_olfato':                  perda_olfato,
        'causa_conhecida_olfato':        causa_olfato,
        'perda_paladar':                 perda_paladar,
        'causa_conhecida_paladar':       causa_paladar,
        'condicoes_casa':                cond_casa,
        'teste_positivo_recente':        teste_pos,
        'resultado':                     resultado
    })

# PRE-TRIAGEM => INEM (20 casos)
for _ in range(8):
    caso(1,0,0, 0, 0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 'inem')
for _ in range(6):
    caso(0,1,0, 0, 0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 'inem')
for _ in range(6):
    caso(0,0,1, 0, 0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 'inem')

# SEM SINTOMAS DE ENTRADA => TRANSFERENCIA (15 casos)
for _ in range(15):
    caso(0,0,0, 0, 0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 'transferencia_sns24')

# Q1: COVID 180 DIAS => TRANSFERENCIA (12 casos)
for _ in range(12):
    caso(0,0,0, 1, 1, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 'transferencia_sns24')

# FEBRE MUITO ALTA => ADR-SU (15 casos)
for _ in range(15):
    caso(0,0,0, 1, 0, 0,1,0,0,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 'adr_su')

# FEBRE GRAVE => ADR-SU (15 casos)
for _ in range(15):
    caso(0,0,0, 1, 0, 1,0,1,0,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 'adr_su')

# FEBRE COM CONVULSAO => ADR-SU (12 casos)
for _ in range(12):
    caso(0,0,0, 1, 0, 1,0,0,1,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 'adr_su')

# FEBRE COM SINAIS MENINGITE => ADR-SU (12 casos)
for _ in range(12):
    caso(0,0,0, 1, 0, 1,0,0,0,0,1, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 'adr_su')

# FEBRE COM DESIDRATACAO => ADR-CSP (12 casos)
for _ in range(12):
    caso(0,0,0, 1, 0, 1,0,0,0,1,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 'adr_csp')

# DISPNEIA => ADR-SU (15 casos)
for _ in range(15):
    caso(0,0,0, 1, 0, 0,0,0,0,0,0, 1,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 'adr_su')

# OBSTRUCAO VIA AEREA => INEM (12 casos)
for _ in range(12):
    caso(0,0,0, 1, 0, 0,0,0,0,0,0, 0,1,0, 0,0, 0,0, 0,0,0,0, 0,0, 'inem')

# RESPIRACAO RUIDOSA => ADR-SU (12 casos)
for _ in range(12):
    caso(0,0,0, 1, 0, 0,0,0,0,0,0, 0,0,1, 0,0, 0,0, 0,0,0,0, 0,0, 'adr_su')

# TOSSE COM EXPECTORACAO => ADR-CSP (12 casos)
for _ in range(12):
    caso(0,0,0, 1, 0, 0,0,0,0,0,0, 0,0,0, 1,1, 0,0, 0,0,0,0, 0,0, 'adr_csp')

# OUTROS SINTOMAS COM RISCO => ADR-SU (12 casos)
for _ in range(12):
    caso(0,0,0, 1, 0, 0,0,0,0,0,0, 0,0,0, 0,0, 1,1, 0,0,0,0, 0,0, 'adr_su')

# OUTROS SINTOMAS SEM RISCO => ADR-CSP (12 casos)
for _ in range(12):
    caso(0,0,0, 1, 0, 0,0,0,0,0,0, 0,0,0, 0,0, 1,0, 0,0,0,0, 0,0, 'adr_csp')

# CONDICAO RISCO SEM OUTROS SINTOMAS => ADR-CSP (12 casos)
for _ in range(12):
    caso(0,0,0, 1, 0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,1, 0,0,0,0, 0,0, 'adr_csp')

# PERDA OLFATO COM CAUSA => TRANSFERENCIA (12 casos)
for _ in range(12):
    caso(0,0,0, 1, 0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 1,1,0,0, 0,0, 'transferencia_sns24')

# PERDA PALADAR COM CAUSA => TRANSFERENCIA (12 casos)
for _ in range(12):
    caso(0,0,0, 1, 0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 0,0,1,1, 0,0, 'transferencia_sns24')

# CONDICOES SOCIAIS OK => AUTOCUIDADO (15 casos)
for _ in range(15):
    caso(0,0,0, 1, 0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 1,0, 'autocuidado')

# SEM CONDICOES SOCIAIS => ADR-CSP (15 casos)
for _ in range(15):
    caso(0,0,0, 1, 0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 'adr_csp')

# TESTE POSITIVO RECENTE => AUTOCUIDADO SEM TESTE (15 casos)
for _ in range(15):
    caso(0,0,0, 1, 0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 1,0,0,0, 0,1, 'autocuidado_sem_teste')

# SEM TESTE POSITIVO => AUTOCUIDADO COM SEGUIMENTO (15 casos)
for _ in range(15):
    caso(0,0,0, 1, 0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 1,0,0,0, 0,0, 'autocuidado_seguimento')

df = pd.DataFrame(casos)
df = df.sample(frac=1, random_state=42).reset_index(drop=True)
df.to_csv('triagem_dados.csv', index=False)

print(f'Total de casos gerados: {len(df)}')
print(f'\nDistribuicao por resultado:')
print(df['resultado'].value_counts())