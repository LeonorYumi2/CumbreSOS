# Verificación funcional

Las pruebas automatizadas indicadas abajo se ejecutaron con `flutter test` y
pasaron. Esto no sustituye la verificación manual de sensores, permisos,
servicios reales o interfaz en dispositivos. Los escenarios manuales quedan
pendientes hasta ejecutarlos y guardar evidencia real. La mensajería en tiempo
real queda pendiente hasta probarla en dos dispositivos reales.

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
|---|---|---|---|---|
| Roles | Entrar con un rol. | El test de widget comprueba que aparecen las dos acciones; navegación real aún no probada. | Pendiente de prueba manual | `evidencias/01_entrar_con_un_rol.png` (pendiente) |
| Roles | Salir del rol. | `flutter test test/viewmodels/session_view_model_test.dart`: inicia y cierra una sesión con repositorio falso. | Prueba automatizada pasa; salida en dispositivo pendiente | `evidencias/02_salir_del_rol.png` (pendiente) |
| Sensor | Lector del sensor. | `flutter test test/services/acceleration_test.dart`: magnitud de reposo de 9,8 m/s². | Prueba unitaria pasa; lectura de sensor físico pendiente | `evidencias/03_lector_del_sensor.png` (pendiente) |
| Detector | Posible caída. | `flutter test test/services/acceleration_test.dart`: impacto aislado no dispara y caída libre + impacto sí. | Pruebas unitarias pasan; prueba física pendiente | `evidencias/04_posible_caida.png` (pendiente) |
| Confirmación | El andinista está bien. | `flutter test test/viewmodels/session_view_model_test.dart`: confirma durante la cuenta y revisa evento/mensaje. | Prueba automatizada pasa; UX en dispositivo pendiente | `evidencias/05_el_andinista_esta_bien.png` (pendiente) |
| Alerta | Sin respuesta. | `flutter test test/viewmodels/session_view_model_test.dart`: avanza 20 segundos y comprueba evento/mensaje de alerta. | Prueba automatizada pasa; entrega real de alerta pendiente | `evidencias/06_sin_respuesta.png` (pendiente) |
| Seguimiento | Seguimiento. | `flutter test test/viewmodels/session_view_model_test.dart`: GPS falso, intervalo de 15 segundos y detención al cerrar. | Prueba automatizada pasa; GPS real pendiente | `evidencias/07_seguimiento.png` (pendiente) |
| Permisos | Permiso denegado. | `flutter test test/viewmodels/session_view_model_test.dart`: servicio GPS falso devuelve permiso denegado. | Error simulado pasa; permiso del SO pendiente | `evidencias/08_permiso_denegado.png` (pendiente) |
| Clima | Consulta del clima. | `flutter test test/services/weather_service_test.dart`: respuesta HTTP válida simulada y parseo. | Prueba con respuesta simulada pasa; API real pendiente | `evidencias/09_consulta_del_clima.png` (pendiente) |
| Clima | Falla de la API. | `flutter test test/services/weather_service_test.dart`: HTTP 503 seguido de reintento válido y respuesta inválida. | Pruebas automatizadas pasan; prueba de red real pendiente | `evidencias/10_falla_de_la_api.png` (pendiente) |
| Mensajería | Mensajes en tiempo real. | Pendiente: requiere dos dispositivos reales; enviar y recibir en ambos y guardar capturas de ambos. | Pendiente: dos dispositivos reales | `evidencias/11_mensajes_en_tiempo_real_dispositivo_1.png` y `evidencias/11_mensajes_en_tiempo_real_dispositivo_2.png` (pendientes) |
| Historial | Historial y mensajes del sistema. | `flutter test test/viewmodels/session_view_model_test.dart`: stream falso de eventos/mensajes y resoluciones con mensaje de sistema. | Prueba automatizada pasa; Supabase real pendiente | `evidencias/12_historial_y_mensajes_del_sistema.png` (pendiente) |

Una captura por sí sola no acredita una prueba automatizada. Anote en “Cómo lo
probé” el dispositivo/versión, pasos, datos relevantes y resultado observado
cuando cada escenario se ejecute.
