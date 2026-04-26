% ============================================================
% CERTEZA - Sistema de Triagem SNS24
% Projecto 1A - Tecnicas de Inteligencia Artificial - P1MAX
%
% Este ficheiro implementa o sistema de incerteza seguindo
% o modelo do professor:
%
%   Para factos: facto(Proposicao:Certeza)
%   Para regras: se Condicao entao Resultado:Certeza
%
% A certeza final e calculada combinando:
%   - A certeza dos factos presentes (usando min para E)
%   - A certeza da regra aplicada
%   - certeza_final = certeza_factos * certeza_regra
%
% Os valores foram definidos com base no protocolo clinico
% SNS24 (Altitude), reflectindo a dificuldade de avaliar
% cada sintoma remotamente por telefone.
%
% Escala de certeza:
%   1.0  = certeza absoluta (visivel/mensuravel)
%   0.9+ = muito certo (facil de confirmar)
%   0.8+ = provavel (requer alguma interpretacao)
%   0.7+ = possivel (dificil de confirmar ao telefone)
% ============================================================

% ============================================================
% CERTEZA DOS FACTOS
%
% Reflecte a facilidade de confirmar cada sintoma ao telefone.
% Sintomas visiveis e mensuráveis tem certeza mais alta.
% Sintomas subjectivos ou dificeis de avaliar tem certeza menor.
% ============================================================

% --- Pre-triagem ---
% Factos criticos - faceis de confirmar
certeza_facto(inconsciente,                 1.0). % obvio
certeza_facto(dificuldade_respiratoria_grave, 0.95). % audivel ao telefone
certeza_facto(hemorragia_grave,             0.95). % descrito pelo utente

% --- Febre ---
certeza_facto(febre_muito_alta,             1.0).  % valor mensuravel
certeza_facto(febre,                        0.95). % valor mensuravel
certeza_facto(febre_grave,                  0.85). % requer interpretar duracao
certeza_facto(convulsao_febril,             0.90). % historico confirmavel
certeza_facto(desidratacao,                 0.80). % sinais subtis ao telefone
certeza_facto(sinais_meningite,             0.75). % dificil confirmar remotamente

% --- Respiratorio ---
certeza_facto(dispneia,                     0.90). % audivel ao telefone
certeza_facto(obstrucao_via_aerea,          0.95). % sintoma critico e obvio
certeza_facto(respiracao_ruidosa,           0.85). % audivel ao telefone

% --- Tosse ---
certeza_facto(tosse_nova,                   0.90). % facil de confirmar
certeza_facto(expectoracao,                 0.80). % requer interpretacao

% --- Outros sintomas ---
certeza_facto(outros_sintomas,              0.75). % muito inespecifico
certeza_facto(condicao_risco,               0.90). % historico confirmavel

% --- Olfato / Paladar ---
certeza_facto(perda_olfato,                 0.85). % subjectivo
certeza_facto(causa_conhecida_olfato,       0.90). % historico confirmavel
certeza_facto(perda_paladar,                0.85). % subjectivo
certeza_facto(causa_conhecida_paladar,      0.90). % historico confirmavel

% --- Social / COVID ---
certeza_facto(condicoes_casa,               0.95). % facil de confirmar
certeza_facto(teste_positivo_recente,       1.0).  % resultado de teste

% --- Factos de controlo (certeza maxima - criados pelo sistema) ---
certeza_facto(entrou_algoritmo,             1.0).
certeza_facto(passou_bloco_social,          1.0).
certeza_facto(passou_bloco_covid,           1.0).
certeza_facto(covid_180_dias,               1.0).

% ============================================================
% CERTEZA DAS REGRAS
%
% Reflecte a forca da associacao clinica entre os sintomas
% e o encaminhamento recomendado pelo protocolo SNS24.
% ============================================================

% --- Pre-triagem => INEM ---
certeza_regra(inem, inconsciente,                1.0).
certeza_regra(inem, dificuldade_respiratoria,    1.0).
certeza_regra(inem, hemorragia_grave,            1.0).
certeza_regra(inem, obstrucao_via_aerea,         1.0).

% --- Febre => ADR-SU ---
certeza_regra(adr_su, febre_muito_alta,          0.99).
certeza_regra(adr_su, febre_com_meningite,       0.98).
certeza_regra(adr_su, febre_com_convulsao,       0.97).
certeza_regra(adr_su, febre_grave,               0.95).

