% ============================================================
% INTERFACE - Triagem SNS24
% Faz as perguntas ao utilizador seguindo o fluxo definido,
% guarda as respostas como factos e invoca a inferencia
% ============================================================

:- consult('inferencia.pl').

% ------------------------------------------------------------
% PONTO DE ENTRADA
% Chamar: ?- iniciar.
% ------------------------------------------------------------

iniciar :-
    limpar,
    nl,
    write('============================================'), nl,
    write('        SISTEMA DE TRIAGEM SNS24            '), nl,
    write('============================================'), nl,
    write('  Responda sempre com:  sim.  ou  nao.      '), nl,
    write('============================================'), nl, nl,
    pre_triagem.


% ============================================================
% PRE-TRIAGEM - Compromisso ABC
% ============================================================

pre_triagem :-
    write('--- Pre-triagem ---'), nl, nl,
    pergunta(inconsciente, 'Esta inconsciente ou nao responde?'),
    ( sintoma(inconsciente) -> dar_resultado ;
        pergunta(dificuldade_respiratoria_grave, 'Tem dificuldade respiratoria grave?'),
        ( sintoma(dificuldade_respiratoria_grave) -> dar_resultado ;
            pergunta(hemorragia_grave, 'Tem hemorragia grave?'),
            ( sintoma(hemorragia_grave) -> dar_resultado ;
                nl, write('Pre-triagem OK.'), nl, nl,
                sintomas_entrada
            )
        )
    ).


% ============================================================
% SINTOMAS DE ENTRADA
% Basta um sim para entrar no algoritmo
% ============================================================

sintomas_entrada :-
    write('--- Sintomas de entrada ---'), nl, nl,
    pergunta(tosse, 'Tem tosse?'),
    ( sintoma(tosse) -> algoritmo ;
        pergunta(febre, 'Tem febre?'),
        ( sintoma(febre) -> algoritmo ;
            pergunta(falta_de_ar, 'Tem falta de ar ou dispneia?'),
            ( sintoma(falta_de_ar) -> algoritmo ;
                pergunta(alteracao_olfato, 'Tem alteracao de olfato?'),
                ( sintoma(alteracao_olfato) -> algoritmo ;
                    pergunta(alteracao_paladar, 'Tem alteracao de paladar?'),
                    ( sintoma(alteracao_paladar) -> algoritmo ;
                        dar_resultado
                    )
                )
            )
        )
    ).


% ============================================================
% ALGORITMO PRINCIPAL
% ============================================================

algoritmo :-
    nl,
    write('--- Algoritmo de triagem ---'), nl, nl,
    questao_1.


% ============================================================
% Q1 - COVID nos ultimos 180 dias?
% Sim => Transferencia SNS24
% Nao => Q2
% ============================================================

questao_1 :-
    pergunta(covid_180_dias, 'Q1: Teve COVID-19 nos ultimos 180 dias?'),
    ( sintoma(covid_180_dias) -> dar_resultado ; questao_2 ).


% ============================================================
% BLOCO DA FEBRE (Q2 a Q7)
% ============================================================

% Q2 - Febre muito alta?
% Sim => ADR-SU
% Nao => Q3
questao_2 :-
    pergunta(febre_muito_alta, 'Q2: Febre muito alta? (axilar >= 40C ou retal >= 41C)'),
    ( sintoma(febre_muito_alta) ->
        assertz(sintoma(febre)),
        dar_resultado
    ;
        questao_3
    ).

% Q3 - Tem febre acima de 38C?
% Sim => entra no bloco da febre (Q4)
% Nao => salta para bloco respiratorio (Q8)
questao_3 :-
    pergunta(febre, 'Q3: Tem febre acima de 38C?'),
    ( sintoma(febre) -> questao_4 ; questao_8 ).

% Q4 - Febre dura mais de 48h ou nao melhora com medicacao?
% Sim => ADR-SU
% Nao => Q5
questao_4 :-
    pergunta(febre_grave,
        'Q4: A febre dura mais de 48h ou nao melhora com medicacao?'),
    ( sintoma(febre_grave) -> dar_resultado ; questao_5 ).

% Q5 - Convulsao febril anterior?
% Sim => ADR-SU
% Nao => Q6
questao_5 :-
    pergunta(convulsao_febril, 'Q5: Ja teve convulsao febril anteriormente?'),
    ( sintoma(convulsao_febril) -> dar_resultado ; questao_6 ).

% Q6 - Sinais de desidratacao?
% Sim => ADR-CSP
% Nao => Q7
questao_6 :-
    pergunta(desidratacao,
        'Q6: Tem sinais de desidratacao? (urina escura, boca seca, olhos encovados)'),
    ( sintoma(desidratacao) -> dar_resultado ; questao_7 ).

