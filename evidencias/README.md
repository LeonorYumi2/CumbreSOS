# Evidencias reales de verificación

Guarde aquí solo capturas tomadas durante la ejecución real de la app. No use
mockups, capturas recreadas ni imágenes generadas. Mantenga en
[`../verificacion.md`](../verificacion.md) el resultado como **Pendiente** hasta
haber ejecutado el escenario y añadido su evidencia.

## Capturas esperadas

1. `01_entrar_con_un_rol.png` — selección/entrada con rol y estado visible.
2. `02_salir_del_rol.png` — salida y retorno a estado sin sesión.
3. `03_lector_del_sensor.png` — fuente real y lectura en reposo cercana a
   9,8 m/s².
4. `04_posible_caida.png` — escenario controlado de caída libre e impacto;
   conservar también evidencia de que un impacto aislado no alertó.
5. `05_el_andinista_esta_bien.png` — cuenta regresiva y confirmación/cancelación.
6. `06_sin_respuesta.png` — vencimiento de cuenta y alerta generada.
7. `07_seguimiento.png` — posiciones sucesivas y estado tras salir.
8. `08_permiso_denegado.png` — permiso rechazado y mensaje de la aplicación.
9. `09_consulta_del_clima.png` — consulta completada y resultado mostrado.
10. `10_falla_de_la_api.png` — error de servicio y acción de reintento.
11. `11_mensajes_en_tiempo_real_dispositivo_1.png` y
    `11_mensajes_en_tiempo_real_dispositivo_2.png` — conversación visible en
    ambos dispositivos reales, con hora aproximada coincidente.
12. `12_historial_y_mensajes_del_sistema.png` — historial ordenado y mensajes
    del sistema pertinentes.

Antes de guardar, oculte nombres, teléfonos, tokens, identificadores privados y
coordenadas exactas. No oculte elementos necesarios para entender el resultado.
Incluya en el registro de verificación fecha, versión de la app, modelo/OS del
dispositivo y pasos ejecutados. Para el escenario en dos dispositivos indique
ambos dispositivos; no lo marque como cumplido hasta disponer de las dos
capturas.
