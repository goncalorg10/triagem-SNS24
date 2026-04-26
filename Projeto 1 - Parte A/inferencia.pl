% ============================================================
% SISTEMA DE INFERENCIA - Sistema de Triagem SNS24
% Projecto 1A - Tecnicas de Inteligencia Artificial
%
% Este ficheiro contem:
%   1. Motor de inferencia principal (regras manuais - Parte A)
%   2. Motor de inferencia ML (regras geradas - Parte B)
%   3. Sistema de explicacao (P1MAX)
%      - Dicionario de factos (texto legivel para o utilizador)
%      - Dicionario de regras (explica a regra aplicada)
%   4. Predicado de limpeza de sessao
%
% Carrega automaticamente:
%   base_conhecimento.pl - regras de producao manuais
%   base_dados.pl        - factos dinamicos e casos de teste
%   regras_geradas.pl    - regras geradas automaticamente (ML)
% ============================================================

:- consult('base_conhecimento.pl').
:- consult('base_dados.pl').
:- consult('regras_geradas.pl').
:- consult('certeza.pl').

% ============================================================
% INFERENCIA PRINCIPAL - Parte A (regras manuais)
%
% Percorre as regras da base de conhecimento e devolve
% o primeiro encaminhamento cujas condicoes sao satisfeitas.
% O ! (cut) garante que so devolve um resultado.
% ============================================================

inferir(Resultado) :-
    encaminhamento(Resultado), !.

inferir(sem_resultado).

% ============================================================
% INFERENCIA ML - Parte B (regras geradas por Decision Tree)
%
% Igual ao anterior mas usa as regras geradas automaticamente
% pelo algoritmo de aprendizagem automatica (sklearn).
% Usado para comparacao com as regras manuais.
% ============================================================

inferir_ml(Resultado) :-
    encaminhamento_ml(Resultado), !.

inferir_ml(sem_resultado).

% ============================================================
% INFERENCIA COM INCERTEZA - P1MAX
%
% Devolve o resultado E o grau de certeza associado.
% A certeza e definida no ficheiro certeza.pl com base
% no protocolo clinico SNS24.
%
% Uso: inferir_com_certeza(Resultado, Certeza)
%   Resultado - o encaminhamento determinado
%   Certeza   - valor entre 0.0 e 1.0
% ============================================================

inferir_com_certeza(Resultado, Certeza) :-
    encaminhamento(Resultado), !,
    calcular_certeza(Resultado, Certeza).

inferir_com_certeza(sem_resultado, 0.0).

% ============================================================
% EXPLICACAO - P1MAX (requisito opcional)
%
% Apos dar o resultado, o sistema pode explicar como chegou
% a essa conclusao, mostrando:
%   - Os factos clinicos recolhidos durante a triagem
%   - A regra que foi aplicada para determinar o resultado
%
% Chamado pela interface quando o utilizador pede explicacao.
% ============================================================

explicar(Resultado) :-
    nl,
    write('+------------------------------------------+'), nl,
    write('|         EXPLICACAO DO RESULTADO          |'), nl,
    write('+------------------------------------------+'), nl, nl,
    write('Factos recolhidos durante a triagem:'), nl,
    findall(S, sintoma(S), Sintomas),
    maplist(mostrar_facto, Sintomas),
    nl,
    mostrar_regra(Resultado), nl.

% ============================================================
% DICIONARIO DE FACTOS
%
% Associa cada facto interno a uma descricao em texto legivel.
% Os factos de controlo internos sao filtrados e nao mostrados.
% ============================================================

% Factos de controlo internos - criados pelo sistema para
% gerir o fluxo. Nao fazem sentido mostrar ao utilizador.
facto_interno(entrou_algoritmo).
facto_interno(passou_bloco_social).
facto_interno(passou_bloco_covid).
facto_interno(alteracao_olfato).
facto_interno(alteracao_paladar).

% Descricoes dos factos clinicos
descricao_facto(inconsciente,
    'O utente esta inconsciente ou nao responde').
descricao_facto(dificuldade_respiratoria_grave,
    'Tem dificuldade respiratoria grave').
descricao_facto(hemorragia_grave,
    'Tem hemorragia grave').
descricao_facto(tem_sintoma_entrada,
    'Confirmou ter pelo menos um sintoma de entrada no algoritmo').
descricao_facto(covid_180_dias,
    'Teve COVID-19 nos ultimos 180 dias').
descricao_facto(febre,
    'Tem febre acima de 38 graus').
descricao_facto(febre_muito_alta,
    'Tem febre muito alta (axilar >= 40C ou retal >= 41C)').
descricao_facto(febre_grave,
    'A febre dura mais de 48h ou nao melhora com medicacao').
descricao_facto(convulsao_febril,
    'Tem historico de convulsoes febreis').
descricao_facto(desidratacao,
    'Tem sinais de desidratacao').
descricao_facto(sinais_meningite,
    'Tem sinais de meningite (cefaleia, rigidez, fotofobia ou manchas)').
descricao_facto(dispneia,
    'Tem falta de ar ou dificuldade em respirar (dispneia)').
descricao_facto(obstrucao_via_aerea,
    'Sente a garganta a fechar ou a lingua inchada').
descricao_facto(respiracao_ruidosa,
    'Tem respiracao ruidosa, retracoes no peito ou pieira').
descricao_facto(tosse_nova,
    'Tem tosse nova, piorada ou persistente').
descricao_facto(expectoracao,
    'Tem expectoracao ou outros sintomas associados a tosse').
descricao_facto(outros_sintomas,
    'Tem outros sintomas (mialgias, dor abdominal, ardor ao urinar ou manchas)').
