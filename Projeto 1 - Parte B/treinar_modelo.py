import os
os.chdir(os.path.dirname(os.path.abspath(__file__)))

import pandas as pd
from sklearn.tree import DecisionTreeClassifier
from sklearn.model_selection import train_test_split
from sklearn.metrics import accuracy_score, classification_report

# ============================================================
# TREINO DO MODELO E GERACAO DE REGRAS PROLOG - Triagem SNS24
# Projecto 1B - Tecnicas de Inteligencia Artificial
#
# Este script implementa a aquisicao automatica de conhecimento
# atraves de aprendizagem automatica (machine learning).
#
# Processo:
#   1. Carrega a base de dados sintetizada (triagem_dados.csv)
#   2. Divide em conjunto de treino (80%) e teste (20%)
#   3. Treina uma Decision Tree (arvore de decisao)
#   4. Avalia a precisao do modelo
#   5. Extrai as regras da arvore e converte para Prolog
#   6. Guarda as regras no ficheiro regras_geradas.pl
#
# A Decision Tree foi escolhida porque:
#   - As suas regras sao directamente traduziveis para Prolog
#   - E interpretavel - podemos ver exactamente o que aprendeu
#   - Produz regras do tipo SE...ENTAO semelhantes as manuais
#
# Para executar: python treinar_modelo.py
# Ficheiro gerado: regras_geradas.pl
# ============================================================


# ============================================================
# 1. CARREGAR OS DADOS
# ============================================================

print('============================================================')
print('  TREINO DO MODELO - Decision Tree')
print('============================================================')
print()

df = pd.read_csv('triagem_dados.csv')

# Separar as features (sintomas) da variavel alvo (resultado)
X = df.drop('resultado', axis=1)
y = df['resultado']

colunas = list(X.columns)

print(f'  Total de casos carregados: {len(df)}')
print(f'  Total de features (sintomas): {len(colunas)}')
print(f'  Classes a prever: {sorted(y.unique())}')
print()


# ============================================================
# 2. DIVIDIR EM TREINO E TESTE
#
# Usamos 80% dos dados para treinar e 20% para testar.
# O parametro stratify=y garante que a proporcao de cada
# classe e mantida em ambos os conjuntos.
# ============================================================

X_treino, X_teste, y_treino, y_teste = train_test_split(
    X, y,
    test_size=0.2,      # 20% para teste
    random_state=42,    # garante reproducibilidade
    stratify=y          # proporcao igual de classes em treino e teste
)

print(f'  Casos de treino: {len(X_treino)} (80%)')
print(f'  Casos de teste:  {len(X_teste)} (20%)')
print()


# ============================================================
# 3. TREINAR A DECISION TREE
#
# Parametros escolhidos:
#   max_depth=None     - sem limite de profundidade, a arvore
#                        cresce ate separar todos os casos
#   min_samples_split=2 - divide um no se tiver >= 2 exemplos
#   min_samples_leaf=1  - uma folha pode ter apenas 1 exemplo
#
# Com estes parametros a arvore consegue aprender perfeitamente
# os dados de treino, gerando regras precisas.
# ============================================================

modelo = DecisionTreeClassifier(
    random_state=42,
    max_depth=None,         # sem limite de profundidade
    min_samples_split=2,    # divide sempre que possivel
    min_samples_leaf=1      # permite folhas com 1 exemplo
)

modelo.fit(X_treino, y_treino)
print('  Modelo treinado com sucesso.')
print()


# ============================================================
# 4. AVALIAR O MODELO
#
# Testamos o modelo nos 20% de dados que nao foram usados
# no treino para ver como generaliza para casos novos.
# ============================================================

y_pred   = modelo.predict(X_teste)
precisao = accuracy_score(y_teste, y_pred)

print(f'  Precisao no conjunto de teste: {precisao * 100:.1f}%')
print()
print('  Relatorio detalhado por classe:')
print(classification_report(y_teste, y_pred))


