% ============================================================
% BASE DE DADOS - Triagem SNS24
% Declaracoes dinamicas e casos de teste
% ============================================================

% Factos criados em tempo real pela interface
:- dynamic sintoma/1.

% ------------------------------------------------------------
% CASOS DE TESTE
% Para testar: ?- testar(N).  ou  ?- testar_todos.
% ------------------------------------------------------------

% Caso 1: Inconsciente => INEM
caso(1, [inconsciente], inem).

% Caso 2: Hemorragia grave => INEM
caso(2, [hemorragia_grave], inem).

% Caso 3: Sem sintomas de entrada => Transferencia
caso(3, [], transferencia_sns24).

% Caso 4: COVID 180 dias => Transferencia
caso(4, [tosse, covid_180_dias], transferencia_sns24).

% Caso 5: Febre muito alta => ADR-SU
caso(5, [febre, febre_muito_alta], adr_su).

% Caso 6: Febre grave (>48h) => ADR-SU
caso(6, [febre, febre_grave], adr_su).

% Caso 7: Febre com convulsao => ADR-SU
caso(7, [febre, convulsao_febril], adr_su).

% Caso 8: Febre com meningite => ADR-SU
caso(8, [febre, sinais_meningite], adr_su).

% Caso 9: Febre com desidratacao => ADR-CSP
caso(9, [febre, desidratacao], adr_csp).

% Caso 10: Dispneia => ADR-SU
caso(10, [falta_de_ar, dispneia], adr_su).

% Caso 11: Obstrucao via aerea => INEM
caso(11, [falta_de_ar, obstrucao_via_aerea], inem).

% Caso 12: Respiracao ruidosa => ADR-SU
caso(12, [tosse, respiracao_ruidosa], adr_su).

% Caso 13: Tosse com expectoracao => ADR-CSP
caso(13, [tosse, tosse_nova, expectoracao], adr_csp).

% Caso 14: Outros sintomas com risco => ADR-SU
caso(14, [tosse, outros_sintomas, condicao_risco], adr_su).

% Caso 15: Outros sintomas sem risco => ADR-CSP
caso(15, [tosse, outros_sintomas], adr_csp).

% Caso 16: Condicao de risco => ADR-CSP
caso(16, [febre, condicao_risco], adr_csp).

% Caso 17: Perda olfato com causa => Transferencia
caso(17, [alteracao_olfato, perda_olfato, causa_conhecida_olfato], transferencia_sns24).

% Caso 18: Perda paladar com causa => Transferencia
caso(18, [alteracao_paladar, perda_paladar, causa_conhecida_paladar], transferencia_sns24).

% Caso 19: Condicoes em casa => Autocuidado
caso(19, [tosse, passou_bloco_social, condicoes_casa], autocuidado).

% Caso 20: Sem condicoes em casa => ADR-CSP
caso(20, [tosse, passou_bloco_social], adr_csp).

% Caso 21: Teste positivo recente => Autocuidado sem teste
caso(21, [alteracao_olfato, perda_olfato, passou_bloco_covid, teste_positivo_recente], autocuidado_sem_teste).

% Caso 22: Sem teste positivo => Autocuidado com seguimento
caso(22, [alteracao_olfato, perda_olfato, passou_bloco_covid], autocuidado_seguimento).

% ------------------------------------------------------------
% PREDICADOS DE TESTE
% ------------------------------------------------------------

testar(N) :-
    caso(N, Sintomas, Esperado),
    retractall(sintoma(_)),
    maplist([S]>>(assertz(sintoma(S))), Sintomas),
    ( encaminhamento(Obtido) -> true ; Obtido = sem_resultado ),
    ( Obtido == Esperado ->
        format('Caso ~w: OK (~w)~n', [N, Obtido])
    ;
        format('Caso ~w: FALHOU - esperado ~w, obtido ~w~n',
               [N, Esperado, Obtido])
    ).

testar_todos :-
    nl, write('=== A testar todos os casos ==='), nl, nl,
    forall(caso(N, _, _), testar(N)),
    nl, write('=== Testes concluidos ==='), nl.