% Q7 - Cefaleia, rigidez pescoco, fotofobia, manchas?
% Sim => ADR-SU (suspeita de meningite)
% Nao => Q8
questao_7 :-
    pergunta(sinais_meningite,
        'Q7: Tem cefaleia, rigidez do pescoco, fotofobia, sonolencia ou manchas?'),
    ( sintoma(sinais_meningite) -> dar_resultado ; questao_8 ).


% ============================================================
% BLOCO RESPIRATORIO (Q8 a Q10)
% Chegamos aqui vindo de Q3 (sem febre) ou de Q7 (febre leve)
% ============================================================

questao_8 :-
    nl, write('--- Bloco respiratorio ---'), nl, nl,
    pergunta(dispneia, 'Q8: Tem falta de ar ou dificuldade em respirar?'),
    ( sintoma(dispneia) -> dar_resultado ; questao_9 ).

% Q9 - Garganta a fechar ou lingua inchada?
% Sim => INEM (obstrucao da via aerea)
% Nao => Q10
questao_9 :-
    pergunta(obstrucao_via_aerea,
        'Q9: Sente a garganta a fechar ou a lingua inchada?'),
    ( sintoma(obstrucao_via_aerea) -> dar_resultado ; questao_10 ).

% Q10 - Respiracao ruidosa, retracoes ou pieira?
% Sim => ADR-SU
% Nao => Q11
questao_10 :-
    pergunta(respiracao_ruidosa,
        'Q10: Tem respiracao ruidosa, retracoes no peito ou pieira?'),
    ( sintoma(respiracao_ruidosa) -> dar_resultado ; questao_11 ).


% ============================================================
% BLOCO DA TOSSE (Q11 a Q12)
% ============================================================

% Q11 - Tosse nova, piorada ou persistente?
% Sim => Q12
% Nao => Q13
questao_11 :-
    nl, write('--- Bloco da tosse ---'), nl, nl,
    pergunta(tosse_nova,
        'Q11: Tem tosse nova, piorada ou persistente?'),
    ( sintoma(tosse_nova) -> questao_12 ; questao_13 ).

% Q12 - Expectoracao ou outros sintomas associados?
% Sim => ADR-CSP
% Nao => Q13
questao_12 :-
    pergunta(expectoracao,
        'Q12: Tem expectoracao (expetorar) ou outros sintomas associados?'),
    ( sintoma(expectoracao) -> dar_resultado ; questao_13 ).


% ============================================================
% BLOCO OUTROS SINTOMAS (Q13 a Q15)
% ============================================================

% Q13 - Outros sintomas: mialgias, dor abdominal, ardor ao urinar, manchas?
% Sim => Q14
% Nao => Q15
questao_13 :-
    nl, write('--- Outros sintomas ---'), nl, nl,
    write('Q13: Tem algum destes sintomas?'), nl,
    write('     (mialgias, dor abdominal, ardor ao urinar, manchas na pele)'), nl,
    pergunta(outros_sintomas, ''),
    ( sintoma(outros_sintomas) -> questao_14 ; questao_15 ).

% Q14 - Tem sinais de gravidade ou condicao de risco?
% Sim => ADR-SU
% Nao => ADR-CSP
questao_14 :-
    write('Q14: Tem sinais de gravidade ou condicao de risco?'), nl,
    write('     (gravidez, oncologia, imunodeficiencia, dialise, hemoptises,'),nl,
    write('      doenca cronica, menor de 1 ano)'), nl,
    pergunta(condicao_risco, ''),
    dar_resultado.
    % Independentemente da resposta, ja temos todos os factos para decidir


% Q15 - Condicao de risco sem outros sintomas?
% Sim => ADR-CSP
% Nao => Q16
questao_15 :-
    write('Q15: Tem alguma condicao de risco?'), nl,
    write('     (gravidez, oncologia, imunodeficiencia, dialise, hemoptises,'), nl,
    write('      doenca cronica, menor de 1 ano)'), nl,
    pergunta(condicao_risco, ''),
    ( sintoma(condicao_risco) -> dar_resultado ; questao_16 ).


% ============================================================
% BLOCO DO OLFATO (Q16 a Q17)
% ============================================================

% Q16 - Perda subita de olfato?
% Sim => Q17
% Nao => Q20
questao_16 :-
    nl, write('--- Olfato e paladar ---'), nl, nl,
    pergunta(perda_olfato, 'Q16: Tem perda subita de olfato?'),
    ( sintoma(perda_olfato) ->
        assertz(sintoma(alteracao_olfato)),
        questao_17
    ;
        questao_20
    ).

% Q17 - A perda de olfato pode ser explicada por quimio, cirurgia ou traumatismo?
% Sim => Transferencia SNS24
% Nao => Q24
questao_17 :-
    pergunta(causa_conhecida_olfato,
        'Q17: A perda de olfato foi apos quimioterapia, cirurgia ou traumatismo?'),
    ( sintoma(causa_conhecida_olfato) -> dar_resultado ; questao_24 ).


% ============================================================
% BLOCO DO PALADAR (Q20 a Q21)
% ============================================================

