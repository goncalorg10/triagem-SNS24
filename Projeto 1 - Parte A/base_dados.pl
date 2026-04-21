% ============================================================
% BASE DE DADOS - Sistema de Triagem SNS24
% Projecto 1A - Tecnicas de Inteligencia Artificial
%
% Contem:
%   1. Declaracao dinamica do predicado sintoma/1
%   2. Casos de teste para validacao do sistema
%   3. Predicados de teste para Parte A (regras manuais)
%   4. Predicados de teste para Parte B (regras geradas por ML)
%   5. Predicado de comparacao entre as duas abordagens
%
% Os factos sintoma/1 sao criados e destruidos em tempo real
% pela interface consoante as respostas do utente.
% ============================================================

% Declaracao dinamica - permite criar/remover factos em runtime
:- dynamic sintoma/1.

% ============================================================
% CASOS DE TESTE
%
% Formato: caso(N, ListaDeFachos, ResultadoEsperado)
%
% Factos de controlo usados nos casos:
%   entrou_algoritmo   - o utente passou a pre-triagem e
%                        tem pelo menos um sintoma de entrada
%   passou_bloco_social - chegou ao bloco de condicoes sociais
%   passou_bloco_covid  - chegou ao bloco de teste COVID
%
% So incluimos os factos clinicamente relevantes para o
% resultado - nao usamos sintomas de entrada genericos.
%
% Para testar: ?- testar(N).  ou  ?- testar_todos.
% ============================================================

% --- PRE-TRIAGEM ---
caso(1,  [inconsciente],                  inem).
caso(2,  [hemorragia_grave],              inem).
caso(3,  [dificuldade_respiratoria_grave], inem).

% --- SEM SINTOMAS DE ENTRADA ---
caso(4,  [], transferencia_sns24).

% --- Q1: COVID 180 DIAS ---
caso(5,  [entrou_algoritmo, covid_180_dias], transferencia_sns24).

% --- BLOCO FEBRE ---
caso(6,  [entrou_algoritmo, febre_muito_alta],        adr_su).
caso(7,  [entrou_algoritmo, febre, febre_grave],      adr_su).
caso(8,  [entrou_algoritmo, febre, convulsao_febril], adr_su).
caso(9,  [entrou_algoritmo, febre, sinais_meningite], adr_su).
caso(10, [entrou_algoritmo, febre, desidratacao],     adr_csp).

% Febre leve sem agravantes - passa por todos os blocos ate ao social
caso(11, [entrou_algoritmo, febre, passou_bloco_social, condicoes_casa], autocuidado).

% --- BLOCO RESPIRATORIO ---
caso(12, [entrou_algoritmo, dispneia],            adr_su).
caso(13, [entrou_algoritmo, obstrucao_via_aerea], inem).
caso(14, [entrou_algoritmo, respiracao_ruidosa],  adr_su).

% --- BLOCO TOSSE ---
caso(15, [entrou_algoritmo, tosse_nova, expectoracao], adr_csp).

% Tosse sem expectoracao - passa para outros sintomas e depois social
caso(16, [entrou_algoritmo, tosse_nova, passou_bloco_social, condicoes_casa], autocuidado).

% --- BLOCO OUTROS SINTOMAS ---
caso(17, [entrou_algoritmo, outros_sintomas, condicao_risco], adr_su).
caso(18, [entrou_algoritmo, outros_sintomas],                  adr_csp).
caso(19, [entrou_algoritmo, condicao_risco],                   adr_csp).

% --- BLOCO OLFATO ---
caso(20, [entrou_algoritmo, perda_olfato, causa_conhecida_olfato], transferencia_sns24).

% --- BLOCO PALADAR ---
caso(21, [entrou_algoritmo, perda_paladar, causa_conhecida_paladar], transferencia_sns24).

% --- BLOCO SOCIAL ---
caso(22, [entrou_algoritmo, passou_bloco_social, condicoes_casa], autocuidado).
caso(23, [entrou_algoritmo, passou_bloco_social],                  adr_csp).

% --- BLOCO TESTE COVID ---
caso(24, [entrou_algoritmo, perda_olfato, passou_bloco_covid, teste_positivo_recente], autocuidado_sem_teste).
caso(25, [entrou_algoritmo, perda_olfato, passou_bloco_covid], autocuidado_seguimento).

% ============================================================
% PREDICADOS DE TESTE - PARTE A (regras manuais)
%
% Carrega os factos de um caso, corre a inferencia manual
% e compara o resultado obtido com o esperado.
% ============================================================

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
    nl,
    write('=== A testar regras manuais (Parte A) ==='), nl, nl,
    forall(caso(N, _, _), testar(N)),
    nl,
    write('=== Testes concluidos ==='), nl.

% ============================================================
% PREDICADOS DE TESTE - PARTE B (regras geradas por ML)
%
% Igual ao anterior mas usa encaminhamento_ml/1 em vez de
% encaminhamento/1 - permite validar as regras geradas
% automaticamente pela Decision Tree.
% ============================================================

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
    nl,
    write('=== A testar regras geradas por ML (Parte B) ==='), nl, nl,
    forall(caso(N, _, _), testar_ml(N)),
    nl,
    write('=== Testes ML concluidos ==='), nl.

% ============================================================
% COMPARACAO ENTRE REGRAS MANUAIS E GERADAS
%
% Para cada caso, corre os dois sistemas de inferencia e
% compara os resultados. Util para analisar onde as regras
% geradas automaticamente divergem das manuais.
%
% Para usar: ?- comparar_todos.
% ============================================================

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
    nl,
    write('=== Comparacao: regras manuais vs regras ML ==='), nl, nl,
    forall(caso(N, _, _), comparar(N)),
    nl,
    write('=== Comparacao concluida ==='), nl.