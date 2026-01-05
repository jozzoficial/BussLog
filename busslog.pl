:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_parameters)).

% --- 1. CONFIGURAÇÃO DINÂMICA ---
:- dynamic nota_aluno/2.

% --- 2. BASE DE CONHECIMENTO (CURSOS E PESOS) ---
curso(instituto_politecnico, engenharia_informatica).
curso(instituto_politecnico, engenharia_hidraulica).
curso(instituto_politecnico, agronomia).
curso(instituto_politecnico, enfermagem).
curso(instituto_politecnico, analises_clinicas).
curso(faculdade_economia, economia).
curso(faculdade_economia, contabilidade).
curso(faculdade_economia, administracao_publica).
curso(faculdade_direito, direito).

% exige(Curso, Disciplina, Peso).
exige(engenharia_informatica, matematica, 1.0).
exige(engenharia_informatica, informatica, 0.9).
exige(engenharia_informatica, fisica, 0.7).
exige(engenharia_hidraulica, matematica, 0.9).
exige(engenharia_hidraulica, fisica, 0.9).
exige(engenharia_hidraulica, quimica, 0.7).
exige(agronomia, biologia, 1.0).
exige(agronomia, quimica, 0.8).
exige(agronomia, matematica, 0.6).
exige(enfermagem, biologia, 1.0).
exige(enfermagem, quimica, 0.8).
exige(enfermagem, portugues, 0.7).
exige(analises_clinicas, quimica, 1.0).
exige(analises_clinicas, biologia, 0.9).
exige(analises_clinicas, matematica, 0.5).
exige(economia, matematica, 1.0).
exige(economia, portugues, 0.8).
exige(contabilidade, matematica, 1.0).
exige(contabilidade, portugues, 0.7).
exige(administracao_publica, portugues, 1.0).
exige(administracao_publica, historia, 0.8).
exige(direito, portugues, 1.0).
exige(direito, historia, 0.9).
exige(direito, filosofia, 0.8).

% --- 3. MOTOR DE RACIOCÍNIO ---
calcular_compatibilidade(Curso, Porcentagem) :-
    findall(Ponto, (
        exige(Curso, Disc, Peso),
        (nota_aluno(Disc, Nota) -> true ; Nota = 0),
        Ponto is Nota * Peso
    ), ListaPontos),
    findall(Peso, exige(Curso, _, Peso), ListaPesos),
    sum_list(ListaPontos, SomaP),
    sum_list(ListaPesos, SomaPesos),
    (SomaPesos > 0 -> Media is SomaP / SomaPesos ; Media is 0),
    Porcentagem is (Media / 20) * 100.

% --- 4. SERVIDOR WEB (BACKEND) ---
servidor(Porta) :-
    http_server(http_dispatch, [port(Porta)]),
    format('~n--- Servidor UNIKIVI online em http://localhost:~w ---~n', [Porta]).

:- http_handler(root(api/recomendar), tratar_requisicao, []).

tratar_requisicao(Request) :-
    http_parameters(Request, [
        matematica(Mat, [float, default(0.0)]),
        portugues(Port, [float, default(0.0)]),
        informatica(Info, [float, default(0.0)]),
        fisica(Fis, [float, default(0.0)]),
        quimica(Qui, [float, default(0.0)]),
        biologia(Bio, [float, default(0.0)]),
        historia(Hist, [float, default(0.0)]),
        filosofia(Fil, [float, default(0.0)])
    ]),
    retractall(nota_aluno(_,_)),
    assert(nota_aluno(matematica, Mat)),
    assert(nota_aluno(portugues, Port)),
    assert(nota_aluno(informatica, Info)),
    assert(nota_aluno(fisica, Fis)),
    assert(nota_aluno(quimica, Qui)),
    assert(nota_aluno(biologia, Bio)),
    assert(nota_aluno(historia, Hist)),
    assert(nota_aluno(filosofia, Fil)),
    
    findall(P-C, (curso(_, C), calcular_compatibilidade(C, P)), Lista),
    keysort(Lista, ListaOrdenada),
    last(ListaOrdenada, MaiorNota-MelhorCurso),
    
    % Cabeçalho para evitar erro de CORS no navegador
    format('Access-Control-Allow-Origin: *~n'),
    reply_json_dict(_{curso: MelhorCurso, compatibilidade: MaiorNota}).