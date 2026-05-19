% --- HECHOS (Base de Conocimiento)
personaje('Elara', 5,100).
personaje('Kael', 3,80).
personaje('Rin', 7,120).
personaje('Rey', 9,120).
personaje('Lin',3,80).
personaje('Momo',7,120).

mision(m1,'Bosque de Sombras', 2, 50).
mision(m2,'Cueva del Dragón', 5, 120).
mision(m3,'Torre Arcana', 2, 200).

inventario('Elara', [espada,escudo,pocion]).
inventario('Kael', [arco,flechas]).
inventario('Rin', [varita,grimorio,pocion,amuleto]).
inventario('Rey' ,[varita,grimorio,pocion,amuleto,excalibur]).
inventario('Lin',[escudo,espada]).
inventario('Momo',[lanza,grimorio,escudo,pocion]).

requiere(m2,escudo).
requiere(m2,pocion).
requiere(m3,grimorio).
requiere(m3,pocion).

danio_arma(espada, 10).
danio_arma(escudo, 5).
danio_arma(varita, 7).
danio_arma(amuleto, 5).
danio_arma(excalibur, 15).
danio_arma(lanza, 10).
danio_arma(pocion,5).
danio_arma(grimorio,10).
danio_arma(arco,5).
danio_arma(flechas,7).









% ---REGLAS ARITMETICAS Y RECURSIVAS ---

% 1. Verificación de nivel (Operador relacional >=)
puede_aceptar(Personaje,ID_Mision) :-
    personaje(Personaje,Nivel,_),
    mision(ID_Mision,_,Dificultad,_),
    Nivel >= Dificultad.

% 2. Cálculo recursivo de XP acumulada (Patrón factorial de 2.1)
% Caso Base: 0 misiones = 0 XP
xp_acumulada(0,0).
% Paso recursivo: XP(N) = XP(N-1) + (30 * N)
xp_acumulada(N,Total):-
N>0,
N1 is N -1,                 % Instanciación obligatoria antes de recursión
xp_acumulada(N1,Prev),
Total is Prev + (30 * N).   % Precedencia: * antes de +

% 3. Verificación de inventario con member/2
tiene_requerido(Personaje,Objeto):-
    inventario(Personaje,Lista),
member(Objeto,Lista). % Función built-in (2.3)

% --- Reglas de Unificación y comparacion ---

% 1.Detectar personajes del mismo nivel exacto (vs unificación)
mismo_nivel(P1, P2) :-
    personaje(P1,N,_),
    personaje(P2,N,_),
    P1 \== P2.   % \==: falla solo si son el mismo átomo

% 2. Validar balance aritmético estricto
es_balanceado(Personaje):-
    personaje(Personaje,_,Vida),
    Vida =:= 100.       % =:= exige evaluación aritmética instanciada.

% 3. Ejemplo controlado de error
% ?- X =:= 100. -> Error
% ?- Y is 50*2, Y =:= 100.

% -- PROCESAMIENTO DE LISTAS Y NLP --

% 1. Fusionar inventarios de dos personajes usando append/3 (2.3)
fusionar_equipo(P1, P2, EquipoFusionado):-
    inventario(P1,L1),
    inventario(P2,L2),
    append(L1, L2, EquipoFusionado).

%2. Base de conjugación adaptación directa de  conjugar_Verbo en 2.3)

tiempo(presente).
tiempo(pasado).
tiempo(futuro).

persona(primera).
persona(segunda).
persona(tercera).

numero(singular).
numero(plural).

ser(presente,tercera, singular, "es").
ser(pasado, tercera, singular, "fue").
ser(futuro, tercera, singular, "será").
ser(presente, primera, singular, "soy").
ser(presente, tercera,plural,"son").
ser(presente, primera, plural, "somos").
ser(pasado,tercera,plural,"fueron").

