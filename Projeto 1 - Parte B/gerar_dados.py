import os
os.chdir(os.path.dirname(os.path.abspath(__file__)))

import pandas as pd
import random
random.seed(42)

# ============================================================
# GERACAO DE DADOS SINTETIZADOS - Sistema de Triagem SNS24
# Projecto 1B - Tecnicas de Inteligencia Artificial
#
# Este script gera uma base de dados sintetizada com casos
# de triagem clinica, consistentes com o fluxo do algoritmo
# SNS24 (protocolo Altitude).
#
# Cada linha representa um utente com os seus sintomas (0/1)
# e o resultado esperado do encaminhamento.
#
# Os dados gerados serao usados pelo treinar_modelo.py para
# aprender regras automaticamente via Decision Tree (sklearn).
#
# Para executar: python gerar_dados.py
# Ficheiro gerado: triagem_dados.csv
# ============================================================

# ------------------------------------------------------------
# ESTRUTURA DAS COLUNAS
#
# Cada coluna e um facto binario (0 = ausente, 1 = presente):
#
# PRE-TRIAGEM:
#   inconsciente                 - utente inconsciente
#   dificuldade_respiratoria_grave - dificuldade resp. grave
#   hemorragia_grave             - hemorragia grave
#
# CONTROLO DE FLUXO:
#   entrou_algoritmo             - passou a pre-triagem e tem
#                                  pelo menos um sintoma entrada
#   passou_bloco_social          - chegou ao bloco social (Q20)
#   passou_bloco_covid           - chegou ao bloco COVID (Q21)
#
# ALGORITMO - FEBRE:
#   covid_180_dias               - teve COVID nos ultimos 180 dias
#   febre                        - febre > 38C
#   febre_muito_alta             - febre >= 40C axilar
#   febre_grave                  - febre > 48h ou nao melhora
#   convulsao_febril             - historico de convulsoes febreis
#   desidratacao                 - sinais de desidratacao
#   sinais_meningite             - cefaleia, rigidez, fotofobia...
#
# ALGORITMO - RESPIRATORIO:
#   dispneia                     - falta de ar grave
#   obstrucao_via_aerea          - garganta a fechar / lingua inchada
#   respiracao_ruidosa           - pieira, retracoes
#
# ALGORITMO - TOSSE:
#   tosse_nova                   - tosse nova ou piorada
#   expectoracao                 - tosse com expectoracao
#
# ALGORITMO - OUTROS SINTOMAS:
#   outros_sintomas              - mialgias, dor abdominal, etc.
#   condicao_risco               - gravidez, oncologia, etc.
#
# ALGORITMO - OLFATO/PALADAR:
#   perda_olfato                 - perda subita de olfato
#   causa_conhecida_olfato       - olfato com causa conhecida
#   perda_paladar                - perda/alteracao de paladar
#   causa_conhecida_paladar      - paladar com causa conhecida
#
# ALGORITMO - SOCIAL/COVID:
#   condicoes_casa               - tem telefone e apoio em casa
#   teste_positivo_recente       - teste COVID+ nos ultimos 10 dias
#
# RESULTADO (variavel alvo):
#   inem / adr_su / adr_csp / transferencia_sns24 /
#   autocuidado / autocuidado_sem_teste / autocuidado_seguimento
# ------------------------------------------------------------

casos = []

def caso(incons, dif_resp, hemorr,
         entrou, covid,
         febre, febre_alta, febre_grave, conv_febril, desidrat, sinais_mening,
         dispneia, obstr_via, resp_ruidosa,
         tosse_nova, expector,
         outros_sint, cond_risco,
         perda_olfato, causa_olfato,
         perda_paladar, causa_paladar,
         bloco_social, cond_casa,
         bloco_covid, teste_pos,
         resultado):
    """Adiciona um caso a lista com todos os factos e resultado."""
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
        'passou_bloco_social':           bloco_social,
        'condicoes_casa':                cond_casa,
        'passou_bloco_covid':            bloco_covid,
        'teste_positivo_recente':        teste_pos,
        'resultado':                     resultado
    })

# Guia de leitura dos argumentos:
# caso(incons, dif_resp, hemorr,
#      entrou, covid,
#      febre, febre_alta, febre_grave, conv_febril, desidrat, sinais_mening,
#      dispneia, obstr_via, resp_ruidosa,
#      tosse_nova, expector,
#      outros_sint, cond_risco,
#      perda_olfato, causa_olfato, perda_paladar, causa_paladar,
#      bloco_social, cond_casa,
#      bloco_covid, teste_pos,
#      resultado)

