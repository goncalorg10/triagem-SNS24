% ============================================================
% SISTEMA DE INFERENCIA - Triagem SNS24
% Motor que liga os factos as regras e devolve o resultado
% ============================================================

:- consult('base_conhecimento.pl').
:- consult('base_dados.pl').
:- consult('regras_geradas.pl').

% ------------------------------------------------------------
% INFERENCIA PRINCIPAL (usa regras manuais - Parte A)
% ------------------------------------------------------------

inferir(Resultado) :-
    encaminhamento(Resultado), !.

inferir(sem_resultado).

% ------------------------------------------------------------
% INFERENCIA COM REGRAS GERADAS (usa ML - Parte B)
% ------------------------------------------------------------

inferir_ml(Resultado) :-
    encaminhamento_ml(Resultado), !.

inferir_ml(sem_resultado).

% ------------------------------------------------------------
% LIMPAR SESSAO
% ------------------------------------------------------------

limpar :-
    retractall(sintoma(_)).