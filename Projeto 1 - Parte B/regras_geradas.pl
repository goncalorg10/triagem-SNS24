% ============================================================
% REGRAS GERADAS AUTOMATICAMENTE - Parte B
% Geradas por Decision Tree (sklearn)
% Precisao no conjunto de teste: 93.0%
% Total de regras geradas: 16
% ============================================================

:- discontiguous encaminhamento_ml/1.

% Regra 1
encaminhamento_ml(autocuidado_sem_teste) :-
    sintoma(perda_olfato),
    sintoma(teste_positivo_recente).

% Regra 2
encaminhamento_ml(transferencia_sns24) :-
    sintoma(perda_olfato),
    \+ sintoma(teste_positivo_recente),
    sintoma(causa_conhecida_olfato).

% Regra 3
encaminhamento_ml(autocuidado_seguimento) :-
    sintoma(perda_olfato),
    \+ sintoma(teste_positivo_recente),
    \+ sintoma(causa_conhecida_olfato).

% Regra 4
encaminhamento_ml(autocuidado) :-
    \+ sintoma(perda_olfato),
    sintoma(entrou_algoritmo),
    sintoma(condicoes_casa).

% Regra 5
encaminhamento_ml(inem) :-
    \+ sintoma(perda_olfato),
    sintoma(entrou_algoritmo),
    \+ sintoma(condicoes_casa),
    sintoma(obstrucao_via_aerea).

% Regra 6
encaminhamento_ml(transferencia_sns24) :-
    \+ sintoma(perda_olfato),
    sintoma(entrou_algoritmo),
    \+ sintoma(condicoes_casa),
    \+ sintoma(obstrucao_via_aerea),
    sintoma(covid_180_dias).

% Regra 7
encaminhamento_ml(transferencia_sns24) :-
    \+ sintoma(perda_olfato),
    sintoma(entrou_algoritmo),
    \+ sintoma(condicoes_casa),
    \+ sintoma(obstrucao_via_aerea),
    \+ sintoma(covid_180_dias),
    sintoma(causa_conhecida_paladar).

% Regra 8
encaminhamento_ml(adr_csp) :-
    \+ sintoma(perda_olfato),
    sintoma(entrou_algoritmo),
    \+ sintoma(condicoes_casa),
    \+ sintoma(obstrucao_via_aerea),
    \+ sintoma(covid_180_dias),
    \+ sintoma(causa_conhecida_paladar),
    sintoma(desidratacao).

% Regra 9
encaminhamento_ml(adr_su) :-
    \+ sintoma(perda_olfato),
    sintoma(entrou_algoritmo),
    \+ sintoma(condicoes_casa),
    \+ sintoma(obstrucao_via_aerea),
    \+ sintoma(covid_180_dias),
    \+ sintoma(causa_conhecida_paladar),
    \+ sintoma(desidratacao),
    sintoma(febre).

% Regra 10
encaminhamento_ml(adr_su) :-
    \+ sintoma(perda_olfato),
    sintoma(entrou_algoritmo),
    \+ sintoma(condicoes_casa),
    \+ sintoma(obstrucao_via_aerea),
    \+ sintoma(covid_180_dias),
    \+ sintoma(causa_conhecida_paladar),
    \+ sintoma(desidratacao),
    \+ sintoma(febre),
    sintoma(febre_muito_alta).

% Regra 11
encaminhamento_ml(adr_su) :-
    \+ sintoma(perda_olfato),
    sintoma(entrou_algoritmo),
    \+ sintoma(condicoes_casa),
    \+ sintoma(obstrucao_via_aerea),
    \+ sintoma(covid_180_dias),
    \+ sintoma(causa_conhecida_paladar),
    \+ sintoma(desidratacao),
    \+ sintoma(febre),
    \+ sintoma(febre_muito_alta),
    sintoma(dispneia).

% Regra 12
encaminhamento_ml(adr_csp) :-
    \+ sintoma(perda_olfato),
    sintoma(entrou_algoritmo),
    \+ sintoma(condicoes_casa),
    \+ sintoma(obstrucao_via_aerea),
    \+ sintoma(covid_180_dias),
    \+ sintoma(causa_conhecida_paladar),
    \+ sintoma(desidratacao),
    \+ sintoma(febre),
    \+ sintoma(febre_muito_alta),
    \+ sintoma(dispneia).

% Regra 13
encaminhamento_ml(inem) :-
    \+ sintoma(perda_olfato),
    \+ sintoma(entrou_algoritmo),
    sintoma(hemorragia_grave).

% Regra 14
encaminhamento_ml(inem) :-
    \+ sintoma(perda_olfato),
    \+ sintoma(entrou_algoritmo),
    \+ sintoma(hemorragia_grave),
    sintoma(dificuldade_respiratoria_grave).

% Regra 15
encaminhamento_ml(inem) :-
    \+ sintoma(perda_olfato),
    \+ sintoma(entrou_algoritmo),
    \+ sintoma(hemorragia_grave),
    \+ sintoma(dificuldade_respiratoria_grave),
    sintoma(inconsciente).

% Regra 16
encaminhamento_ml(transferencia_sns24) :-
    \+ sintoma(perda_olfato),
    \+ sintoma(entrou_algoritmo),
    \+ sintoma(hemorragia_grave),
    \+ sintoma(dificuldade_respiratoria_grave),
    \+ sintoma(inconsciente).