# ============================================================
# GERACAO DOS CASOS POR CATEGORIA
#
# Cada categoria corresponde a um caminho no fluxo do algoritmo.
# Os factos de cada caso sao escolhidos de forma a reflectir
# exactamente o que estaria em memoria no momento da inferencia.
#
# Regra geral:
#   - entrou_algoritmo=0 => casos de pre-triagem (INEM directo)
#   - entrou_algoritmo=1 => casos que passaram a pre-triagem
#   - So os factos relevantes para o resultado estao a 1
# ============================================================

# ------------------------------------------------------------
# PRE-TRIAGEM => INEM (75 casos)
# O utente nao passa da pre-triagem.
# entrou_algoritmo=0, todos os outros factos sao 0.
# ------------------------------------------------------------
for _ in range(25):
    caso(1,0,0, 0,0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 0,0, 'inem')
for _ in range(25):
    caso(0,1,0, 0,0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 0,0, 'inem')
for _ in range(25):
    caso(0,0,1, 0,0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 0,0, 'inem')

# ------------------------------------------------------------
# SEM SINTOMAS DE ENTRADA => TRANSFERENCIA (30 casos)
# O utente nao tem nenhum sintoma de entrada.
# entrou_algoritmo=0, tudo 0.
# ------------------------------------------------------------
for _ in range(30):
    caso(0,0,0, 0,0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 0,0, 'transferencia_sns24')

# ------------------------------------------------------------
# Q1: COVID NOS ULTIMOS 180 DIAS => TRANSFERENCIA (25 casos)
# entrou=1, covid=1, resto 0.
# ------------------------------------------------------------
for _ in range(25):
    caso(0,0,0, 1,1, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 0,0, 'transferencia_sns24')

# ------------------------------------------------------------
# BLOCO FEBRE => ADR-SU
# Varios sub-casos de febre grave.
# ------------------------------------------------------------

# Febre muito alta (>= 40C axilar) - 30 casos
for _ in range(30):
    caso(0,0,0, 1,0, 0,1,0,0,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 0,0, 'adr_su')

# Febre > 48h ou nao melhora com medicacao - 30 casos
for _ in range(30):
    caso(0,0,0, 1,0, 1,0,1,0,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 0,0, 'adr_su')

# Febre com historico de convulsoes febreis - 25 casos
for _ in range(25):
    caso(0,0,0, 1,0, 1,0,0,1,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 0,0, 'adr_su')

# Febre com sinais de meningite - 25 casos
for _ in range(25):
    caso(0,0,0, 1,0, 1,0,0,0,0,1, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 0,0, 'adr_su')

# ------------------------------------------------------------
# BLOCO FEBRE => ADR-CSP
# ------------------------------------------------------------

# Febre com desidratacao - 35 casos
for _ in range(35):
    caso(0,0,0, 1,0, 1,0,0,0,1,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 0,0, 'adr_csp')

# ------------------------------------------------------------
# BLOCO RESPIRATORIO => ADR-SU
# ------------------------------------------------------------

# Dispneia (falta de ar grave) - 30 casos
for _ in range(30):
    caso(0,0,0, 1,0, 0,0,0,0,0,0, 1,0,0, 0,0, 0,0, 0,0,0,0, 0,0, 0,0, 'adr_su')

# Respiracao ruidosa ou pieira - 25 casos
for _ in range(25):
    caso(0,0,0, 1,0, 0,0,0,0,0,0, 0,0,1, 0,0, 0,0, 0,0,0,0, 0,0, 0,0, 'adr_su')

# ------------------------------------------------------------
# BLOCO RESPIRATORIO => INEM
# Obstrucao da via aerea (emergencia absoluta) - 25 casos
# ------------------------------------------------------------
for _ in range(25):
    caso(0,0,0, 1,0, 0,0,0,0,0,0, 0,1,0, 0,0, 0,0, 0,0,0,0, 0,0, 0,0, 'inem')