% Q20 - Perda ou alteracao subita do paladar?
% Sim => Q21
% Nao => Q22
questao_20 :-
    pergunta(perda_paladar, 'Q20: Tem perda ou alteracao subita do paladar?'),
    ( sintoma(perda_paladar) ->
        assertz(sintoma(alteracao_paladar)),
        questao_21
    ;
        questao_22
    ).

% Q21 - A perda de paladar pode ser explicada por quimio, cirurgia ou traumatismo?
% Sim => Transferencia SNS24
% Nao => Q24
questao_21 :-
    pergunta(causa_conhecida_paladar,
        'Q21: A perda de paladar foi apos quimioterapia, cirurgia ou traumatismo?'),
    ( sintoma(causa_conhecida_paladar) -> dar_resultado ; questao_24 ).


% ============================================================
% BLOCO SOCIAL (Q22)
% ============================================================

% Q22 - Tem condicoes para ficar em casa com seguranca?
% Sim => Autocuidado
% Nao => ADR-CSP
questao_22 :-
    nl, write('--- Condicoes sociais ---'), nl, nl,
    assertz(sintoma(passou_bloco_social)),
    write('Q22: Tem condicoes para ficar em casa com seguranca?'), nl,
    write('     (consegue usar o telefone e tem apoio de alguem)'), nl,
    pergunta(condicoes_casa, ''),
    dar_resultado.


% ============================================================
% BLOCO TESTE COVID (Q24)
% ============================================================

% Q24 - Testou positivo a COVID nos ultimos 10 dias?
% Sim => Autocuidado sem pedido de teste
% Nao => Autocuidado com seguimento
questao_24 :-
    nl, write('--- Teste COVID ---'), nl, nl,
    assertz(sintoma(passou_bloco_covid)),
    pergunta(teste_positivo_recente,
        'Q24: Testou positivo a COVID nos ultimos 10 dias? (PCR ou TRAg profissional)'),
    dar_resultado.


% ============================================================
% PREDICADO PERGUNTA
% Mostra o texto, le a resposta, guarda o facto se sim
% ============================================================

pergunta(Facto, Texto) :-
    ( Texto \= '' -> write(Texto), nl ; true ),
    write('  > (sim/nao): '),
    read(Resposta),
    ( Resposta = sim ->
        assertz(sintoma(Facto))
    ;
        true
    ).


% ============================================================
% DAR RESULTADO
% Chama o motor de inferencia e mostra o encaminhamento
% ============================================================

dar_resultado :-
    nl,
    inferir(R),
    mostrar_resultado(R).

mostrar_resultado(inem) :-
    write('============================================'), nl,
    write('  RESULTADO: EMERGENCIA - Ligue 112 (INEM)  '), nl,
    write('============================================'), nl,
    write('Recolha a morada e o telefone do utente.'), nl, nl.

mostrar_resultado(adr_su) :-
    write('============================================'), nl,
    write('  RESULTADO: ADR-SU - Urgencia Hospitalar   '), nl,
    write('============================================'), nl,
    write('Dirija-se urgentemente ao servico de urgencia.'), nl, nl.

mostrar_resultado(adr_csp) :-
    write('============================================'), nl,
    write('  RESULTADO: ADR-CSP - Centro de Saude      '), nl,
    write('============================================'), nl,
    write('Contacte o seu medico ou centro de saude.'), nl, nl.

mostrar_resultado(autocuidado) :-
    write('============================================'), nl,
    write('  RESULTADO: Autocuidado com isolamento      '), nl,
    write('============================================'), nl,
    write('Pode ficar em casa em isolamento.'), nl,
    write('Se piorar contacte o SNS24: 808 24 24 24'), nl, nl.

mostrar_resultado(autocuidado_sem_teste) :-
    write('============================================'), nl,
    write('  RESULTADO: Autocuidado sem pedido de teste '), nl,
    write('============================================'), nl,
    write('Pode ficar em casa. Nao necessita de teste.'), nl,
    write('Se piorar contacte o SNS24: 808 24 24 24'), nl, nl.

mostrar_resultado(autocuidado_seguimento) :-
    write('============================================'), nl,
    write('  RESULTADO: Autocuidado com seguimento      '), nl,
    write('============================================'), nl,
    write('Pode ficar em casa. O SNS24 fara seguimento.'), nl,
    write('Se piorar contacte o SNS24: 808 24 24 24'), nl, nl.

mostrar_resultado(transferencia_sns24) :-
    write('============================================'), nl,
    write('  RESULTADO: Transferencia SNS24             '), nl,
    write('============================================'), nl,
    write('Sera transferido para outro fluxo SNS24.'), nl, nl.

mostrar_resultado(sem_resultado) :-
    write('============================================'), nl,
    write('  RESULTADO: Nao determinado                 '), nl,
    write('============================================'), nl,
    write('Contacte o SNS24: 808 24 24 24'), nl, nl.