% --- Febre => ADR-CSP ---
certeza_regra(adr_csp, febre_com_desidratacao,   0.88).

% --- Respiratorio => ADR-SU ---
certeza_regra(adr_su, dispneia,                  0.97).
certeza_regra(adr_su, respiracao_ruidosa,        0.92).

% --- Tosse => ADR-CSP ---
certeza_regra(adr_csp, tosse_com_expectoracao,   0.82).

% --- Outros sintomas ---
certeza_regra(adr_su,  outros_com_risco,         0.90).
certeza_regra(adr_csp, outros_sem_risco,         0.83).
certeza_regra(adr_csp, condicao_risco_isolada,   0.85).

% --- Olfato / Paladar => Transferencia ---
certeza_regra(transferencia_sns24, olfato_causa_conhecida,  0.95).
certeza_regra(transferencia_sns24, paladar_causa_conhecida, 0.95).

% --- Social ---
certeza_regra(autocuidado, tem_condicoes_casa,   0.92).
certeza_regra(adr_csp, sem_condicoes_casa,       0.90).

% --- COVID ---
certeza_regra(autocuidado_sem_teste, teste_positivo, 0.95).
certeza_regra(autocuidado_seguimento, sem_teste,     0.88).

% --- Sem sintomas / COVID 180 dias ---
certeza_regra(transferencia_sns24, sem_sintomas, 1.0).
certeza_regra(transferencia_sns24, covid_180_dias, 1.0).

% ============================================================
% CALCULO DA CERTEZA FINAL
%
% Segue o modelo do professor:
%   P1 e P2 => min(certeza(P1), certeza(P2))
%   se P entao Q:C => certeza(Q) = certeza(P) * C
%
% calcular_certeza(+Resultado, -CertezaFinal)
% ============================================================

calcular_certeza(Resultado, CertezaFinal) :-
    obter_certeza_factos(Resultado, CertezaFactos),
    obter_certeza_regra(Resultado, CertezaRegra),
    CertezaFinal is CertezaFactos * CertezaRegra.

% ------------------------------------------------------------
% CERTEZA DOS FACTOS - usa min() para combinar condicoes com E
% Percorre os factos presentes em memoria e calcula o minimo
% ------------------------------------------------------------

obter_certeza_factos(inem, C) :-
    ( sintoma(inconsciente) ->
        certeza_facto(inconsciente, C)
    ; sintoma(dificuldade_respiratoria_grave) ->
        certeza_facto(dificuldade_respiratoria_grave, C)
    ; sintoma(hemorragia_grave) ->
        certeza_facto(hemorragia_grave, C)
    ; sintoma(obstrucao_via_aerea) ->
        certeza_facto(obstrucao_via_aerea, C)
    ; C = 1.0
    ).

obter_certeza_factos(adr_su, C) :-
    ( sintoma(febre_muito_alta) ->
        certeza_facto(febre_muito_alta, C)
    ; sintoma(febre), sintoma(sinais_meningite) ->
        certeza_facto(febre, C1),
        certeza_facto(sinais_meningite, C2),
        C is min(C1, C2)
    ; sintoma(febre), sintoma(convulsao_febril) ->
        certeza_facto(febre, C1),
        certeza_facto(convulsao_febril, C2),
        C is min(C1, C2)
    ; sintoma(febre), sintoma(febre_grave) ->
        certeza_facto(febre, C1),
        certeza_facto(febre_grave, C2),
        C is min(C1, C2)
    ; sintoma(dispneia) ->
        certeza_facto(dispneia, C)
    ; sintoma(respiracao_ruidosa) ->
        certeza_facto(respiracao_ruidosa, C)
    ; sintoma(outros_sintomas), sintoma(condicao_risco) ->
        certeza_facto(outros_sintomas, C1),
        certeza_facto(condicao_risco, C2),
        C is min(C1, C2)
    ; C = 0.85
    ).