# ------------------------------------------------------------
# BLOCO TOSSE => ADR-CSP
# Tosse nova com expectoracao - 35 casos
# ------------------------------------------------------------
for _ in range(35):
    caso(0,0,0, 1,0, 0,0,0,0,0,0, 0,0,0, 1,1, 0,0, 0,0,0,0, 0,0, 0,0, 'adr_csp')

# ------------------------------------------------------------
# BLOCO OUTROS SINTOMAS => ADR-SU
# Outros sintomas COM condicao de risco - 25 casos
# ------------------------------------------------------------
for _ in range(25):
    caso(0,0,0, 1,0, 0,0,0,0,0,0, 0,0,0, 0,0, 1,1, 0,0,0,0, 0,0, 0,0, 'adr_su')

# ------------------------------------------------------------
# BLOCO OUTROS SINTOMAS => ADR-CSP
# ------------------------------------------------------------

# Outros sintomas SEM condicao de risco - 35 casos
for _ in range(35):
    caso(0,0,0, 1,0, 0,0,0,0,0,0, 0,0,0, 0,0, 1,0, 0,0,0,0, 0,0, 0,0, 'adr_csp')

# Condicao de risco isolada (sem outros sintomas) - 35 casos
for _ in range(35):
    caso(0,0,0, 1,0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,1, 0,0,0,0, 0,0, 0,0, 'adr_csp')

# ------------------------------------------------------------
# BLOCO OLFATO => TRANSFERENCIA
# Perda de olfato com causa conhecida - 25 casos
# (quimioterapia, cirurgia ou traumatismo)
# ------------------------------------------------------------
for _ in range(25):
    caso(0,0,0, 1,0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 1,1,0,0, 0,0, 0,0, 'transferencia_sns24')

# ------------------------------------------------------------
# BLOCO PALADAR => TRANSFERENCIA
# Perda de paladar com causa conhecida - 25 casos
# ------------------------------------------------------------
for _ in range(25):
    caso(0,0,0, 1,0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 0,0,1,1, 0,0, 0,0, 'transferencia_sns24')

# ------------------------------------------------------------
# BLOCO SOCIAL => AUTOCUIDADO
# Tem condicoes para ficar em casa - 30 casos
# passou_bloco_social=1, condicoes_casa=1
# ------------------------------------------------------------
for _ in range(30):
    caso(0,0,0, 1,0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 1,1, 0,0, 'autocuidado')

# ------------------------------------------------------------
# BLOCO SOCIAL => ADR-CSP
# Sem condicoes para ficar em casa - 35 casos
# passou_bloco_social=1, condicoes_casa=0
# ------------------------------------------------------------
for _ in range(35):
    caso(0,0,0, 1,0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 0,0,0,0, 1,0, 0,0, 'adr_csp')

# ------------------------------------------------------------
# BLOCO COVID => AUTOCUIDADO SEM TESTE (30 casos)
# Perda de olfato/paladar sem causa + teste positivo recente
# passou_bloco_covid=1, perda_olfato=1, teste_pos=1
# ------------------------------------------------------------
for _ in range(30):
    caso(0,0,0, 1,0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 1,0,0,0, 0,0, 1,1, 'autocuidado_sem_teste')

# ------------------------------------------------------------
# BLOCO COVID => AUTOCUIDADO COM SEGUIMENTO (30 casos)
# Perda de olfato/paladar sem causa + sem teste positivo
# passou_bloco_covid=1, perda_olfato=1, teste_pos=0
# ------------------------------------------------------------
for _ in range(30):
    caso(0,0,0, 1,0, 0,0,0,0,0,0, 0,0,0, 0,0, 0,0, 1,0,0,0, 0,0, 1,0, 'autocuidado_seguimento')

# ============================================================
# GUARDAR CSV
# ============================================================

df = pd.DataFrame(casos)

# Baralhar os casos para evitar que o modelo aprenda pela ordem
df = df.sample(frac=1, random_state=42).reset_index(drop=True)

df.to_csv('triagem_dados.csv', index=False)

print('============================================================')
print('  BASE DE DADOS GERADA - Triagem SNS24')
print('============================================================')
print(f'  Total de casos: {len(df)}')
print(f'  Total de colunas: {len(df.columns) - 1} features + resultado')
print()
print('  Distribuicao por resultado:')
for resultado, count in df['resultado'].value_counts().items():
    print(f'    {resultado:<35} {count} casos')
print()
print('  Ficheiro guardado: triagem_dados.csv')
print('============================================================')