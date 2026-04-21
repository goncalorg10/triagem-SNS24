% ============================================================
% BASE DE CONHECIMENTO - Sistema de Triagem SNS24
% Projecto 1A - Tecnicas de Inteligencia Artificial
%
% Contem todas as regras de producao do sistema.
% Cada regra le-se:
%   "o encaminhamento e X se existirem estes factos"
%
% Os factos sao criados dinamicamente pela interface
% consoante as respostas do utente.
% ============================================================

:- discontiguous encaminhamento/1.

% ------------------------------------------------------------
% PRE-TRIAGEM - Compromisso ABC
%
% Estas sao as situacoes de emergencia absoluta.
% Sao verificadas antes de qualquer outra pergunta.
% Qualquer uma delas e suficiente para chamar o INEM.
% ------------------------------------------------------------

encaminhamento(inem) :- sintoma(inconsciente).
encaminhamento(inem) :- sintoma(dificuldade_respiratoria_grave).
encaminhamento(inem) :- sintoma(hemorragia_grave).

% ------------------------------------------------------------
% CONTROLO DE ENTRADA NO ALGORITMO
%
% Se o utente nao tem nenhum sintoma de entrada (tosse, febre,
% falta de ar, alteracao de olfato ou paladar), o facto
% entrou_algoritmo nunca e criado e esta regra dispara,
% encaminhando para outro fluxo SNS24.
% ------------------------------------------------------------

encaminhamento(transferencia_sns24) :-
    \+ sintoma(entrou_algoritmo).

% ------------------------------------------------------------
% Q1 - COVID-19 nos ultimos 180 dias
%
% Se o utente teve COVID nos ultimos 6 meses, o algoritmo
% nao se aplica e e transferido para outro fluxo.
% ------------------------------------------------------------

encaminhamento(transferencia_sns24) :-
    sintoma(covid_180_dias).

% ------------------------------------------------------------
% BLOCO DA FEBRE - Questoes Q2 a Q7
%
% Avalia a gravidade da febre e os seus sintomas associados.
% ------------------------------------------------------------

% Q2: Febre muito alta (>= 40C axilar ou >= 41C retal)
encaminhamento(adr_su) :-
    sintoma(febre_muito_alta).

% Q4: Febre que dura mais de 48h ou nao melhora com medicacao
encaminhamento(adr_su) :-
    sintoma(febre),
    sintoma(febre_grave).

% Q5: Febre com historico de convulsoes febreis
encaminhamento(adr_su) :-
    sintoma(febre),
    sintoma(convulsao_febril).

% Q7: Febre com sinais de meningite
%     (cefaleia, rigidez do pescoco, fotofobia, manchas na pele)
encaminhamento(adr_su) :-
    sintoma(febre),
    sintoma(sinais_meningite).

% Q6: Febre com sinais de desidratacao
encaminhamento(adr_csp) :-
    sintoma(febre),
    sintoma(desidratacao).

% ------------------------------------------------------------
% BLOCO RESPIRATORIO - Questoes Q8 a Q10
%
% Avalia a gravidade dos sintomas respiratorios.
% ------------------------------------------------------------

% Q8: Falta de ar grave ou dificuldade aguda em respirar
encaminhamento(adr_su) :-
    sintoma(dispneia).

% Q9: Sensacao de garganta a fechar ou lingua inchada
%     (obstrucao da via aerea - emergencia absoluta)
encaminhamento(inem) :-
    sintoma(obstrucao_via_aerea).

% Q10: Respiracao ruidosa, retracoes no peito ou pieira
encaminhamento(adr_su) :-
    sintoma(respiracao_ruidosa).

% ------------------------------------------------------------
% BLOCO DA TOSSE - Questoes Q11 a Q12
% ------------------------------------------------------------

% Q12: Tosse nova com expectoracao ou sintomas associados
encaminhamento(adr_csp) :-
    sintoma(tosse_nova),
    sintoma(expectoracao).

% ------------------------------------------------------------
% BLOCO OUTROS SINTOMAS - Questoes Q13 a Q15
%
% Avalia outros sintomas como mialgias, dor abdominal,
% ardor ao urinar ou manchas na pele.
% ------------------------------------------------------------

% Q14: Outros sintomas com condicao de risco associada
encaminhamento(adr_su) :-
    sintoma(outros_sintomas),
    sintoma(condicao_risco).

% Q14: Outros sintomas sem condicao de risco
encaminhamento(adr_csp) :-
    sintoma(outros_sintomas),
    \+ sintoma(condicao_risco).

% Q15: Condicao de risco sem outros sintomas
%      (gravidez, oncologia, imunodeficiencia, dialise, etc.)
encaminhamento(adr_csp) :-
    sintoma(condicao_risco).

% ------------------------------------------------------------
% BLOCO DO OLFATO - Questoes Q16 a Q17
% ------------------------------------------------------------

% Q17: Perda subita de olfato com causa conhecida
%      (quimioterapia, cirurgia ou traumatismo)
encaminhamento(transferencia_sns24) :-
    sintoma(perda_olfato),
    sintoma(causa_conhecida_olfato).

% ------------------------------------------------------------
% BLOCO DO PALADAR - Questoes Q18 a Q19
% ------------------------------------------------------------

% Q19: Perda ou alteracao subita do paladar com causa conhecida
%      (quimioterapia, cirurgia ou traumatismo)
encaminhamento(transferencia_sns24) :-
    sintoma(perda_paladar),
    sintoma(causa_conhecida_paladar).

% ------------------------------------------------------------
% BLOCO SOCIAL - Questao Q20
%
% Verifica se o utente tem condicoes para ficar em casa.
% So dispara quando o facto passou_bloco_social esta presente,
% evitando que esta regra dispare fora de contexto.
% ------------------------------------------------------------

% Q20: Tem telefone e apoio em casa => autocuidado domiciliario
encaminhamento(autocuidado) :-
    sintoma(passou_bloco_social),
    sintoma(condicoes_casa).

% Q20: Nao tem condicoes em casa => centro de saude
encaminhamento(adr_csp) :-
    sintoma(passou_bloco_social),
    \+ sintoma(condicoes_casa).

% ------------------------------------------------------------
% BLOCO TESTE COVID - Questao Q21
%
% Verifica se ha teste positivo recente.
% So dispara quando o facto passou_bloco_covid esta presente.
% ------------------------------------------------------------

% Q21: Teste positivo a COVID nos ultimos 10 dias
encaminhamento(autocuidado_sem_teste) :-
    sintoma(passou_bloco_covid),
    sintoma(teste_positivo_recente).

% Q21: Sem teste positivo recente confirmado
encaminhamento(autocuidado_seguimento) :-
    sintoma(passou_bloco_covid),
    \+ sintoma(teste_positivo_recente).