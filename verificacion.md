# Verificación funcional

Estado de los escenarios en este checkout: **pendiente**. No se ha ejecutado
una prueba de aceptación funcional y todavía no está integrada la lógica/UI de
la aplicación. Las pruebas que requieren dos dispositivos reales solo podrán
marcarse como cumplidas cuando se haya repetido el escenario y exista evidencia
capturada en `evidencias/`.

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
|---|---|---|---|---|
| Roles | Entrar con un rol. | Pendiente: ejecutar en la app integrada con cada rol disponible. | Pendiente | `evidencias/01_entrar_con_un_rol.png` (pendiente) |
| Roles | Salir del rol. | Pendiente: iniciar sesión, salir y comprobar que la sesión queda cerrada. | Pendiente | `evidencias/02_salir_del_rol.png` (pendiente) |
| Sensor | Lector del sensor. | Pendiente: comprobar aceleración en reposo cercana a 9,8 m/s² y fuente real. | Pendiente | `evidencias/03_lector_del_sensor.png` (pendiente) |
| Detector | Posible caída. | Pendiente: comprobar impacto aislado y caída libre seguida de impacto. | Pendiente | `evidencias/04_posible_caida.png` (pendiente) |
| Confirmación | El andinista está bien. | Pendiente: cancelar dentro de los 20 segundos y verificar registro de cancelación. | Pendiente | `evidencias/05_el_andinista_esta_bien.png` (pendiente) |
| Alerta | Sin respuesta. | Pendiente: dejar vencer los 20 segundos y verificar la generación de alerta. | Pendiente | `evidencias/06_sin_respuesta.png` (pendiente) |
| Seguimiento | Seguimiento. | Pendiente: verificar publicación cada 15 segundos y detención al salir. | Pendiente | `evidencias/07_seguimiento.png` (pendiente) |
| Permisos | Permiso denegado. | Pendiente: denegar ubicación y comprobar el estado/error mostrado. | Pendiente | `evidencias/08_permiso_denegado.png` (pendiente) |
| Clima | Consulta del clima. | Pendiente: obtener y mostrar una respuesta válida del servicio. | Pendiente | `evidencias/09_consulta_del_clima.png` (pendiente) |
| Clima | Falla de la API. | Pendiente: provocar un error de red/API y comprobar mensaje y reintento. | Pendiente | `evidencias/10_falla_de_la_api.png` (pendiente) |
| Mensajería | Mensajes en tiempo real. | Pendiente: requiere dos dispositivos reales; enviar y recibir en ambos y guardar capturas de ambos. | Pendiente: dos dispositivos reales | `evidencias/11_mensajes_en_tiempo_real_dispositivo_1.png` y `evidencias/11_mensajes_en_tiempo_real_dispositivo_2.png` (pendientes) |
| Historial | Historial y mensajes del sistema. | Pendiente: generar eventos/mensajes y comprobar su orden y contenido. | Pendiente | `evidencias/12_historial_y_mensajes_del_sistema.png` (pendiente) |

Una captura por sí sola no acredita una prueba automatizada. Anote en “Cómo lo
probé” el dispositivo/versión, pasos, datos relevantes y resultado observado
cuando cada escenario se ejecute.
