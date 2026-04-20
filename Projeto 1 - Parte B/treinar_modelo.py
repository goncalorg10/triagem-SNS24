import os
os.chdir(os.path.dirname(os.path.abspath(__file__)))

import pandas as pd
from sklearn.tree import DecisionTreeClassifier
from sklearn.model_selection import train_test_split
from sklearn.metrics import accuracy_score, classification_report
from sklearn import tree

# ------------------------------------------------------------
# 1. CARREGAR OS DADOS
# ------------------------------------------------------------

df = pd.read_csv('triagem_dados.csv')

# Separar features (sintomas) do resultado
X = df.drop('resultado', axis=1)
y = df['resultado']

colunas = list(X.columns)

print(f'Total de casos: {len(df)}')
print(f'Colunas (sintomas): {colunas}')
print(f'Classes (resultados): {list(y.unique())}')
print()

# ------------------------------------------------------------
# 2. DIVIDIR EM TREINO E TESTE (80% treino, 20% teste)
# ------------------------------------------------------------

X_treino, X_teste, y_treino, y_teste = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y
)

print(f'Casos de treino: {len(X_treino)}')
print(f'Casos de teste:  {len(X_teste)}')
print()

# ------------------------------------------------------------
# 3. TREINAR A DECISION TREE
# ------------------------------------------------------------

modelo = DecisionTreeClassifier(
    random_state=42,
    max_depth=10        # limita profundidade para regras mais simples
)

modelo.fit(X_treino, y_treino)

# ------------------------------------------------------------
# 4. AVALIAR O MODELO
# ------------------------------------------------------------

y_pred = modelo.predict(X_teste)
precisao = accuracy_score(y_teste, y_pred)

print(f'Precisao no conjunto de teste: {precisao * 100:.1f}%')
print()
print('Relatorio detalhado:')
print(classification_report(y_teste, y_pred))

# ------------------------------------------------------------
# 5. EXTRAIR REGRAS DA ARVORE E GERAR PROLOG
# ------------------------------------------------------------

# Obter a estrutura interna da arvore
arvore      = modelo.tree_
classes     = modelo.classes_

def gerar_regras_prolog(arvore, classes, colunas):
    """
    Percorre a arvore de decisao recursivamente
    e gera regras Prolog para cada folha (resultado final)
    """
    regras = []

    def percorrer(no, condicoes):
        # Se e uma folha (no terminal) => gera a regra
        if arvore.children_left[no] == -1:
            # Descobre qual a classe maioritaria neste no
            classe_idx = arvore.value[no][0].argmax()
            classe     = classes[classe_idx]

            # So gera regra se tiver condicoes (nao e a raiz)
            if condicoes:
                corpo = ',\n    '.join(condicoes)
                regra = (
                    f'encaminhamento_ml({classe}) :-\n'
                    f'    {corpo}.'
                )
                regras.append(regra)
        else:
            # No interno => ramifica em sim e nao
            coluna    = colunas[arvore.feature[no]]
            threshold = arvore.threshold[no]

            # Ramo SIM (valor > threshold, ou seja = 1)
            percorrer(
                arvore.children_right[no],
                condicoes + [f'sintoma({coluna})']
            )

            # Ramo NAO (valor <= threshold, ou seja = 0)
            percorrer(
                arvore.children_left[no],
                condicoes + [f'\\+ sintoma({coluna})']
            )

    percorrer(0, [])
    return regras

regras = gerar_regras_prolog(arvore, classes, colunas)

# ------------------------------------------------------------
# 6. GUARDAR O FICHEIRO PROLOG
# ------------------------------------------------------------

with open('regras_geradas.pl', 'w', encoding='utf-8') as f:
    f.write('% ============================================================\n')
    f.write('% REGRAS GERADAS AUTOMATICAMENTE - Parte B\n')
    f.write('% Geradas por Decision Tree (sklearn)\n')
    f.write(f'% Precisao no conjunto de teste: {precisao * 100:.1f}%\n')
    f.write(f'% Total de regras geradas: {len(regras)}\n')
    f.write('% ============================================================\n')
    f.write('\n')
    f.write(':- discontiguous encaminhamento_ml/1.\n')
    f.write('\n')

    for i, regra in enumerate(regras, 1):
        f.write(f'% Regra {i}\n')
        f.write(regra)
        f.write('\n\n')

print(f'Total de regras Prolog geradas: {len(regras)}')
print('Ficheiro guardado: regras_geradas.pl')
print()
print('Primeiras 3 regras:')
for r in regras[:3]:
    print(r)
    print()
    