# Registro de integración · 16 de diciembre de 2026

Resumen de la ejecución en Windows con dos instancias de SessionViewModel, un cliente Supabase por sesión y el repositorio real. Se usó una fuente de posiciones controlada, el simulador de caída y un emulador Android como observador. Una tercera sesión de comprobación consultó el historial. Se empleó la clave pública del archivo local. Se conservaron los datos de prueba en el proyecto académico.

## Extracto de resultados de la ejecución conectada

Horas de Windows en Ecuador. El sondeo del cliente se realizó cada 50 ms. La hora de observación incluye latencia de red y de procesamiento. Las marcas de tiempo de las capturas usan el reloj de Android.

```text
16:26:11.179230 OK lectura inicial de las tres tablas
16:26:14.178428 OK posicion inicial recibida por Realtime
16:26:14.767384 OK chat de andinista a rescatista
16:26:15.325809 OK chat de rescatista a andinista
16:26:15.691449 OK cuenta de cancelacion
16:26:16.378052 OK cancelled con mensaje exacto sin aumentar contador ni activar alerta
16:26:18.742186 OK cuenta sin respuesta
16:26:28.483936 OK segunda posicion en Realtime
16:26:38.748241 OK fin de cuenta
Tiempo observado desde deteccion por sondeo cada 50 ms: 20004 ms
16:26:39.588279 OK confirmed con coordenadas actuales, contador +1 y mensaje de sistema
16:26:40.349450 OK historial y alerta persistentes en una nueva sesion
OK sin nuevas solicitudes de posicion durante 16 s tras salir
Errores de Role.andinista: ()
Errores de Role.rescatista: ()
Errores de Role.rescatista: ()
00:46 +1: All tests passed!
```

El diálogo de prueba lleva la referencia 374180. En la cuenta que venció, el segundo punto ya estaba disponible. La alerta recibida coincidió con ese punto en latitud y longitud. El mapa pasó de una a dos alertas confirmadas. La cancelación anterior mantuvo el contador en una.

En otra lectura de la tabla positions se observaron registros a las 21:24:21.659003 y 21:24:36.631911 UTC, separados por 14,973 s. La programación de 15 s se comprobó también con reloj controlado en la suite. El intervalo entre recepciones puede variar.

## Clima

La prueba adicional de WeatherService y WeatherCard verificó las coordenadas y los campos `temperature_2m` y `wind_speed_10m`. Tras tres respuestas HTTP 503 se mostró el error. Al pulsar Reintentar se procesó una cuarta respuesta HTTP 200. Resultado final de la prueba de widget, 1 aprobada. En el emulador se comprobó por separado un fallo de red y recuperación con Open-Meteo real.

Las pruebas adicionales se ejecutaron temporalmente fuera de la suite de Copilot. El análisis y los 15 casos del repositorio se registraron en [salida de Flutter](analisis_y_pruebas.txt) y [detalle por caso](pruebas_por_caso.txt).