descricao_facto(condicao_risco,
    'Tem uma condicao de risco (gravidez, oncologia, imuno, dialise, etc.)').
descricao_facto(perda_olfato,
    'Tem perda subita de olfato').
descricao_facto(causa_conhecida_olfato,
    'A perda de olfato tem causa conhecida (quimio, cirurgia ou trauma)').
descricao_facto(perda_paladar,
    'Tem perda ou alteracao subita do paladar').
descricao_facto(causa_conhecida_paladar,
    'A perda de paladar tem causa conhecida (quimio, cirurgia ou trauma)').
descricao_facto(condicoes_casa,
    'Tem condicoes para ficar em casa (telefone e apoio disponivel)').
descricao_facto(teste_positivo_recente,
    'Testou positivo a COVID nos ultimos 10 dias').

% Mostra um facto se nao for interno
% Se tiver descricao usa-a, senao mostra o nome do facto
mostrar_facto(S) :-
    ( facto_interno(S) ->
        true
    ; descricao_facto(S, Desc) ->
        format('  - ~w~n', [Desc])
    ;
        format('  - ~w~n', [S])
    ).

% ============================================================
% DICIONARIO DE REGRAS
%
% Para cada resultado possivel, explica em texto legivel
% qual a regra clinica que foi aplicada.
% Verifica os factos em memoria para dar uma explicacao
% especifica ao caso em questao.
% ============================================================

mostrar_regra(inem) :-
    write('Regra aplicada:'), nl,
    write('  Emergencia absoluta detectada.'), nl,
    ( sintoma(inconsciente) ->
        write('  O utente esta inconsciente ou nao responde.')
    ; sintoma(dificuldade_respiratoria_grave) ->
        write('  Tem dificuldade respiratoria grave.')
    ; sintoma(hemorragia_grave) ->
        write('  Tem hemorragia grave.')
    ;
        write('  Obstrucao da via aerea detectada.')
    ), nl,
    write('  => Transferencia imediata para o INEM (112)'), nl.

mostrar_regra(transferencia_sns24) :-
    write('Regra aplicada:'), nl,
    ( sintoma(covid_180_dias) ->
        write('  O utente teve COVID-19 nos ultimos 180 dias.')
    ; sintoma(causa_conhecida_olfato) ->
        write('  A perda de olfato tem causa conhecida (nao relacionada com COVID).')
    ; sintoma(causa_conhecida_paladar) ->
        write('  A perda de paladar tem causa conhecida (nao relacionada com COVID).')
    ;
        write('  O utente nao tem sintomas de entrada no algoritmo.')
    ), nl,
    write('  => Transferencia para outro fluxo SNS24'), nl.

mostrar_regra(adr_su) :-
    write('Regra aplicada:'), nl,
    ( sintoma(febre_muito_alta) ->
        write('  Febre muito alta (>= 40C axilar ou >= 41C retal).')
    ; sintoma(febre_grave) ->
        write('  Febre ha mais de 48h ou que nao melhora com medicacao.')
    ; sintoma(convulsao_febril) ->
        write('  Febre com historico de convulsoes febreis.')
    ; sintoma(sinais_meningite) ->
        write('  Febre com sinais de meningite.')
    ; sintoma(dispneia) ->
        write('  Dificuldade respiratoria ou falta de ar.')
    ; sintoma(respiracao_ruidosa) ->
        write('  Respiracao ruidosa, retracoes ou pieira.')
    ; sintoma(condicao_risco) ->
        write('  Outros sintomas com condicao de risco grave.')
    ;
        write('  Sintomas de gravidade detectados.')
    ), nl,
    write('  => ADR-SU (Urgencia Hospitalar)'), nl.

mostrar_regra(adr_csp) :-
    write('Regra aplicada:'), nl,
    ( sintoma(desidratacao) ->
        write('  Febre com sinais de desidratacao.')
    ; sintoma(expectoracao) ->
        write('  Tosse com expectoracao ou sintomas associados.')
    ; sintoma(outros_sintomas) ->
        write('  Outros sintomas sem condicao de risco grave.')
    ; sintoma(condicao_risco) ->
        write('  Condicao de risco sem outros sintomas de urgencia.')
    ; sintoma(passou_bloco_social) ->
        write('  Sem condicoes para ficar em casa com seguranca.')
    ;
        write('  Sintomas que requerem observacao em cuidados de saude primarios.')
    ), nl,
    write('  => ADR-CSP (Centro de Saude)'), nl.

mostrar_regra(autocuidado) :-
    write('Regra aplicada:'), nl,
    write('  Tem condicoes para ficar em casa com seguranca'), nl,
    write('  (consegue usar o telefone e tem apoio disponivel).'), nl,
    write('  => Autocuidado com isolamento domiciliario'), nl.

mostrar_regra(autocuidado_sem_teste) :-
    write('Regra aplicada:'), nl,
    write('  Perda de olfato/paladar sem causa conhecida'), nl,
    write('  com teste positivo a COVID nos ultimos 10 dias.'), nl,
    write('  => Autocuidado sem pedido de novo teste'), nl.

mostrar_regra(autocuidado_seguimento) :-
    write('Regra aplicada:'), nl,
    write('  Perda de olfato/paladar sem causa conhecida'), nl,
    write('  e sem teste positivo recente confirmado.'), nl,
    write('  => Autocuidado com isolamento e seguimento em 24h'), nl.

mostrar_regra(sem_resultado) :-
    write('Nao foi possivel determinar uma regra aplicavel.'), nl.

% ============================================================
% LIMPAR SESSAO
%
% Remove todos os factos sintoma/1 da memoria antes de
% iniciar uma nova triagem. Chamado pelo predicado iniciar/0.
% ============================================================

limpar :-
    retractall(sintoma(_)).