# ============================================================
# 5. EXTRAIR REGRAS DA ARVORE E CONVERTER PARA PROLOG
#
# A Decision Tree e uma arvore binaria onde cada no interno
# faz uma pergunta (sintoma presente ou nao?) e cada folha
# da o resultado final.
#
# Percorremos a arvore recursivamente, acumulando as condicoes
# de cada caminho raiz-folha, e convertemos cada caminho
# numa regra Prolog do tipo:
#
#   encaminhamento_ml(resultado) :-
#       sintoma(X),
#       \+ sintoma(Y),
#       sintoma(Z).
# ============================================================

arvore  = modelo.tree_
classes = modelo.classes_

def gerar_regras_prolog(arvore, classes, colunas):
    """
    Percorre a arvore de decisao recursivamente e gera uma
    regra Prolog para cada folha (caminho da raiz ate a folha).

    Parametros:
        arvore   - estrutura interna da Decision Tree
        classes  - lista de classes (resultados possiveis)
        colunas  - lista de nomes das features (sintomas)

    Retorna:
        Lista de strings com as regras Prolog geradas.
    """
    regras = []

    def percorrer(no, condicoes):
        """
        Percorre recursivamente a arvore a partir do no dado,
        acumulando as condicoes do caminho percorrido.

        arvore.children_left[no]  == -1 indica que e uma folha.
        arvore.feature[no]        indica qual a feature testada.
        arvore.children_right[no] e o filho quando feature = 1.
        arvore.children_left[no]  e o filho quando feature = 0.
        """
        if arvore.children_left[no] == -1:
            # No terminal (folha) - determina o resultado
            classe_idx = arvore.value[no][0].argmax()
            classe     = classes[classe_idx]

            # Gera a regra Prolog com todas as condicoes do caminho
            if condicoes:
                corpo = ',\n    '.join(condicoes)
                regra = (
                    f'encaminhamento_ml({classe}) :-\n'
                    f'    {corpo}.'
                )
                regras.append(regra)
        else:
            # No interno - testa uma feature e ramifica
            coluna = colunas[arvore.feature[no]]

            # Ramo direito: feature = 1 (sintoma presente)
            percorrer(
                arvore.children_right[no],
                condicoes + [f'sintoma({coluna})']
            )

            # Ramo esquerdo: feature = 0 (sintoma ausente)
            percorrer(
                arvore.children_left[no],
                condicoes + [f'\\+ sintoma({coluna})']
            )

    percorrer(0, [])
    return regras

regras = gerar_regras_prolog(arvore, classes, colunas)

print(f'  Total de regras Prolog geradas: {len(regras)}')
print()


# ============================================================
# 6. GUARDAR O FICHEIRO PROLOG
#
# As regras sao guardadas em regras_geradas.pl com o predicado
# encaminhamento_ml/1 para as distinguir das regras manuais
# (encaminhamento/1) da Parte A.
#
# Isto permite comparar directamente as duas abordagens:
#   - encaminhamento/1    => regras manuais (Parte A)
#   - encaminhamento_ml/1 => regras geradas por ML (Parte B)
# ============================================================

with open('regras_geradas.pl', 'w', encoding='utf-8') as f:
    f.write('% ============================================================\n')
    f.write('% REGRAS GERADAS AUTOMATICAMENTE - Parte B\n')
    f.write('% Projecto 1B - Tecnicas de Inteligencia Artificial\n')
    f.write('%\n')
    f.write('% Geradas por: Decision Tree (sklearn)\n')
    f.write('% Algoritmo:   DecisionTreeClassifier sem limite de profundidade\n')
    f.write(f'% Precisao:    {precisao * 100:.1f}% no conjunto de teste\n')
    f.write(f'% Regras:      {len(regras)} regras de producao geradas\n')
    f.write('%\n')
    f.write('% Predicado usado: encaminhamento_ml/1\n')
    f.write('% (distinto de encaminhamento/1 das regras manuais - Parte A)\n')
    f.write('% ============================================================\n')
    f.write('\n')
    f.write(':- discontiguous encaminhamento_ml/1.\n')
    f.write('\n')

    for i, regra in enumerate(regras, 1):
        f.write(f'% Regra {i}\n')
        f.write(regra)
        f.write('\n\n')

print('  Ficheiro guardado: regras_geradas.pl')
print()
print('  Primeiras 3 regras geradas:')
print()
for r in regras[:3]:
    print(r)
    print()
print('============================================================')