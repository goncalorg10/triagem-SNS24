% ============================================================
% INTERFACE - Sistema de Triagem SNS24
% Projecto 1A - Tecnicas de Inteligencia Artificial
%
% Ponto de entrada do sistema. Responsavel por:
%   - Apresentar as perguntas ao utilizador
%   - Guardar as respostas como factos dinamicos
%   - Invocar o motor de inferencia para obter o resultado
%   - Mostrar o resultado e a explicacao (se pedida)
%
% Para iniciar: ?- iniciar.
% ============================================================

:- consult('inferencia.pl').

% ============================================================
% PONTO DE ENTRADA
% ============================================================

iniciar :-
    limpar,
    cabecalho,
    pre_triagem.

% Apresenta o cabecalho do sistema no terminal
cabecalho :-
    nl,
    write('+------------------------------------------+'), nl,
    write('|       SISTEMA DE TRIAGEM SNS24           |'), nl,
    write('|   Protocolo Altitude - Sintomaticos      |'), nl,
    write('+------------------------------------------+'), nl, nl,
    write('  Responda a cada pergunta com:'), nl,
    write('    sim.   para confirmar'), nl,
    write('    nao.   para negar'), nl, nl,
    write('------------------------------------------'), nl, nl.

% ============================================================
% PRE-TRIAGEM - Compromisso ABC
%
% Primeira etapa - verifica emergencias absolutas.
% Se qualquer resposta for sim, chama o INEM imediatamente
% sem fazer mais perguntas.
% ============================================================

pre_triagem :-
    write('[ PRE-TRIAGEM - Compromisso ABC ]'), nl, nl,
    pergunta(inconsciente,
        'O utente esta inconsciente ou nao responde?'),
    ( sintoma(inconsciente) -> dar_resultado ;
        pergunta(dificuldade_respiratoria_grave,
            'Tem dificuldade respiratoria grave?'),
        ( sintoma(dificuldade_respiratoria_grave) -> dar_resultado ;
            pergunta(hemorragia_grave,
                'Tem hemorragia grave?'),
            ( sintoma(hemorragia_grave) -> dar_resultado ;
                nl,
                write('  Pre-triagem concluida sem emergencia.'), nl, nl,
                sintomas_entrada
            )
        )
    ).

% ============================================================
% SINTOMAS DE ENTRADA
%
% Verifica se o utente tem pelo menos um sintoma que justifica
% entrar no algoritmo de triagem clinica.
% Se nao tiver nenhum, e transferido para outro fluxo SNS24.
% ============================================================

sintomas_entrada :-
    write('[ SINTOMAS DE ENTRADA ]'), nl, nl,
    write('  Tem pelo menos um dos seguintes sintomas?'), nl,
    write('    - Tosse'), nl,
    write('    - Febre'), nl,
    write('    - Falta de ar ou dispneia'), nl,
    write('    - Alteracao de olfato'), nl,
    write('    - Alteracao de paladar'), nl, nl,
    pergunta(tem_sintoma_entrada, ''),
    ( sintoma(tem_sintoma_entrada) ->
        algoritmo
    ;
        dar_resultado
    ).

% ============================================================
% ALGORITMO DE TRIAGEM
%
% Activado apos confirmar que o utente tem sintomas de entrada.
% Regista o facto entrou_algoritmo para controlo das regras.
% ============================================================

algoritmo :-
    assertz(sintoma(entrou_algoritmo)),
    nl,
    write('[ ALGORITMO DE TRIAGEM CLINICA ]'), nl, nl,
    questao_1.

% ============================================================
% Q1 - COVID-19 nos ultimos 180 dias
%
% Se o utente teve COVID nos ultimos 6 meses, este algoritmo
% nao se aplica - transfere para outro fluxo SNS24.
% ============================================================

questao_1 :-
    pergunta(covid_180_dias,
        'Q1: Teve COVID-19 nos ultimos 180 dias?'),
    ( sintoma(covid_180_dias) -> dar_resultado ; questao_2 ).

% ============================================================
% BLOCO DA FEBRE - Q2 a Q7
%
% Avalia a febre e os seus sintomas associados.
% Q2 verifica febre muito alta (emergencia imediata).
% Q3 verifica febre moderada e aprofunda se existir.
% Se nao houver febre, salta para o bloco respiratorio (Q8).
% ============================================================

