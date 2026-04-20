% ============================================================
% BASE DE DADOS - Triagem SNS24
% Declaracoes dinamicas e casos de teste
% ============================================================

% Factos criados em tempo real pela interface
:- dynamic sintoma/1.

% ------------------------------------------------------------
% CASOS DE TESTE
% Para testar: ?- testar(N).  ou  ?- testar_todos.
%
% Nota: entrou_algoritmo marca que passou a pre-triagem
% e tem pelo menos um sintoma de entrada.
% So incluimos os sintomas relevantes para o resultado,
% nao a tosse como sintoma de entrada generico.
% ------------------------------------------------------------

% Caso 1: Inconsciente => INEM
caso(1, [inconsciente], inem).

% Caso 2: Hemorragia grave => INEM
caso(2, [hemorragia_grave], inem).

% Caso 3: Sem sintomas de entrada => Transferencia
caso(3, [], transferencia_sns24).

% Caso 4: COVID 180 dias => Transferencia
caso(4, [entrou_algoritmo, covid_180_dias], transferencia_sns24).

% Caso 5: Febre muito alta => ADR-SU
caso(5, [entrou_algoritmo, febre_muito_alta], adr_su).

% Caso 6: Febre grave (>48h ou nao melhora) => ADR-SU
caso(6, [entrou_algoritmo, febre, febre_grave], adr_su).

% Caso 7: Febre com convulsao febril => ADR-SU
caso(7, [entrou_algoritmo, febre, convulsao_febril], adr_su).

% Caso 8: Febre com sinais de meningite => ADR-SU
caso(8, [entrou_algoritmo, febre, sinais_meningite], adr_su).

% Caso 9: Febre com desidratacao => ADR-CSP
caso(9, [entrou_algoritmo, febre, desidratacao], adr_csp).

% Caso 10: Dispneia => ADR-SU
caso(10, [entrou_algoritmo, dispneia], adr_su).

% Caso 11: Obstrucao da via aerea => INEM
caso(11, [entrou_algoritmo, obstrucao_via_aerea], inem).

% Caso 12: Respiracao ruidosa => ADR-SU
caso(12, [entrou_algoritmo, respiracao_ruidosa], adr_su).

% Caso 13: Tosse com expectoracao => ADR-CSP
caso(13, [entrou_algoritmo, tosse_nova, expectoracao], adr_csp).

% Caso 14: Outros sintomas com condicao de risco => ADR-SU
caso(14, [entrou_algoritmo, outros_sintomas, condicao_risco], adr_su).

% Caso 15: Outros sintomas sem condicao de risco => ADR-CSP
caso(15, [entrou_algoritmo, outros_sintomas], adr_csp).

% Caso 16: Condicao de risco sem outros sintomas => ADR-CSP
caso(16, [entrou_algoritmo, condicao_risco], adr_csp).

% Caso 17: Perda de olfato com causa conhecida => Transferencia
caso(17, [entrou_algoritmo, perda_olfato, causa_conhecida_olfato], transferencia_sns24).

% Caso 18: Perda de paladar com causa conhecida => Transferencia
caso(18, [entrou_algoritmo, perda_paladar, causa_conhecida_paladar], transferencia_sns24).

% Caso 19: Tem condicoes em casa => Autocuidado
caso(19, [entrou_algoritmo, passou_bloco_social, condicoes_casa], autocuidado).

% Caso 20: Sem condicoes em casa => ADR-CSP
caso(20, [entrou_algoritmo, passou_bloco_social], adr_csp).

% Caso 21: Teste positivo recente => Autocuidado sem pedido de teste
caso(21, [entrou_algoritmo, perda_olfato, passou_bloco_covid, teste_positivo_recente], autocuidado_sem_teste).

% Caso 22: Sem teste positivo => Autocuidado com seguimento
caso(22, [entrou_algoritmo, perda_olfato, passou_bloco_covid], autocuidado_seguimento).

% Caso 23: Dificuldade respiratoria grave => INEM (pre-triagem)
caso(23, [dificuldade_respiratoria_grave], inem).

% Caso 24: Febre leve sem agravantes => passa para respiratorio
caso(24, [entrou_algoritmo, febre, passou_bloco_social, condicoes_casa], autocuidado).

% Caso 25: Tosse nova sem expectoracao => passa para outros sintomas
caso(25, [entrou_algoritmo, tosse_nova, passou_bloco_social, condicoes_casa], autocuidado).

% Caso 26: Perda olfato sem causa conhecida => vai para teste COVID
caso(26, [entrou_algoritmo, perda_olfato, passou_bloco_covid], autocuidado_seguimento).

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

% ------------------------------------------------------------
% TESTE COM REGRAS GERADAS (Parte B)
% ------------------------------------------------------------

testar_ml(N) :-
    caso(N, Sintomas, Esperado),
    retractall(sintoma(_)),
    maplist([S]>>(assertz(sintoma(S))), Sintomas),
    ( encaminhamento_ml(Obtido) -> true ; Obtido = sem_resultado ),
    ( Obtido == Esperado ->
        format('Caso ~w: OK (~w)~n', [N, Obtido])
    ;
        format('Caso ~w: FALHOU - esperado ~w, obtido ~w~n',
               [N, Esperado, Obtido])
    ).

testar_todos_ml :-
    nl, write('=== Teste com regras geradas (ML) ==='), nl, nl,
    forall(caso(N, _, _), testar_ml(N)),
    nl, write('=== Testes ML concluidos ==='), nl.

% ------------------------------------------------------------
% COMPARACAO ENTRE REGRAS MANUAIS E GERADAS
% ------------------------------------------------------------

comparar(N) :-
    caso(N, Sintomas, Esperado),
    retractall(sintoma(_)),
    maplist([S]>>(assertz(sintoma(S))), Sintomas),
    ( encaminhamento(Manual)  -> true ; Manual = sem_resultado ),
    ( encaminhamento_ml(ML)   -> true ; ML     = sem_resultado ),
    ( Manual == ML ->
        format('Caso ~w: CONCORDAM (~w)~n', [N, Manual])
    ;
        format('Caso ~w: DIFEREM - manual=~w  ML=~w  esperado=~w~n',
               [N, Manual, ML, Esperado])
    ).

comparar_todos :-
    nl, write('=== Comparacao regras manuais vs ML ==='), nl, nl,
    forall(caso(N, _, _), comparar(N)),
    nl, write('=== Comparacao concluida ==='), nl.