obter_certeza_factos(adr_csp, C) :-
    ( sintoma(febre), sintoma(desidratacao) ->
        certeza_facto(febre, C1),
        certeza_facto(desidratacao, C2),
        C is min(C1, C2)
    ; sintoma(tosse_nova), sintoma(expectoracao) ->
        certeza_facto(tosse_nova, C1),
        certeza_facto(expectoracao, C2),
        C is min(C1, C2)
    ; sintoma(outros_sintomas) ->
        certeza_facto(outros_sintomas, C)
    ; sintoma(condicao_risco) ->
        certeza_facto(condicao_risco, C)
    ; sintoma(passou_bloco_social) ->
        certeza_facto(passou_bloco_social, C)
    ; C = 0.80
    ).

obter_certeza_factos(transferencia_sns24, C) :-
    ( \+ sintoma(entrou_algoritmo) ->
        C = 1.0
    ; sintoma(covid_180_dias) ->
        certeza_facto(covid_180_dias, C)
    ; sintoma(causa_conhecida_olfato) ->
        certeza_facto(causa_conhecida_olfato, C)
    ; sintoma(causa_conhecida_paladar) ->
        certeza_facto(causa_conhecida_paladar, C)
    ; C = 0.95
    ).

obter_certeza_factos(autocuidado, C) :-
    certeza_facto(condicoes_casa, C).

obter_certeza_factos(autocuidado_sem_teste, C) :-
    certeza_facto(teste_positivo_recente, C).

obter_certeza_factos(autocuidado_seguimento, C) :-
    certeza_facto(perda_olfato, C).

obter_certeza_factos(sem_resultado, 0.0).

% ------------------------------------------------------------
% CERTEZA DA REGRA - identifica qual regra foi aplicada
% ------------------------------------------------------------

obter_certeza_regra(inem, C) :-
    ( sintoma(inconsciente) ->
        certeza_regra(inem, inconsciente, C)
    ; sintoma(dificuldade_respiratoria_grave) ->
        certeza_regra(inem, dificuldade_respiratoria, C)
    ; sintoma(hemorragia_grave) ->
        certeza_regra(inem, hemorragia_grave, C)
    ; certeza_regra(inem, obstrucao_via_aerea, C)
    ).

obter_certeza_regra(adr_su, C) :-
    ( sintoma(febre_muito_alta) ->
        certeza_regra(adr_su, febre_muito_alta, C)
    ; sintoma(sinais_meningite) ->
        certeza_regra(adr_su, febre_com_meningite, C)
    ; sintoma(convulsao_febril) ->
        certeza_regra(adr_su, febre_com_convulsao, C)
    ; sintoma(febre_grave) ->
        certeza_regra(adr_su, febre_grave, C)
    ; sintoma(dispneia) ->
        certeza_regra(adr_su, dispneia, C)
    ; sintoma(respiracao_ruidosa) ->
        certeza_regra(adr_su, respiracao_ruidosa, C)
    ; certeza_regra(adr_su, outros_com_risco, C)
    ).

obter_certeza_regra(adr_csp, C) :-
    ( sintoma(desidratacao) ->
        certeza_regra(adr_csp, febre_com_desidratacao, C)
    ; sintoma(expectoracao) ->
        certeza_regra(adr_csp, tosse_com_expectoracao, C)
    ; sintoma(outros_sintomas), \+ sintoma(condicao_risco) ->
        certeza_regra(adr_csp, outros_sem_risco, C)
    ; sintoma(condicao_risco) ->
        certeza_regra(adr_csp, condicao_risco_isolada, C)
    ; certeza_regra(adr_csp, sem_condicoes_casa, C)
    ).

obter_certeza_regra(transferencia_sns24, C) :-
    ( \+ sintoma(entrou_algoritmo) ->
        certeza_regra(transferencia_sns24, sem_sintomas, C)
    ; sintoma(covid_180_dias) ->
        certeza_regra(transferencia_sns24, covid_180_dias, C)
    ; sintoma(causa_conhecida_olfato) ->
        certeza_regra(transferencia_sns24, olfato_causa_conhecida, C)
    ; certeza_regra(transferencia_sns24, paladar_causa_conhecida, C)
    ).

obter_certeza_regra(autocuidado, C) :-
    certeza_regra(autocuidado, tem_condicoes_casa, C).

obter_certeza_regra(autocuidado_sem_teste, C) :-
    certeza_regra(autocuidado_sem_teste, teste_positivo, C).

obter_certeza_regra(autocuidado_seguimento, C) :-
    certeza_regra(autocuidado_seguimento, sem_teste, C).

obter_certeza_regra(sem_resultado, 0.0).