questao_2 :-
    pergunta(febre_muito_alta,
        'Q2: A febre e muito alta? (axilar >= 40C ou retal >= 41C)'),
    ( sintoma(febre_muito_alta) ->
        % Garante que o facto febre fica registado para as regras
        assertz(sintoma(febre)),
        dar_resultado
    ;
        questao_3
    ).

questao_3 :-
    pergunta(febre,
        'Q3: Tem febre acima de 38C?'),
    ( sintoma(febre) ->
        questao_4   % tem febre => aprofunda no bloco da febre
    ;
        questao_8   % nao tem febre => vai directo para respiratorio
    ).

questao_4 :-
    pergunta(febre_grave,
        'Q4: A febre dura mais de 48h ou nao melhora com medicacao?'),
    ( sintoma(febre_grave) -> dar_resultado ; questao_5 ).

questao_5 :-
    pergunta(convulsao_febril,
        'Q5: Ja teve convulsao febril anteriormente?'),
    ( sintoma(convulsao_febril) -> dar_resultado ; questao_6 ).

questao_6 :-
    pergunta(desidratacao,
        'Q6: Tem sinais de desidratacao?'),
    write('     (urina escura, boca seca, olhos encovados, pouca urina)'), nl,
    ( sintoma(desidratacao) -> dar_resultado ; questao_7 ).

questao_7 :-
    pergunta(sinais_meningite,
        'Q7: Tem cefaleia intensa, rigidez do pescoco, fotofobia ou manchas na pele? (sinais meningite)'),
    ( sintoma(sinais_meningite) -> dar_resultado ; questao_8 ).

% ============================================================
% BLOCO RESPIRATORIO - Q8 a Q10
%
% Chegamos aqui de dois pontos:
%   - Q3 quando o utente nao tem febre
%   - Q7 quando a febre e leve e sem agravantes
% ============================================================

questao_8 :-
    nl, write('[ BLOCO RESPIRATORIO ]'), nl, nl,
    pergunta(dispneia,
        'Q8: Tem falta de ar ou dificuldade em respirar? (dispneia)'),
    ( sintoma(dispneia) -> dar_resultado ; questao_9 ).

questao_9 :-
    pergunta(obstrucao_via_aerea,
        'Q9: Sente a garganta a fechar ou a lingua inchada?'),
    ( sintoma(obstrucao_via_aerea) -> dar_resultado ; questao_10 ).

questao_10 :-
    pergunta(respiracao_ruidosa,
        'Q10: Tem respiracao ruidosa, retracoes no peito ou pieira?'),
    ( sintoma(respiracao_ruidosa) -> dar_resultado ; questao_11 ).

% ============================================================
% BLOCO DA TOSSE - Q11 a Q12
% ============================================================

questao_11 :-
    nl, write('[ BLOCO DA TOSSE ]'), nl, nl,
    pergunta(tosse_nova,
        'Q11: Tem tosse nova, piorada ou persistente?'),
    ( sintoma(tosse_nova) -> questao_12 ; questao_13 ).

questao_12 :-
    pergunta(expectoracao,
        'Q12: Tem expectoracao ou outros sintomas associados a tosse?'),
    ( sintoma(expectoracao) -> dar_resultado ; questao_13 ).

% ============================================================
% BLOCO OUTROS SINTOMAS - Q13 a Q15
%
% Verifica outros sintomas relevantes e condicoes de risco.
% Q14 e chamada quando ha outros sintomas - verifica risco.
% Q15 e chamada quando nao ha outros sintomas - verifica risco.
% ============================================================

questao_13 :-
    nl, write('[ OUTROS SINTOMAS ]'), nl, nl,
    write('Q13: Tem algum destes sintomas?'), nl,
    write('     (mialgias, dor abdominal, ardor ao urinar, manchas na pele)'), nl,
    pergunta(outros_sintomas, ''),
    ( sintoma(outros_sintomas) -> questao_14 ; questao_15 ).

% Q14: Tem outros sintomas - verifica se ha condicao de risco
% O resultado depende de ambos os factos (outros_sintomas + condicao_risco)
questao_14 :-
    write('Q14: Tem alguma condicao de risco?'), nl,
    write('     (gravidez, oncologia, imunodeficiencia, dialise,'), nl,
    write('      hemoptises, doenca cronica, menor de 1 ano)'), nl,
    pergunta(condicao_risco, ''),
    dar_resultado.

