# FocusCorner

Aplicacion de barra de menu para macOS pensada para trabajar por bloques de tiempo. Permite programar tareas por dia y horario, iniciar sesiones manuales y ver una cuenta regresiva flotante sobre todas las ventanas.

## Caracteristicas

- Icono `FC` en la barra de menu.
- Reloj flotante con cuenta regresiva.
- Overlay siempre visible sobre ventanas, Spaces y pantallas completas.
- Posicion del reloj ajustable arrastrando con el mouse.
- Tareas con nombre, color, duracion, hora de inicio y dias de repeticion.
- Inicio manual, pausa, reanudar y detener.
- Apertura automatica al iniciar sesion.
- Persistencia local con `UserDefaults`.
- Notificacion y sonido al finalizar una tarea.

## Uso

La app se maneja desde el item `FC` en la barra de menu. No aparece en el Dock porque esta pensada para correr en segundo plano.

Para instalarla en `/Applications` y abrirla:

```sh
sh scripts/install-app.sh
```

El instalador cierra cualquier instancia previa, reemplaza la app instalada y abre:

```sh
/Applications/FocusCorner.app
```

Dentro del menu de `FC`, activar `Abrir al iniciar sesion` para que macOS la abra automaticamente al prender la maquina.

## Desarrollo

Ejecutar desde SwiftPM:

```sh
swift run
```

Compilar:

```sh
swift build
```

Crear un bundle `.app` local:

```sh
sh scripts/build-app.sh
```

El bundle se genera en:

```sh
.build/FocusCorner.app
```

## Estado

La version actual es simple y funcional. Proximos pasos razonables:

- editor semanal mas comodo
- preferencias visuales para tamano/opacidad del overlay
- firma local o distribucion formal de la app
