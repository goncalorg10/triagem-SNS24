% ============================================================
% SISTEMA DE INFERENCIA - Triagem SNS24
% Motor que liga os factos as regras e devolve o resultado
% ============================================================

:- consult('base_conhecimento.pl').
:- consult('base_dados.pl').

% ------------------------------------------------------------
% INFERENCIA SIMPLES
% Percorre as regras da base de conhecimento e devolve
% o primeiro encaminhamento cujas condicoes estao satisfeitas
% ------------------------------------------------------------

inferir(Resultado) :-
    encaminhamento(Resultado), !.

inferir(sem_resultado).

% ------------------------------------------------------------
% INFERENCIA COM EXPLICACAO (P1MAX)
% Devolve o resultado E lista os factos que levaram a ele
% ------------------------------------------------------------

inferir_com_explicacao(Resultado, Explicacao) :-
    encaminhamento(Resultado), !,
    findall(S, sintoma(S), Sintomas),
    format(atom(Explicacao),
        'Resultado: ~w~nFactos utilizados: ~w',
        [Resultado, Sintomas]).

inferir_com_explicacao(sem_resultado, 'Nao foi possivel determinar encaminhamento.').

% ------------------------------------------------------------
% LIMPAR SESSAO
% Apaga todos os factos da triagem anterior
% ------------------------------------------------------------

limpar :-
    retractall(sintoma(_)).