% Q15: Sem outros sintomas - verifica condicao de risco isolada
questao_15 :-
    write('Q15: Tem alguma condicao de risco?'), nl,
    write('     (gravidez, oncologia, imunodeficiencia, dialise,'), nl,
    write('      hemoptises, doenca cronica, menor de 1 ano)'), nl,
    pergunta(condicao_risco, ''),
    ( sintoma(condicao_risco) -> dar_resultado ; questao_16 ).

% ============================================================
% BLOCO DO OLFATO - Q16 a Q17
% ============================================================

questao_16 :-
    nl, write('[ OLFATO E PALADAR ]'), nl, nl,
    pergunta(perda_olfato,
        'Q16: Tem perda subita de olfato nos ultimos 7 dias?'),
    ( sintoma(perda_olfato) -> questao_17 ; questao_18 ).

% Q17: Verifica se a perda de olfato tem causa conhecida
% Se sim => transferencia SNS24 (nao relacionado com COVID)
% Se nao => vai para bloco teste COVID (Q21)
questao_17 :-
    pergunta(causa_conhecida_olfato,
        'Q17: A perda de olfato surgiu apos quimioterapia, cirurgia ou traumatismo?'),
    ( sintoma(causa_conhecida_olfato) -> dar_resultado ; questao_21 ).

% ============================================================
% BLOCO DO PALADAR - Q18 a Q19
% ============================================================

questao_18 :-
    pergunta(perda_paladar,
        'Q18: Tem perda ou alteracao subita do paladar nos ultimos 7 dias?'),
    ( sintoma(perda_paladar) -> questao_19 ; questao_20 ).

% Q19: Verifica se a perda de paladar tem causa conhecida
% Se sim => transferencia SNS24 (nao relacionado com COVID)
% Se nao => vai para bloco teste COVID (Q21)
questao_19 :-
    pergunta(causa_conhecida_paladar,
        'Q19: A perda de paladar surgiu apos quimioterapia, cirurgia ou traumatismo?'),
    ( sintoma(causa_conhecida_paladar) -> dar_resultado ; questao_21 ).

% ============================================================
% BLOCO SOCIAL - Q20
%
% Verifica se o utente tem condicoes para ficar em casa.
% Regista o facto passou_bloco_social para activar as regras
% corretas na base de conhecimento.
% ============================================================

questao_20 :-
    nl, write('[ CONDICOES SOCIAIS ]'), nl, nl,
    assertz(sintoma(passou_bloco_social)),
    write('Q20: Tem condicoes para ficar em casa com seguranca?'), nl,
    write('     (consegue usar o telefone e tem apoio de alguem)'), nl,
    pergunta(condicoes_casa, ''),
    dar_resultado.

% ============================================================
% BLOCO TESTE COVID - Q21
%
% Verifica se ha teste positivo recente confirmado por
% profissional de saude (PCR ou TRAg).
% Regista o facto passou_bloco_covid para activar as regras
% corretas na base de conhecimento.
% ============================================================

questao_21 :-
    nl, write('[ VERIFICACAO DE TESTE COVID ]'), nl, nl,
    assertz(sintoma(passou_bloco_covid)),
    pergunta(teste_positivo_recente,
        'Q21: Testou positivo a COVID nos ultimos 10 dias? (PCR ou TRAg profissional)'),
    dar_resultado.

% ============================================================
% PREDICADO PERGUNTA
%
% Apresenta a pergunta, le a resposta do utilizador e
% guarda o facto correspondente se a resposta for sim.
% Valida a entrada - so aceita sim ou nao.
% ============================================================

pergunta(Facto, Texto) :-
    ( Texto \= '' ->
        write(Texto), nl
    ;
        true
    ),
    write('  > '),
    read(Resposta),
    ( Resposta = sim ->
        assertz(sintoma(Facto))
    ; Resposta = nao ->
        true
    ;
        % Resposta invalida - pede novamente
        write('  Resposta invalida. Por favor responda com sim. ou nao.'), nl,
        pergunta(Facto, Texto)
    ).

