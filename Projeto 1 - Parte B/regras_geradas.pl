% ============================================================
% REGRAS GERADAS AUTOMATICAMENTE - Parte B
% Projecto 1B - Tecnicas de Inteligencia Artificial
%
% Geradas por: Decision Tree (sklearn)
% Algoritmo:   DecisionTreeClassifier sem limite de profundidade
% Precisao:    100.0% no conjunto de teste
% Regras:      18 regras de producao geradas
%
% Predicado usado: encaminhamento_ml/1
% (distinto de encaminhamento/1 das regras manuais - Parte A)
% ============================================================

:- discontiguous encaminhamento_ml/1.

% Regra 1
encaminhamento_ml(autocuidado_sem_teste) :-
    sintoma(entrou_algoritmo),
    sintoma(passou_bloco_covid),
    sintoma(teste_positivo_recente).

% Regra 2
encaminhamento_ml(autocuidado_seguimento) :-
    sintoma(entrou_algoritmo),
    sintoma(passou_bloco_covid),
    \+ sintoma(teste_positivo_recente).

% Regra 3
encaminhamento_ml(autocuidado) :-
    sintoma(entrou_algoritmo),
    \+ sintoma(passou_bloco_covid),
    sintoma(condicoes_casa).

% Regra 4
encaminhamento_ml(inem) :-
    sintoma(entrou_algoritmo),
    \+ sintoma(passou_bloco_covid),
    \+ sintoma(condicoes_casa),
    sintoma(obstrucao_via_aerea).

% Regra 5
encaminhamento_ml(transferencia_sns24) :-
    sintoma(entrou_algoritmo),
    \+ sintoma(passou_bloco_covid),
    \+ sintoma(condicoes_casa),
    \+ sintoma(obstrucao_via_aerea),
    sintoma(covid_180_dias).

% Regra 6
encaminhamento_ml(transferencia_sns24) :-
    sintoma(entrou_algoritmo),
    \+ sintoma(passou_bloco_covid),
    \+ sintoma(condicoes_casa),
    \+ sintoma(obstrucao_via_aerea),
    \+ sintoma(covid_180_dias),
    sintoma(causa_conhecida_paladar).

% Regra 7
encaminhamento_ml(transferencia_sns24) :-
    sintoma(entrou_algoritmo),
    \+ sintoma(passou_bloco_covid),
    \+ sintoma(condicoes_casa),
    \+ sintoma(obstrucao_via_aerea),
    \+ sintoma(covid_180_dias),
    \+ sintoma(causa_conhecida_paladar),
    sintoma(causa_conhecida_olfato).

% Regra 8
encaminhamento_ml(adr_csp) :-
    sintoma(entrou_algoritmo),
    \+ sintoma(passou_bloco_covid),
    \+ sintoma(condicoes_casa),
    \+ sintoma(obstrucao_via_aerea),
    \+ sintoma(covid_180_dias),
    \+ sintoma(causa_conhecida_paladar),
    \+ sintoma(causa_conhecida_olfato),
    sintoma(passou_bloco_social).

% Regra 9
encaminhamento_ml(adr_csp) :-
    sintoma(entrou_algoritmo),
    \+ sintoma(passou_bloco_covid),
    \+ sintoma(condicoes_casa),
    \+ sintoma(obstrucao_via_aerea),
    \+ sintoma(covid_180_dias),
    \+ sintoma(causa_conhecida_paladar),
    \+ sintoma(causa_conhecida_olfato),
    \+ sintoma(passou_bloco_social),
    sintoma(desidratacao).

% Regra 10
encaminhamento_ml(adr_csp) :-
    sintoma(entrou_algoritmo),
    \+ sintoma(passou_bloco_covid),
    \+ sintoma(condicoes_casa),
    \+ sintoma(obstrucao_via_aerea),
    \+ sintoma(covid_180_dias),
    \+ sintoma(causa_conhecida_paladar),
    \+ sintoma(causa_conhecida_olfato),
    \+ sintoma(passou_bloco_social),
    \+ sintoma(desidratacao),
    sintoma(expectoracao).

% Regra 11
encaminhamento_ml(adr_su) :-
    sintoma(entrou_algoritmo),
    \+ sintoma(passou_bloco_covid),
    \+ sintoma(condicoes_casa),
    \+ sintoma(obstrucao_via_aerea),
    \+ sintoma(covid_180_dias),
    \+ sintoma(causa_conhecida_paladar),
    \+ sintoma(causa_conhecida_olfato),
    \+ sintoma(passou_bloco_social),
    \+ sintoma(desidratacao),
    \+ sintoma(expectoracao),
    sintoma(condicao_risco),
    sintoma(outros_sintomas).

% Regra 12
encaminhamento_ml(adr_csp) :-
    sintoma(entrou_algoritmo),
    \+ sintoma(passou_bloco_covid),
    \+ sintoma(condicoes_casa),
    \+ sintoma(obstrucao_via_aerea),
    \+ sintoma(covid_180_dias),
    \+ sintoma(causa_conhecida_paladar),
    \+ sintoma(causa_conhecida_olfato),
    \+ sintoma(passou_bloco_social),
    \+ sintoma(desidratacao),
    \+ sintoma(expectoracao),
    sintoma(condicao_risco),
    \+ sintoma(outros_sintomas).

% Regra 13
encaminhamento_ml(adr_csp) :-
    sintoma(entrou_algoritmo),
    \+ sintoma(passou_bloco_covid),
    \+ sintoma(condicoes_casa),
    \+ sintoma(obstrucao_via_aerea),
    \+ sintoma(covid_180_dias),
    \+ sintoma(causa_conhecida_paladar),
    \+ sintoma(causa_conhecida_olfato),
    \+ sintoma(passou_bloco_social),
    \+ sintoma(desidratacao),
    \+ sintoma(expectoracao),
    \+ sintoma(condicao_risco),
    sintoma(outros_sintomas).

% Regra 14
encaminhamento_ml(adr_su) :-
    sintoma(entrou_algoritmo),
    \+ sintoma(passou_bloco_covid),
    \+ sintoma(condicoes_casa),
    \+ sintoma(obstrucao_via_aerea),
    \+ sintoma(covid_180_dias),
    \+ sintoma(causa_conhecida_paladar),
    \+ sintoma(causa_conhecida_olfato),
    \+ sintoma(passou_bloco_social),
    \+ sintoma(desidratacao),
    \+ sintoma(expectoracao),
    \+ sintoma(condicao_risco),
    \+ sintoma(outros_sintomas).

% Regra 15
encaminhamento_ml(inem) :-
    \+ sintoma(entrou_algoritmo),
    sintoma(dificuldade_respiratoria_grave).

% Regra 16
encaminhamento_ml(inem) :-
    \+ sintoma(entrou_algoritmo),
    \+ sintoma(dificuldade_respiratoria_grave),
    sintoma(inconsciente).

% Regra 17
encaminhamento_ml(inem) :-
    \+ sintoma(entrou_algoritmo),
    \+ sintoma(dificuldade_respiratoria_grave),
    \+ sintoma(inconsciente),
    sintoma(hemorragia_grave).

% Regra 18
encaminhamento_ml(transferencia_sns24) :-
    \+ sintoma(entrou_algoritmo),
    \+ sintoma(dificuldade_respiratoria_grave),
    \+ sintoma(inconsciente),
    \+ sintoma(hemorragia_grave).

