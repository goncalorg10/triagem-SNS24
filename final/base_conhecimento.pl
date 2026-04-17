% ============================================================
% BASE DE CONHECIMENTO - Triagem SNS24
% Todas as regras de producao do sistema
% Cada regra le-se: "o encaminhamento e X se existirem estes factos"
% ============================================================

:- discontiguous encaminhamento/1.

% ------------------------------------------------------------
% PRE-TRIAGEM - Emergencias absolutas (Compromisso ABC)
% ------------------------------------------------------------

encaminhamento(inem) :- sintoma(inconsciente).
encaminhamento(inem) :- sintoma(dificuldade_respiratoria_grave).
encaminhamento(inem) :- sintoma(hemorragia_grave).

% ------------------------------------------------------------
% SINTOMAS DE ENTRADA - Sem nenhum => fora do algoritmo
% So verifica se ainda nao entrou no algoritmo
% ------------------------------------------------------------

encaminhamento(transferencia_sns24) :-
    \+ sintoma(entrou_algoritmo).

% ------------------------------------------------------------
% Q1 - COVID nos ultimos 180 dias
% ------------------------------------------------------------

encaminhamento(transferencia_sns24) :-
    sintoma(covid_180_dias).

% ------------------------------------------------------------
% BLOCO DA FEBRE (Q2 a Q7)
% ------------------------------------------------------------

% Q2: Febre muito alta
encaminhamento(adr_su) :-
    sintoma(febre_muito_alta).

% Q4: Febre grave (mais de 48h ou nao melhora)
encaminhamento(adr_su) :-
    sintoma(febre),
    sintoma(febre_grave).

% Q5: Convulsao febril anterior
encaminhamento(adr_su) :-
    sintoma(febre),
    sintoma(convulsao_febril).

% Q7: Sinais de meningite
encaminhamento(adr_su) :-
    sintoma(febre),
    sintoma(sinais_meningite).

% Q6: Desidratacao
encaminhamento(adr_csp) :-
    sintoma(febre),
    sintoma(desidratacao).

% ------------------------------------------------------------
% BLOCO RESPIRATORIO (Q8 a Q10)
% ------------------------------------------------------------

% Q8: Falta de ar / dispneia
encaminhamento(adr_su) :-
    sintoma(dispneia).

% Q9: Obstrucao da via aerea
encaminhamento(inem) :-
    sintoma(obstrucao_via_aerea).

% Q10: Respiracao ruidosa ou pieira
encaminhamento(adr_su) :-
    sintoma(respiracao_ruidosa).

% ------------------------------------------------------------
% BLOCO DA TOSSE (Q11 a Q12)
% ------------------------------------------------------------

% Q12: Tosse com expectoracao ou sintomas associados
encaminhamento(adr_csp) :-
    sintoma(tosse_nova),
    sintoma(expectoracao).

% ------------------------------------------------------------
% BLOCO OUTROS SINTOMAS (Q13 a Q15)
% ------------------------------------------------------------

% Q14: Outros sintomas COM condicao de risco
encaminhamento(adr_su) :-
    sintoma(outros_sintomas),
    sintoma(condicao_risco).

% Q14: Outros sintomas SEM condicao de risco
encaminhamento(adr_csp) :-
    sintoma(outros_sintomas),
    \+ sintoma(condicao_risco).

% Q15: Condicao de risco sem outros sintomas
encaminhamento(adr_csp) :-
    sintoma(condicao_risco).

% ------------------------------------------------------------
% BLOCO DO OLFATO (Q16 a Q17)
% ------------------------------------------------------------

% Q17: Perda de olfato COM causa conhecida => transferencia
encaminhamento(transferencia_sns24) :-
    sintoma(perda_olfato),
    sintoma(causa_conhecida_olfato).

% ------------------------------------------------------------
% BLOCO DO PALADAR (Q20 a Q21)
% ------------------------------------------------------------

% Q21: Perda de paladar COM causa conhecida => transferencia
encaminhamento(transferencia_sns24) :-
    sintoma(perda_paladar),
    sintoma(causa_conhecida_paladar).

% ------------------------------------------------------------
% BLOCO SOCIAL (Q22)
% So dispara quando veio do bloco do olfato/paladar sem causa conhecida
% ou quando passou por todos os outros blocos sem resultado
% ------------------------------------------------------------

% Tem condicoes em casa => autocuidado
encaminhamento(autocuidado) :-
    sintoma(passou_bloco_social),
    sintoma(condicoes_casa).

% Nao tem condicoes em casa => centro de saude
encaminhamento(adr_csp) :-
    sintoma(passou_bloco_social),
    \+ sintoma(condicoes_casa).

% ------------------------------------------------------------
% BLOCO TESTE COVID (Q24)
% So dispara quando veio do olfato/paladar sem causa conhecida
% ------------------------------------------------------------

% Teste positivo recente => autocuidado sem pedido de teste
encaminhamento(autocuidado_sem_teste) :-
    sintoma(passou_bloco_covid),
    sintoma(teste_positivo_recente).

% Sem teste positivo => autocuidado com seguimento
encaminhamento(autocuidado_seguimento) :-
    sintoma(passou_bloco_covid),
    \+ sintoma(teste_positivo_recente).

% ------------------------------------------------------------
% AUXILIAR
% ------------------------------------------------------------

tem_sintoma_entrada :-
    sintoma(tosse) ; sintoma(febre) ; sintoma(falta_de_ar) ;
    sintoma(alteracao_olfato) ; sintoma(alteracao_paladar).