% ============================================================
% DAR RESULTADO
%
% Invoca o motor de inferencia, apresenta o resultado
% e pergunta ao utilizador se quer ver a explicacao.
% ============================================================

dar_resultado :-
    nl,
    write('------------------------------------------'), nl,
    inferir_com_certeza(R, C),
    mostrar_resultado(R),
    mostrar_certeza(C),
    perguntar_explicacao(R).

% ============================================================
% MOSTRAR CERTEZA
%
% Apresenta o grau de certeza do resultado em percentagem.
% So mostra se o resultado for valido (nao sem_resultado).
% ============================================================

mostrar_certeza(0.0) :- !.
mostrar_certeza(C) :-
    Percentagem is round(C * 100),
    format('  Grau de certeza: ~w%~n', [Percentagem]),
    nl.

% Nao pergunta explicacao se nao ha resultado
perguntar_explicacao(sem_resultado) :- !.
perguntar_explicacao(R) :-
    write('  Deseja ver a explicacao do resultado?'), nl,
    write('  > '),
    read(Resp),
    ( Resp = sim ->
        explicar(R)
    ;
        nl
    ).

% ============================================================
% MOSTRAR RESULTADO
%
% Apresenta o resultado final de forma clara e formatada,
% com instrucoes especificas para cada encaminhamento.
% ============================================================

mostrar_resultado(inem) :-
    write('  RESULTADO: EMERGENCIA - Ligue 112 (INEM)'), nl,
    write('------------------------------------------'), nl, nl,
    write('  ACCAO IMEDIATA:'), nl,
    write('    1. Ligue imediatamente para o 112'), nl,
    write('    2. Recolha a morada e telefone do utente'), nl,
    write('    3. Nao desligue ate o INEM atender'), nl, nl.

mostrar_resultado(adr_su) :-
    write('  RESULTADO: ADR-SU - Urgencia Hospitalar'), nl,
    write('------------------------------------------'), nl, nl,
    write('  Dirija-se urgentemente ao servico de urgencia'), nl,
    write('  hospitalar mais proximo.'), nl, nl.

mostrar_resultado(adr_csp) :-
    write('  RESULTADO: ADR-CSP - Centro de Saude'), nl,
    write('------------------------------------------'), nl, nl,
    write('  Contacte o seu medico assistente ou'), nl,
    write('  dirija-se ao centro de saude.'), nl, nl.

mostrar_resultado(autocuidado) :-
    write('  RESULTADO: Autocuidado com isolamento'), nl,
    write('------------------------------------------'), nl, nl,
    write('  Pode ficar em casa em isolamento.'), nl,
    write('  Se os sintomas piorarem contacte:'), nl,
    write('    SNS24: 808 24 24 24'), nl, nl.

mostrar_resultado(autocuidado_sem_teste) :-
    write('  RESULTADO: Autocuidado sem pedido de teste'), nl,
    write('------------------------------------------'), nl, nl,
    write('  Pode ficar em casa em isolamento.'), nl,
    write('  Nao necessita de novo teste COVID neste momento.'), nl,
    write('  Se os sintomas piorarem contacte:'), nl,
    write('    SNS24: 808 24 24 24'), nl, nl.

mostrar_resultado(autocuidado_seguimento) :-
    write('  RESULTADO: Autocuidado com seguimento'), nl,
    write('------------------------------------------'), nl, nl,
    write('  Pode ficar em casa em isolamento.'), nl,
    write('  O SNS24 ira contacta-lo nas proximas 24 horas.'), nl,
    write('  Se os sintomas piorarem contacte:'), nl,
    write('    SNS24: 808 24 24 24'), nl, nl.

mostrar_resultado(transferencia_sns24) :-
    write('  RESULTADO: Transferencia SNS24'), nl,
    write('------------------------------------------'), nl, nl,
    write('  A sua situacao requer outro fluxo de atendimento.'), nl,
    write('  Sera transferido para um enfermeiro senior.'), nl, nl.

mostrar_resultado(sem_resultado) :-
    write('  RESULTADO: Nao determinado'), nl,
    write('------------------------------------------'), nl, nl,
    write('  Nao foi possivel determinar um encaminhamento.'), nl,
    write('  Contacte o SNS24: 808 24 24 24'), nl, nl.