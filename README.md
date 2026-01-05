# BussLog - Agente Inteligente de Orientação Vocacional

O **BussLog** é um sistema especialista desenvolvido para auxiliar estudantes na escolha de cursos superiores na **UNIKIVI**. Ele utiliza um motor de inferência baseado em **Lógica Fuzzy** e **Fatores de Certeza**.

## 🛠️ Tecnologias
- **Motor Lógico:** SWI-Prolog (Raciocínio sob Incerteza)
- **Interface:** HTML5, CSS3 e JavaScript
- **Arquitetura:** Agente Inteligente com Base de Conhecimento Distribuída

## 🧠 Como Funciona
O sistema analisa as notas (0-20) do utilizador e aplica pesos específicos para cada curso:
- Disciplinas nucleares têm maior peso (Fator de Certeza).
- O motor de inferência calcula a média ponderada e sugere o curso com maior afinidade.

## 🚀 Como Executar
1. Inicie o servidor Prolog: `consult('busslog.pl').` -> `servidor(8000).`
2. Abra o arquivo `index.html` no seu navegador.