% 3. Regla de inferencia con estructura condicional (2.31
conjugar_accion(Verbo,Tiempo,Persona,Numero,Conjugacion):-
tiempo(Tiempo),persona(Persona),numero(Numero),

(Verbo = "ser" ->
ser(Tiempo, Persona, Numero, R),
Conjugacion=R;
Conjugacion = Verbo

). % Si no es :ser", devuelve el infinitivo

% 4. Generación de reporte narrativo
generar_reporte(Personaje,MisionID,Mensaje) :-
    puede_aceptar(Personaje,MisionID),
    mision(MisionID,Nombre,_,XP),
conjugar_accion("ser",presente,tercera,singular,FormaVerbal),

atomic_list_concat([Personaje," ",FormaVerbal," capaz de completar ", Nombre, " por ", XP, " XP"], Mensaje).


generar_reporte_equipo(Equipo,MisionID,Mensaje):-
    equipo_puede_aceptar(Equipo,MisionID),
    mision(MisionID,Nombre,_,XP),
conjugar_accion("ser",presente,tercera,plural,FormaVerbal),
atomic_list_concat(Equipo, ', ', Nombres),
atomic_list_concat([Nombres," ",FormaVerbal," capaces de completar ", Nombre, " por ", XP, " XP"], Mensaje).

equipo_puede_aceptar([],_).
equipo_puede_aceptar([P1|P2],MisionID):-
    puede_aceptar(P1,MisionID),
    equipo_puede_aceptar(P2,MisionID).

enemigo('Goblin',10, 'facil').
enemigo('Golem', 20,'normal').
enemigo('Rey Demoniaco', 70, 'dificil').

ejecucion_ataque_individual(Personaje, Objeto, Enemigo, Resultado):-
    personaje(Personaje,_,_),
    inventario(Personaje,Inv),
    member(Objeto,Inv),
    enemigo(Enemigo,VidaEnemigo,_),
    danio_arma(Objeto, Danio),
    VidaFinal is VidaEnemigo - Danio,
    conjugar_accion("ser",pasado,tercera,singular,FormaVerbal),
    ( VidaFinal =< 0 ->
        atomic_list_concat([Personaje, " ", FormaVerbal, " capaz de derrotar a ", Enemigo, " inflingiendo ", Danio, " de danio."], Resultado)
    ;
        atomic_list_concat([Personaje, " no ", FormaVerbal, " capaz de derrotar a ", Enemigo, " inflingiendo ", Danio, " de danio. Vida restante: ", VidaFinal, ". ",Enemigo, " se burla."], Resultado)
    ).



inventario_grupo([], []).
inventario_grupo([Personaje|Cola], InventarioTotal) :-
    inventario(Personaje, InvPersonaje),
    inventario_grupo(Cola, InvResto),
    append(InvPersonaje, InvResto, InventarioTotal).


sumar_danio_armas([], 0).
sumar_danio_armas([Arma|Cola], DanioTotal) :-
    danio_arma(Arma, Danio),
    sumar_danio_armas(Cola, DanioResto),
    DanioTotal is Danio + DanioResto.


ejecucion_ataque_grupal(Equipo,Enemigo,Resultado):-
    inventario_grupo(Equipo, InventarioGrupal),
    sumar_danio_armas(InventarioGrupal,DanioTotal),
    enemigo(Enemigo,Vida,_),
    VidaFinal is Vida - DanioTotal,

conjugar_accion("ser", pasado, tercera, plural, FormaVerbal),
    atomic_list_concat(Equipo, ' y ', NombresEquipo),
        
    ( VidaFinal =< 0 ->
        atomic_list_concat([NombresEquipo, " ", FormaVerbal, " capaces de derrotar a ",Enemigo, " inflingiendo ", DanioTotal, " de danio total."], Resultado)
    ;
        atomic_list_concat([NombresEquipo, " no ", FormaVerbal, " capaces de derrotar a ",Enemigo, " inflingiendo ", DanioTotal, " de danio total. Vida enemiga restante: ", VidaFinal, ". ", Enemigo, " se burla."], Resultado)
    ).
    
    