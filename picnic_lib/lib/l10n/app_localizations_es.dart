// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get blue_check_title => 'Blue Check';

  @override
  String get blue_check_phone_status => 'Verificación del teléfono';

  @override
  String get blue_check_phone_complete => 'Verificado';

  @override
  String get blue_check_phone_incomplete => 'Sin verificar';

  @override
  String get blue_check_bonus_status => 'Bono por compra';

  @override
  String get blue_check_bonus_eligible => 'Cumple los requisitos';

  @override
  String get blue_check_bonus_ineligible => 'No cumple los requisitos';

  @override
  String get blue_check_bonus_setup_needed => 'Faltan datos del perfil';

  @override
  String get blue_check_start_verification => 'Verificar teléfono';

  @override
  String get blue_check_enter_profile => 'Completar el perfil';

  @override
  String get blue_check_verified => 'Teléfono verificado';

  @override
  String get blue_check_benefit_setup =>
      'Completa los datos del perfil para los beneficios. La insignia de verificación y la elegibilidad se evalúan por separado.';

  @override
  String get blue_check_privacy =>
      'Usamos tu número para enviar un SMS de verificación y prevenir abusos.';

  @override
  String get blue_check_region => 'País / región';

  @override
  String get blue_check_phone => 'Número de teléfono';

  @override
  String get blue_check_code => 'Código de verificación (4–10 dígitos)';

  @override
  String get blue_check_send => 'Enviar código';

  @override
  String get blue_check_confirm => 'Verificar código';

  @override
  String get blue_check_resend => 'Reenviar código';

  @override
  String get blue_check_restart => 'Reiniciar / cambiar número';

  @override
  String get blue_check_save => 'Guardar datos del perfil';

  @override
  String blue_check_expires(int seconds) {
    return 'El código vence en $seconds s';
  }

  @override
  String blue_check_wait(int seconds) {
    return 'Puedes reiniciar o reenviar en $seconds s';
  }

  @override
  String get blue_check_error_input => 'Revisa los datos e inténtalo de nuevo.';

  @override
  String get blue_check_error_region =>
      'Selecciona un país o región admitidos.';

  @override
  String get blue_check_error_network =>
      'No se pudo verificar la red. Revisa tu conexión y vuelve a intentarlo.';

  @override
  String get blue_check_error_disabled =>
      'La verificación no está disponible. Inténtalo más tarde.';

  @override
  String get blue_check_error_conflict =>
      'Esta solicitud entra en conflicto con otra anterior. Reinicia tras el tiempo de espera.';

  @override
  String get blue_check_error_pending =>
      'Se está procesando el SMS. Reintenta para comprobar la misma solicitud.';

  @override
  String get blue_check_error_expired =>
      'El código ha caducado. Reinicia para solicitar otro.';

  @override
  String get blue_check_error_code =>
      'El código es incorrecto. Revisa el SMS y vuelve a intentarlo.';

  @override
  String get blue_check_error_limited =>
      'Demasiados intentos. Espera antes de volver a intentarlo.';

  @override
  String get blue_check_error_phone_in_use =>
      'Este número ya está verificado. Usa otro número de teléfono.';

  @override
  String get blue_check_change_number => 'Verificar con otro número';

  @override
  String get blue_check_error_unavailable =>
      'No pudimos confirmar el resultado. Reintenta la misma solicitud o reinicia tras el tiempo de espera.';

  @override
  String get achieve => 'Logro';

  @override
  String get ads_available_time =>
      'Siguiente hora disponible para ver anuncios';

  @override
  String get anonymous => 'Anónimo';

  @override
  String get anonymous_mode => 'Modo anónimo';

  @override
  String get block_user_label => 'Bloquear a los usuarios';

  @override
  String get button_cancel => 'Cancelar';

  @override
  String get button_complete => 'Hecho';

  @override
  String get button_login => 'Iniciar sesión';

  @override
  String get button_ok => 'Confirmar';

  @override
  String get comments => 'Comentario';

  @override
  String get common_all => 'Todo';

  @override
  String get common_fail => 'Fallido';

  @override
  String get common_retry_label => 'Intentar otra vez';

  @override
  String get common_success => 'Éxito';

  @override
  String get common_text_no_data => 'No hay datos disponibles.';

  @override
  String get common_text_no_search_result =>
      'No se encontraron resultados de búsqueda.';

  @override
  String get common_text_search_error =>
      'Se produjo un error durante la búsqueda.';

  @override
  String get common_text_search_recent_label => 'Búsquedas recientes';

  @override
  String get common_text_search_result_label => 'Resultados de la búsqueda';

  @override
  String get goonghap_activities_title => 'Actividades sugeridas';

  @override
  String get goonghap_artist_no_birthdate =>
      'No se puede ver la compatibilidad porque no hay información de la fecha de nacimiento de este artista.';

  @override
  String get goonghap_agree_checkbox =>
      'Acepto almacenar mi información de género y cumpleaños en mi perfil.';

  @override
  String get goonghap_analyze_start => 'Iniciar análisis de Goong-Hap';

  @override
  String get goonghap_analyzing => 'Analizando Goong-Hap.';

  @override
  String get goonghap_analyzing_prepare => 'Preparante';

  @override
  String get goonghap_birthday => 'Fecha de nacimiento';

  @override
  String get goonghap_birthtime => 'Hora de nacimiento';

  @override
  String get goonghap_couple_style => 'Pareja estilos';

  @override
  String get goonghap_duplicate_data_title =>
      'Datos de Goong-Hap que ya existen';

  @override
  String get goonghap_gender => 'Género';

  @override
  String get goonghap_gender_female => 'Femenino';

  @override
  String get goonghap_gender_male => 'Masculino';

  @override
  String get goonghap_idol_style => 'Estilos de ídolo';

  @override
  String get goonghap_new => 'Ver nuevo Goong-hap';

  @override
  String get goonghap_page_title => 'Goong-Hap';

  @override
  String get goonghap_purchase_confirm_message =>
      'Use dulces de 100 estrellas para verificar los resultados de Goong-Hap.';

  @override
  String get goonghap_remain_star_candy => 'Candy Star Candy restante';

  @override
  String get goonghap_result_not_found => 'No es goong-hap 😔.';

  @override
  String get goonghap_share_hashtag => '#Picnic #피크닠 #아이돌궁합 #goonghap #피크닠궁합';

  @override
  String goonghap_share_message(String artistName) {
    return '¿Qué porcentaje es mi Goong-Hap de química brillante con $artistName? ¡Mi corazón está acelerando!';
  }

  @override
  String get goonghap_snackbar_error => 'Ocurrió un error.';

  @override
  String get goonghap_snackbar_need_gender => 'Seleccione un género.';

  @override
  String get goonghap_snackbar_start => 'Comenzar a analizar Goong-Hap.';

  @override
  String get goonghap_style_title => 'Estilos de Goong-Hap';

  @override
  String get goonghap_time_slot1 => 'Hora de la rata|(23:00-01:00)|🐀';

  @override
  String get goonghap_time_slot10 => 'Hora del gallo|(17:00-19:00)|🐔';

  @override
  String get goonghap_time_slot11 => 'Hora del perro|(19:00-21:00)|🐕';

  @override
  String get goonghap_time_slot12 => 'Hora del jabalí|(21:00-23:00)|🐖';

  @override
  String get goonghap_time_slot2 => 'Hora del buey|(01:00-03:00)|🐂';

  @override
  String get goonghap_time_slot3 => 'Hora del tigre|(03:00-05:00)|🐅';

  @override
  String get goonghap_time_slot4 => 'Hora del conejo|(05:00-07:00)|🐇';

  @override
  String get goonghap_time_slot5 => 'Hora del dragón|(07:00-09:00)|🐉';

  @override
  String get goonghap_time_slot6 => 'Hora de la serpiente|(09:00-11:00)|🐍';

  @override
  String get goonghap_time_slot7 => 'Hora del caballo|(11:00-13:00)|🐎';

  @override
  String get goonghap_time_slot8 => 'Hora de la oveja|(13:00-15:00)|🐑';

  @override
  String get goonghap_time_slot9 => 'Hora del mono|(15:00-17:00)|🐒';

  @override
  String get goonghap_tips_title => 'Consejos de Goong-Hap';

  @override
  String get goonghap_user_style => 'Estilos de usuario';

  @override
  String get goonghap_waiting_message => 'Por favor espere un momento.';

  @override
  String get goonghap_warning_exit =>
      'Si deja la pantalla, deberá hacer el análisis nuevamente.';

  @override
  String get dialog_button_cancel => 'Cancelar';

  @override
  String get dialog_button_ok => 'Confirmar';

  @override
  String get dialog_caution => '🚫 PRECAUCIÓN 🚫';

  @override
  String get dialog_content_ads_exhausted =>
      'Todos los anuncios se han agotado. Vuelva a intentarlo la próxima vez.';

  @override
  String get dialog_content_login_required => 'Iniciar sesión requerido';

  @override
  String get dialog_message_can_resignup =>
      '¿Cuándo puede reunirse si cancela su membresía ahora?';

  @override
  String get dialog_message_purchase_failed =>
      'Hubo un error con su compra, intente nuevamente más tarde.';

  @override
  String get dialog_message_purchase_success =>
      'Su compra se ha completado con éxito.';

  @override
  String get dialog_title_ads_exhausted => 'Agotado todos los anuncios';

  @override
  String get dialog_title_vote_fail => 'Votación fallida';

  @override
  String get dialog_will_delete_star_candy =>
      'Dulces estrella para ser eliminados';

  @override
  String get dialog_withdraw_message =>
      'Si cancela su membresía, la información de su caramelo y su cuenta en Picnic se eliminará de inmediato, y su información y datos existentes no se restaurarán cuando se reúna.';

  @override
  String get dialog_withdraw_title => '¿Estás seguro de que quieres irte?';

  @override
  String get error_action_failed =>
      'Se produjo un error al realizar la operación.';

  @override
  String get error_content_parse =>
      'Se produjo un error al analizar el contenido.';

  @override
  String get error_invalid_data => 'Datos no válidos.';

  @override
  String get error_network_connection => 'Verifique su conexión de red.';

  @override
  String get error_request_timeout => 'La solicitud agotó el tiempo de espera.';

  @override
  String get error_title => 'Errores';

  @override
  String get error_unknown => 'Ocurrió un error desconocido.';

  @override
  String get faq_category_all => 'Todo';

  @override
  String get fortune_advice => 'Consejo';

  @override
  String get fortune_button_title => 'Fortuna de mi artista';

  @override
  String get fortune_career => 'Fortunas de negocios';

  @override
  String get fortune_health => 'Fortuna de salud';

  @override
  String get fortune_honor => 'Honor';

  @override
  String get fortune_lack_of_star_candy_message =>
      'Los dulces estrella de recompensa no se pueden usar aquí. 😥';

  @override
  String get fortune_lack_of_star_candy_title =>
      'No tienes suficientes dulces estrella. Mudarse a la pantalla de la tienda.';

  @override
  String get fortune_lucky_color => 'Colores de suerte';

  @override
  String get fortune_lucky_days => 'Días de la suerte de la semana';

  @override
  String get fortune_lucky_keyword => 'Palabras clave de la suerte';

  @override
  String get fortune_lucky_number => 'Números de suerte';

  @override
  String get fortune_money => 'Fortuna que cuenta';

  @override
  String get fortune_month1 => 'Fortuna para enero';

  @override
  String get fortune_month10 => 'Fortuna para octubre';

  @override
  String get fortune_month11 => 'Fortuna para noviembre';

  @override
  String get fortune_month12 => 'Fortuna para diciembre';

  @override
  String get fortune_month2 => 'Fortuna para febrero';

  @override
  String get fortune_month3 => 'Fortuna para marzo';

  @override
  String get fortune_month4 => 'Fortuna para abril';

  @override
  String get fortune_month5 => 'Fortuna para mayo';

  @override
  String get fortune_month6 => 'Fortuna para junio';

  @override
  String get fortune_month7 => 'Fortuna para julio';

  @override
  String get fortune_month8 => 'Fortuna para agosto';

  @override
  String get fortune_month9 => 'Fortuna para septiembre';

  @override
  String get fortune_monthly => 'Fortuna mensual';

  @override
  String get fortune_relationship => 'Interpersonal';

  @override
  String get fortune_total_title => 'Fortuna integral';

  @override
  String get fortune_with_me => 'Goong-hap conmigo';

  @override
  String get hint_library_add => 'Nombre del álbum';

  @override
  String get hint_nickname_input => 'Por favor ingrese un apodo.';

  @override
  String get image_save_success => 'La imagen ha sido guardada.';

  @override
  String get label_ads_exceeded =>
      'Has superado la cantidad de veces que puede ver anuncios para este botón.';

  @override
  String get label_ads_get_star_candy => 'Obtener Candy Star de los anuncios';

  @override
  String get label_ads_get_cotton_candy =>
      'Obtén Algodón de Azúcar de los anuncios';

  @override
  String free_charge_ads_reward(String reward) {
    return '+Algodón de Azúcar $reward obtenido';
  }

  @override
  String label_ads_limits(int hourly, int daily) {
    return '$hourly por hora, $daily por día';
  }

  @override
  String label_ads_limit_reached_hourly(int used, int limit) {
    return 'Has alcanzado el límite por hora ($used/$limit)';
  }

  @override
  String label_ads_limit_reached_daily(int used, int limit) {
    return 'Has alcanzado el límite diario ($used/$limit)';
  }

  @override
  String get label_ads_load_fail =>
      'No se pudo cargar anuncio. Por favor intente de nuevo.';

  @override
  String get label_ads_temporarily_unavailable =>
      'Este anuncio no está disponible temporalmente. Por favor, intente otro anuncio.';

  @override
  String get label_ads_sdk_init_fail =>
      'La inicialización SDK falló. Por favor intente de nuevo.';

  @override
  String get label_ads_show_fail =>
      'No se pudo mostrar AD. Por favor intente de nuevo.';

  @override
  String get label_agreement_privacy =>
      'Consentimiento para la recopilación y uso de información personal';

  @override
  String get label_agreement_terms => 'Aceptar los términos de uso';

  @override
  String get label_album_add => 'Agregar un nuevo álbum';

  @override
  String get label_article_comment_empty => '¡Sea el primero en comentar!';

  @override
  String get label_asia_recommendation => 'Asia Pick';

  @override
  String get label_bonus => 'Bonificaciones';

  @override
  String get label_button_agreement => 'Aceptar';

  @override
  String get label_button_close => 'Cerca';

  @override
  String get label_button_recharge => 'Carga';

  @override
  String get label_button_view_policy => 'Ver Política';

  @override
  String get label_button_vote => 'Votar';

  @override
  String get label_celeb_gallery => 'Galería de artistas';

  @override
  String get label_celeb_recommend => 'Recomendaciones de artistas';

  @override
  String get label_checkbox_entire_use => 'Uso completo';

  @override
  String get label_draw_image => 'Oportunidad de ganar una imagen aleatoria';

  @override
  String get label_dropdown_oldest => 'Mayor';

  @override
  String get label_dropdown_recent => 'El más nuevo';

  @override
  String get label_global_recommendation => 'Selección global';

  @override
  String get label_hint_comment => 'Deja un comentario.';

  @override
  String get label_home_current_vote => 'Votación en curso';

  @override
  String get label_input_input => 'Aporte';

  @override
  String get label_korean_recommendation => 'Selección coreana';

  @override
  String get label_last_provider => 'Reciente';

  @override
  String get label_library_save => 'Guardar la biblioteca';

  @override
  String get label_library_tab_ai_photo => 'Fotos de ai';

  @override
  String get label_library_tab_library => 'Bibliotecas';

  @override
  String get label_library_tab_pic => 'Foto';

  @override
  String get label_loading_ads => 'AD de carga';

  @override
  String get label_mission_get_star_candy => 'Obtenga Star Candy de misiones';

  @override
  String get label_mission_get_bonus_star_candy =>
      'Obtén Caramelos de Estrella de Bonificación de las misiones';

  @override
  String free_charge_mission_reward(String reward) {
    return '+Caramelo de Estrella de Bonificación $reward obtenido';
  }

  @override
  String get label_mission_short => 'Misión';

  @override
  String get label_moveto_celeb_gallery => 'Ir a la galería de artistas';

  @override
  String get label_mypage_faq => 'Preguntas frecuentes';

  @override
  String get label_mypage_logout => 'Finalizar la sesión';

  @override
  String get label_mypage_my_artist => 'Mis artistas';

  @override
  String get label_mypage_no_artist => 'No hay artista';

  @override
  String get label_mypage_notice => 'Aviso';

  @override
  String get label_mypage_notifications => 'Bandeja de notificaciones';

  @override
  String get label_mypage_picnic_id => 'ID de picnic';

  @override
  String get label_mypage_privacy_policy => 'política de privacidad';

  @override
  String get label_mypage_setting => 'Configuración';

  @override
  String get label_mypage_should_login => 'Por favor inicie sesión';

  @override
  String get label_mypage_terms_of_use => 'Condiciones de uso';

  @override
  String get label_mypage_vote_history => 'Historia de votación de Starcandy';

  @override
  String get label_mypage_withdrawal => 'Retiro';

  @override
  String get label_no_celeb => '¡No tienes artistas marcados todavía!';

  @override
  String get label_pic_chart => 'Gráfico de fotos';

  @override
  String get label_pic_pic_save_gallery => 'Guardar en la galería';

  @override
  String get label_read_more_comment => 'Más comentarios';

  @override
  String get label_reply => 'Respondiendo a una respuesta';

  @override
  String get label_retry => 'Volver a intentar';

  @override
  String get label_setting_alarm => 'Notificaciones';

  @override
  String get label_setting_appinfo => 'Información de la aplicación';

  @override
  String get label_setting_current_version => 'Versión actual';

  @override
  String get label_setting_event_alarm => 'Notificaciones de eventos';

  @override
  String get label_setting_event_alarm_desc => 'Eventos y acontecimientos.';

  @override
  String get label_setting_language => 'Configuración de idiomas';

  @override
  String get label_setting_push_alarm => 'Notificaciones de empuje';

  @override
  String get label_setting_recent_version => 'Última versión';

  @override
  String get label_setting_recent_version_up_to_date => 'Última versión';

  @override
  String get label_setting_remove_cache => 'Eliminar la memoria de caché';

  @override
  String get label_setting_storage => 'Administrar almacenamiento';

  @override
  String get label_star_candy_pouch => 'Star Candy Pouch';

  @override
  String get label_tabbar_vote_active => 'En curso';

  @override
  String get label_tabbar_vote_end => 'Cerrado';

  @override
  String label_time_ago_day(int day) {
    return '$day hace días';
  }

  @override
  String label_time_ago_hour(int hour) {
    return '$hour Horas hace';
  }

  @override
  String get label_time_ago_right_now => 'Solo hace un momento';

  @override
  String get label_title_report => 'Hacer un informe';

  @override
  String get label_unlimited_rewards => 'Recompensas ilimitadas';

  @override
  String get label_vote_end => 'Cerrar la encuesta';

  @override
  String get label_vote_reward_list => 'Lista de recompensas';

  @override
  String get label_vote_screen_title => 'Votación';

  @override
  String get label_vote_upcoming => 'Hasta que comience la votación';

  @override
  String get label_watch_ads_short => 'Mirar';

  @override
  String get lable_my_celeb => 'Mis artistas';

  @override
  String get message_error_occurred => 'Ocurrió un error.';

  @override
  String get message_noitem_vote_active =>
      'Actualmente no hay encuestas activas.';

  @override
  String get message_noitem_vote_end =>
      'Actualmente no hay encuestas cerradas.';

  @override
  String get message_noitem_vote_upcoming =>
      'Actualmente no hay próximas encuestas.';

  @override
  String get message_pic_pic_save_fail => 'Guardar la imagen falló.';

  @override
  String get message_pic_pic_save_success => 'La imagen ha sido guardada.';

  @override
  String get message_store_products_load_failed =>
      'No se pudo cargar la lista de productos. Inténtalo de nuevo más tarde.';

  @override
  String get message_vote_is_ended => 'Encuesta cerrada';

  @override
  String get message_vote_is_upcoming => 'Esta es una próxima votación.';

  @override
  String get my_info => 'Mi información';

  @override
  String get mypage_setting => 'Configuración';

  @override
  String get nav_media => 'Medios de comunicación';

  @override
  String get nickname_validation_error =>
      '20 caracteres o menos, excluyendo caracteres especiales.';

  @override
  String get page_title_mypage => 'Mi página';

  @override
  String get page_title_post_write => 'Crear una publicación';

  @override
  String get page_title_vote_detail => 'Votar';

  @override
  String get popup_label_delete => 'Borrar';

  @override
  String get post_anonymous => 'Publicación anónima';

  @override
  String get post_board_already_exist => 'Un tablero que ya existe.';

  @override
  String get post_board_create_request_complete =>
      'Su solicitud de abrir una placa está completa.';

  @override
  String get post_board_create_request_condition =>
      '*Solo se puede aplicar una junta menor por ID.';

  @override
  String get post_board_request_label => 'Solicitudes abiertas';

  @override
  String get post_comment_action_translate => 'Traducción';

  @override
  String get post_comment_content_more => 'Más';

  @override
  String get post_comment_delete_confirm =>
      '¿Estás seguro de que quieres eliminar el comentario?';

  @override
  String get post_comment_delete_fail => 'Comentario La eliminación falló.';

  @override
  String get post_comment_deleted_comment => 'Este es un comentario eliminado.';

  @override
  String get post_comment_like_processing_fail => 'No se pudo procesar como.';

  @override
  String get post_comment_loading_fail => 'El comentario no se cargó.';

  @override
  String get post_comment_register_fail => 'El registro de comentarios falló.';

  @override
  String get post_comment_registered_comment =>
      'Su comentario ha sido registrado.';

  @override
  String get post_comment_reported_comment =>
      'Este es un comentario reportado.';

  @override
  String get post_comment_translate_fail => 'La traducción falló.';

  @override
  String get post_comment_translated => 'Traducido';

  @override
  String get post_comment_write_label => 'Escribir un comentario';

  @override
  String get post_content_placeholder => 'Por favor ingrese algo.';

  @override
  String get post_delete_scrap_confirm => '¿Quieres eliminar la chatarra?';

  @override
  String get post_delete_scrap_title => 'Eliminar una chatarra';

  @override
  String get post_flagged => 'Contiene contenido inapropiado';

  @override
  String get post_go_to_boards => 'Ir al tablero';

  @override
  String get post_header_publish => 'Publicación';

  @override
  String get post_header_temporary_save => 'Damas';

  @override
  String get post_hint_title => 'Ingrese un título.';

  @override
  String get post_hyperlink => 'Hipervínculos';

  @override
  String get post_insert_link => 'Inserción de enlaces';

  @override
  String get post_minor_board_condition =>
      'Ingrese una descripción de al menos 5 caracteres y no más de 20 caracteres.';

  @override
  String get post_minor_board_description =>
      'Descripciones de tablero de anuncios menores';

  @override
  String get post_minor_board_description_input =>
      'Ingrese una descripción para su tablero menor.';

  @override
  String get post_minor_board_name => 'Nombre de la junta menor';

  @override
  String get post_minor_board_name_input =>
      'Ingrese un nombre para su tablero menor.';

  @override
  String get post_my_compatibilities => 'Mi Goong-Hap';

  @override
  String get post_my_written_post => 'Publicaciones que he escrito';

  @override
  String get post_my_written_reply => 'Comentarios que escribí';

  @override
  String get post_my_written_scrap => 'Mis restos';

  @override
  String get post_no_comment => 'Sin comentarios.';

  @override
  String get post_not_found => 'No se encontraron publicaciones.';

  @override
  String get post_deleted_title => 'Publicación eliminada';

  @override
  String get post_deleted_desc =>
      'Esta publicación ha sido eliminada por el autor.';

  @override
  String get post_report_fail => 'El informe falló.';

  @override
  String get post_report_label => 'Hacer un informe';

  @override
  String get post_report_other_input => 'Ingrese cualquier otro motivo.';

  @override
  String get post_report_reason_1 => 'Publicaciones desagradables';

  @override
  String get post_report_reason_2 => 'Publicaciones sexistas y racistas';

  @override
  String get post_report_reason_3 =>
      'Publicaciones que contienen blasfemias ofensivas';

  @override
  String get post_report_reason_4 =>
      'Publicaciones publicitarias/promocionales';

  @override
  String get post_report_reason_5 => 'Otro';

  @override
  String get post_report_reason_input =>
      'Seleccione un motivo para su informe.';

  @override
  String get post_report_reason_label => 'Razones para informar';

  @override
  String get post_report_success => 'El informe está completo.';

  @override
  String get post_title_placeholder => 'Ingrese un título.';

  @override
  String get post_youtube_link => 'Enlace de youtube';

  @override
  String get purchase_confirm_button => 'Compra';

  @override
  String get purchase_confirm_message =>
      '¿Le gustaría comprar el siguiente artículo?';

  @override
  String get purchase_confirm_title => 'Confirmación de compra';

  @override
  String get previousTransactionPendingError =>
      'Su pago anterior todavía está siendo procesado por la tienda. Inténtelo de nuevo en breve.';

  @override
  String get purchase_in_progress_message =>
      'La compra está en progreso. Por favor espere un momento.';

  @override
  String get purchase_initializing_message =>
      'Inicialización. Vuelva a intentarlo en un momento.';

  @override
  String get purchase_cancelled_message => 'La compra ha sido cancelada.';

  @override
  String get purchase_payment_amount => 'Monto del pago';

  @override
  String get purchase_web_message =>
      'Esta es la ventana de pago para aquellos que no pueden pagar con la aplicación.\n Copie la identificación aleatoria por adelantado.\n Después de copiarlo, haga clic en el botón a continuación para continuar con el pago.';

  @override
  String get qna_content => 'Contenido';

  @override
  String get qna_create_page_title => 'Crear consulta';

  @override
  String get qna_no_inquiries => 'Sin historial de consulta';

  @override
  String get qna_status_closed => 'Cerrado';

  @override
  String get qna_status_open => 'Abierto';

  @override
  String get qna_submit_button => 'Enviar consulta';

  @override
  String get qna_title => 'Título';

  @override
  String get replies => 'Comentario';

  @override
  String get reward => 'Recompensas';

  @override
  String get save => 'Guardar';

  @override
  String get seconds => 'artículos de segunda clase';

  @override
  String get share => 'Compartir';

  @override
  String get text_community_board_search =>
      'Buscando en el tablero de artistas';

  @override
  String get text_community_post_search => 'Buscar';

  @override
  String get text_copied => 'Copiado.';

  @override
  String get ban_support_instruction =>
      'Copie los registros a continuación y póngase en contacto con el soporte.';

  @override
  String get action_copy => 'Copiar';

  @override
  String get text_draw_image =>
      'Propiedad confirmada de 1 imagen de toda la galería.';

  @override
  String get text_hint_search => 'Buscar artistas';

  @override
  String get text_moveto_celeb_gallery =>
      'Navegue a la casa del artista seleccionado.';

  @override
  String get text_need_recharge => 'Requiere carga.';

  @override
  String get text_no_search_result => 'Sin resultados de búsqueda.';

  @override
  String get text_purchase_vat_included => '*El precio incluye IVA.';

  @override
  String get text_vote_complete => 'Votación completa';

  @override
  String text_vote_gap_behind_leader(String gap) {
    return '$gap votos detrás del n.º 1';
  }

  @override
  String text_vote_rank(int rank) {
    return 'Rango $rank';
  }

  @override
  String get text_vote_rank_in_reward => 'Clasificar en recompensas';

  @override
  String get text_vote_where_is_my_bias => '¿Dónde está mi favorito?';

  @override
  String get title_dialog_library_add => 'Agregar un nuevo álbum';

  @override
  String get title_select_language => 'Seleccione un idioma';

  @override
  String get toast_bookmark_added => 'Agregado a marcadores.';

  @override
  String get toast_bookmark_removed => 'Eliminado de marcadores.';

  @override
  String get toast_max_five_celeb =>
      'Puede agregar hasta cinco de sus propios artistas.';

  @override
  String get update_button => 'Actualizar';

  @override
  String get update_cannot_open_appstore => 'No puedo abrir la App Store.';

  @override
  String get update_required_title => 'Se requiere una actualización.';

  @override
  String get views => 'Vistas';

  @override
  String get vote_item_request_can_apply => 'Puede aplicar';

  @override
  String get vote_item_request_search_artist => 'Artista de búsqueda';

  @override
  String get vote_item_request_status => 'Estado de solicitud';

  @override
  String get vote_item_request_status_approved => 'Aprobado';

  @override
  String get vote_item_request_status_pending => 'Pendiente';

  @override
  String get vote_item_request_status_rejected => 'Rechazado';

  @override
  String get vote_item_request_submit => 'Entregar';

  @override
  String get vote_item_request_title => 'Solicitud de artista de voto';

  @override
  String get vote_share_message => '¡Votado!';

  @override
  String get vote_completed_message => '¡Voté!';

  @override
  String get voting_share_benefit_text =>
      '¡Obtenga 1 caramelo estrella de bonificación por cada 100 votos!';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get loading => 'Cargando…';

  @override
  String get retry => 'Rever';

  @override
  String get update => 'Actualizar';

  @override
  String get ban_title => 'Cuenta suspendida';

  @override
  String get ban_message =>
      'Su cuenta ha sido suspendida temporalmente debido a una actividad inapropiada.';

  @override
  String get ban_contact =>
      'Póngase en contacto con el servicio al cliente si tiene alguna pregunta.';

  @override
  String get goonghap_empty_state_title => 'Sin información de Goong-Hap';

  @override
  String get goonghap_empty_state_subtitle => '¡Crea tu primer Goong-Hap!';

  @override
  String get goonghap_login_required_title => 'Inicio de sesión requerido';

  @override
  String get goonghap_login_required_subtitle =>
      'Por favor inicia sesión para ver tus resultados de compatibilidad';

  @override
  String get goonghap_login_button => 'Iniciar sesión';

  @override
  String get network_error_title => 'Error de red';

  @override
  String get network_error_message => 'Consulte su conexión a Internet.';

  @override
  String get notice_pinned => 'Cubierto';

  @override
  String get title_dialog_error => 'Error';

  @override
  String get vote_item_request_waiting => 'Espera';

  @override
  String get capture_failed => 'Captura falló';

  @override
  String get qna_submit_success => 'Su consulta ha sido presentada con éxito';

  @override
  String get qna_list_title => 'Mis consultas';

  @override
  String get starCandy100 => 'Dulces de 100 estrellas';

  @override
  String get starCandy200 => 'Candy de 200 estrellas';

  @override
  String get starCandy600 => 'Candy de 600 estrellas';

  @override
  String get starCandy1000 => 'Candy de 1,000 estrellas';

  @override
  String get starCandy2000 => 'Caramelo de 2,000 estrellas';

  @override
  String get starCandy3000 => 'Candela de 3.000 estrellas';

  @override
  String get starCandy4000 => '4,000 estrellas dulces';

  @override
  String get starCandy5000 => 'Candy de 5,000 estrellas';

  @override
  String get update_required_message =>
      'Se requiere actualización de la aplicación';

  @override
  String get vote_item_request_no_search_results =>
      'Sin resultados de búsqueda';

  @override
  String get jma_voting_my_star_candy => 'Mi caramelo estrella';

  @override
  String get jma_voting_usable_jma_votes => 'Votos de JMA disponibles';

  @override
  String get jma_voting_use_all => 'Usar todo';

  @override
  String get jma_voting_input_amount => 'Ingrese la cantidad de Candy Star.';

  @override
  String get jma_voting_daily_limit_error =>
      'Puedes votar hasta 5 veces al día.';

  @override
  String get jma_voting_exchange_failed =>
      'Se produjo un error al intercambiar Star Candy. Por favor intente de nuevo.';

  @override
  String get jma_voting_daily_limit_title => 'Límite de votación';

  @override
  String get jma_voting_exchange_failed_title => 'El intercambio falló';

  @override
  String get expiring_bonus_candy_guide => 'Guía de Candy por vencer';

  @override
  String get qna_form_title_hint =>
      'Ingrese un título de al menos 5 caracteres.';

  @override
  String get qna_form_content_hint =>
      'Ingrese contenido de al menos 10 caracteres.';

  @override
  String get qna_attach_media => 'Adjuntar foto/video';

  @override
  String file_too_large_message(String fileName, int maxSize) {
    return '$fileName excede el límite de tamaño ${maxSize}MB.';
  }

  @override
  String get qna_submit_fail => 'No se pudo enviar una consulta';

  @override
  String qna_file_size_limit_notice(int maxSize) {
    return 'Puede adjuntar archivos a ${maxSize}mb.';
  }

  @override
  String get qna_cannot_send_message_closed =>
      'Esta consulta se ha cerrado y ya no puede enviar mensajes.';

  @override
  String get qna_message_sent_success => 'Mensaje enviado correctamente.';

  @override
  String get qna_message_sent_fail => 'No se pudo enviar un mensaje';

  @override
  String get qna_no_answer_yet => 'No hay respuesta todavía';

  @override
  String get qna_add_media_tooltip => 'Agregar medios';

  @override
  String get qna_load_fail_title => 'No se pudo cargar consultas';

  @override
  String get qna_category_label => 'Categoría';

  @override
  String get qna_category_required => 'Seleccione una categoría';

  @override
  String get qna_message_hint => 'Ingrese el mensaje';

  @override
  String get label_my_vote_history => 'Mi historia de voto';

  @override
  String get bonus_candy_example_2_expire =>
      '__THE_MONTH_AFTER_NEXT__ 15 00:00 (KST)';

  @override
  String get bonus_candy_example_earn_date => 'Ganar fecha';

  @override
  String get vote_item_request_status_unknown => 'Desconocido';

  @override
  String get bonus_candy_expiration_policy_load_fail =>
      'No se pudo cargar información de bonificación que expirara.';

  @override
  String get bonus_candy_example_1_expire => '__NEXT_MONTH__ 15 00:00 (KST)';

  @override
  String get vote_item_request_status_in_progress => 'En curso';

  @override
  String get bonus_candy_policy_2 =>
      '- El Candy se consume en orden según la fecha de vencimiento más cercana. (Cotton Candy -> Bonus Star Candy -> Star Candy)';

  @override
  String goonghap_purchase_message(String artistName) {
    return 'Si quiero saber el puntaje de goong-hap entre mí y el $artistName?';
  }

  @override
  String get label_mypage_charge_history => 'Cargos (administrador)';

  @override
  String get goonghap_time_slot_unknown => 'No sé';

  @override
  String get label_popup_hide_7days => 'No vea por 7 días';

  @override
  String get expiring_soon_bonus_candy =>
      'Expirando caramelo estrella de Bonus';

  @override
  String get bonus_candy_expiration_policy_earn_period => 'Período de ganancia';

  @override
  String get message_setting_remove_cache =>
      'La eliminación de memoria de caché está completa.';

  @override
  String get error_loading_more_comments =>
      'Hubo un error cargando el comentario.';

  @override
  String get purchase_timeout_message =>
      'El procesamiento de compras está tomando demasiado tiempo.\nVuelva a intentarlo más tarde.';

  @override
  String get purchase_payment_accepted_message =>
      'Tu pago ha sido recibido. Tus Star Candy se acreditarán automáticamente cuando termine el procesamiento.\nPor favor, no vuelvas a pagar.';

  @override
  String get purchase_payment_unconfirmed_message =>
      'Aún no hemos confirmado tu pago. Es posible que no hayas completado el pago en la pantalla de pago de la tienda.\nSi ya pagaste, tus Star Candy se acreditarán automáticamente cuando termine el procesamiento; por favor, no vuelvas a pagar.';

  @override
  String get purchase_payment_pending_message =>
      'Tu pago aún no se ha completado. Si elegiste un método de pago lento, como efectivo o transferencia bancaria, termina de pagar en la tienda o el banco.\nTus Star Candy se acreditarán automáticamente cuando se confirme el pago. Por favor, no vuelvas a pagar.';

  @override
  String get label_tabbar_vote_upcoming => 'Próximo';

  @override
  String get bonus_candy_example_1_earn => '__MONTH__ 10 14:00 (KST)';

  @override
  String get error_receipt_verification_failed =>
      'La verificación de recibo falló.';

  @override
  String get vote_item_request_status_cancelled => 'Cancelado';

  @override
  String get post_write_board_post => 'Crear una publicación';

  @override
  String get bonus_candy_policy_3 =>
      '- El Candy vencido no se puede recuperar, así que úsalo dentro del período.';

  @override
  String get message_update_nickname_fail =>
      'El cambio de apodo falló.\nSeleccione un apodo diferente.';

  @override
  String get bonus_candy_expiration_time_title => 'Tiempo de vencimiento';

  @override
  String get post_comment_action_show_translation => 'Ver traducciones';

  @override
  String get fortune_lucky_direction => 'Dirección de la fortuna';

  @override
  String get error_message_login_failed =>
      'Se produjo un error durante el inicio de sesión.';

  @override
  String get dialog_withdraw_button_ok => 'Dando sus suscripción';

  @override
  String get goonghap_birthtime_subtitle => '(Opcional)';

  @override
  String get title_dialog_success => 'Éxito';

  @override
  String get bonus_candy_policy_title => 'Política de Candy de Picnic!';

  @override
  String get bonus_candy_example_expiration_date => 'Fecha de expiración';

  @override
  String get label_tab_free_charge_station => 'Estaciones de carga gratuitas';

  @override
  String get error_user_not_authenticated =>
      'Debe iniciar sesión. Inicie sesión nuevamente.';

  @override
  String get text_dialog_vote_amount_should_not_zero =>
      'El número de votos no puede ser cero.';

  @override
  String get message_agreement_success =>
      'La aceptación de los términos está completa.';

  @override
  String get bonus_candy_earn_period_1_to_14 => '1 00:00:00 ~ 14 23:59:59';

  @override
  String get goonghap_snackbar_need_birthday =>
      'Ingrese su fecha de nacimiento.';

  @override
  String update_recommend_text(String version) {
    return 'Una nueva versión ($version) está disponible.';
  }

  @override
  String get error_product_not_found =>
      'No pudimos encontrar el producto comprado.';

  @override
  String get label_popup_close => 'Cerca';

  @override
  String get jma_voting_info_text =>
      '-Bonus Star Candy se puede usar para votar JMA hasta 5 veces al día.\n-El Candy Star requerido se convierte automáticamente. (30 estrellas de dulces = 1 JMA Vote)\n-La participación en la votación lo ingresará automáticamente en el concierto de Yakarta.';

  @override
  String get vote_item_request_search_artist_hint => 'Buscar artista o grupo';

  @override
  String get bonus_candy_expiration_month_after_next =>
      'Mes después del próximo 15 00:00:00';

  @override
  String get post_comment_action_show_original => 'Ver texto completo';

  @override
  String get goonghap_snackbar_need_profile_save_agree =>
      'Dé su consentimiento para guardar su perfil.';

  @override
  String get qna_content_min_length =>
      'El contenido de consulta debe ser al menos 10 caracteres';

  @override
  String get post_ask_go_to_temporary_save_list =>
      '¿Quieres ir a la lista de borradores?';

  @override
  String get label_pic_pic_synthesizing_image => 'Composición de una imagen …';

  @override
  String get label_tab_buy_star_candy => 'Comprar Candy Star';

  @override
  String jma_voting_max_votes_exceeded(int maxVotes) {
    return 'Los votos máximos posibles actuales son $maxVotes.';
  }

  @override
  String jma_voting_daily_limit_remaining(int remaining, int max) {
    return 'Los votos de bonificación restantes de hoy: $remaining veces (max $max veces)';
  }

  @override
  String get post_temporary_save_complete => 'Borrador completo.';

  @override
  String get bonus_candy_example_title => 'Ejemplo';

  @override
  String get label_pic_pic_initializing_camera => 'Inicializando la cámara …';

  @override
  String get post_write_post_recommend_write =>
      'Por favor cree una publicación.';

  @override
  String get jma_voting_daily_limit_exhausted =>
      'Has usado todos los votos de bonificación para hoy.';

  @override
  String get bonus_candy_policy_1 =>
      '- Bonus Star Candy y Cotton Candy tienen fecha de vencimiento.';

  @override
  String get goonghap_perfect_score_exists_title =>
      'Ya ganando datos de partidos';

  @override
  String get goonghap_duplicate_data_message =>
      'Ya existen datos de Goong-Hap con las mismas condiciones.';

  @override
  String label_time_ago_minute(int minute) {
    return '$minute hace minutos';
  }

  @override
  String update_required_text(String version) {
    return 'Debe actualizar una nueva versión ($version).';
  }

  @override
  String jma_voting_star_candy_shortage(int shortage) {
    return 'Necesitas $shortage más dulces estrella.';
  }

  @override
  String get bonus_candy_earn_period_15_to_end =>
      '15 00:00:00 ~ finales de mes 23:59:59';

  @override
  String get error_message_withdrawal =>
      'Un miembro que ha dejado de suscribirse.';

  @override
  String text_achievement(int count) {
    return '🎉 ¡Has alcanzado los objetivos $count hasta ahora! 🎉';
  }

  @override
  String get withdrawal_success => 'El Unfrenscribe se procesó con éxito.';

  @override
  String get withdrawal_failed =>
      'No se pudo procesar la baja. Vuelve a intentarlo en unos momentos.';

  @override
  String get vote_item_request_already_applied_artist =>
      'Ya has solicitado este artista.';

  @override
  String get bonus_candy_expiration_policy_expiration_date =>
      'Fecha de expiración';

  @override
  String get bonus_candy_example_2_earn => '__MONTH__ 20 14:00 (KST)';

  @override
  String get message_agreement_fail => 'Términos Acuerdo requerido';

  @override
  String get vote_item_request_button => 'Recomendar candidato';

  @override
  String get bonus_candy_expiration_next_month => 'El próximo mes 15 00:00:00';

  @override
  String get error_delete_post =>
      'Se produjo un error al eliminar la publicación.';

  @override
  String get qna_title_min_length => 'El título debe ser al menos 5 caracteres';

  @override
  String get message_update_nickname_success =>
      'Tu apodo ha cambiado con éxito.';

  @override
  String get goonghap_new_ask => '¿Quieres ver un nuevo Goong-hap?';

  @override
  String post_replying_comment(String nickname) {
    return 'Respondiendo a $nickname…';
  }

  @override
  String get button_pic_pic_save => 'Ahorrar';

  @override
  String get goonghap_perfect_score_exists =>
      'Tenga en cuenta que los datos de Goong-Hap para esta condición ya han ganado recompensas, por lo que no podemos otorgar recompensas adicionales.';

  @override
  String get post_minor_board_create_request_message_input =>
      'Ingrese un mensaje que solicite abrir un tablero.';

  @override
  String get fortune_purchase_by_star_candy => 'Consulte con Starcandy';

  @override
  String get post_minor_board_create_request_message_condition =>
      'Incluya al menos 10 caracteres en su mensaje solicitando abrir un tablero.';

  @override
  String get post_board_create_request_reviewing =>
      'Revisar una solicitud para abrir una junta';

  @override
  String get post_minor_board_create_request_message =>
      '* Mensaje solicitando abrir un tablero.';

  @override
  String get goonghap_purchase_confirm_title => 'Compra con Star Candy';

  @override
  String get post_board_create_request_label =>
      'Solicitar para abrir una junta';

  @override
  String get qna_auto_close_after_14_days_notice =>
      'Si no hay conversaciones adicionales durante 14 días, la consulta se cerrará automáticamente.';

  @override
  String get qna_status_received => 'Recibido';

  @override
  String get qna_status_in_progress => 'En curso';

  @override
  String get qna_status_resolved => 'Resuelto';

  @override
  String get ad_close_confirm_title => '¿Cerrar el anuncio?';

  @override
  String get ad_close_confirm_message =>
      'Si cierras ahora no recibirás la bonificación. ¿Seguro que quieres cerrar?';

  @override
  String get ad_more_info_button => 'Más información';

  @override
  String get ad_reward_success_message => 'Recompensa acreditada.';

  @override
  String get weekly_vote_info_title => '🎖️ Guía del voto semanal';

  @override
  String get weekly_vote_info_body =>
      '¡Hall of Fame Award de Picnic se celebra cada semana!\n\nCada ganador semanal se registra automáticamente como candidato al \'Hall of Fame Award\' de fin de año,\n\ncon un total de 50 ganadores semanales seleccionados al año.\n\n(※ Una vez que un artista gana, queda excluido como candidato del voto semanal durante ese año.)';

  @override
  String get weekly_vote_info_link => '¿Qué es el voto semanal?';

  @override
  String get label_setting_patch_section_title => 'Patch status';

  @override
  String get label_setting_patch_check_button => 'Check for patches';

  @override
  String get label_setting_patch_apply_button => 'Apply update';

  @override
  String get label_setting_patch_checking => 'Checking...';

  @override
  String label_setting_patch_last_checked(String time) {
    return 'Last checked: $time';
  }

  @override
  String get label_setting_patch_status_restart_required =>
      'Actualización lista (reinicio requerido)';

  @override
  String get label_setting_patch_status_downloaded => 'Update downloaded';

  @override
  String get label_setting_patch_status_available => 'Update available';

  @override
  String label_setting_patch_status_current_patch(int patchNumber) {
    return 'Current patch: $patchNumber';
  }

  @override
  String get label_setting_patch_status_none => 'No patch applied';

  @override
  String get message_setting_patch_restart_hint =>
      'Se ha descargado un nuevo parche. Toca Reiniciar para aplicarlo.';

  @override
  String get message_setting_patch_restart_hint_ios =>
      'Se ha descargado una nueva actualización. Por favor, cierra y vuelve a abrir la app para aplicarla.';

  @override
  String get message_setting_patch_web_not_supported =>
      'Patch updates aren\'t available on web.';

  @override
  String get message_setting_patch_update_available =>
      'A new patch is available.';

  @override
  String get message_setting_patch_update_success =>
      'Patch update complete! Restart the app.';

  @override
  String get message_setting_patch_restarting => 'Reiniciando la aplicación...';

  @override
  String message_setting_patch_update_failed(String error) {
    return 'Failed to apply the patch: $error';
  }

  @override
  String message_setting_patch_status_failed(String error) {
    return 'Failed to check patch status: $error';
  }

  @override
  String get message_setting_patch_status_unavailable =>
      'Patch status unavailable. Please try again later.';

  @override
  String get message_setting_patch_up_to_date =>
      'Ya tienes el parche más reciente.';

  @override
  String get message_patch_download_complete =>
      'Actualización lista. Se aplicará al cambiar de app.';

  @override
  String get message_patch_applied =>
      'La app se ha actualizado a la última versión.';

  @override
  String get dialog_setting_restart_title => 'Reiniciar aplicación';

  @override
  String get dialog_setting_restart_body =>
      'Nueva actualización lista. Reinicia la aplicación para aplicar los cambios.\n\n¿Continuar?';

  @override
  String get button_restart => 'Reiniciar';

  @override
  String get button_update => 'Actualizar';

  @override
  String get notification_patch_update_ready_title => 'Actualización Lista';

  @override
  String get notification_patch_update_ready_body =>
      'Por favor cierra y vuelve a abrir la aplicación para aplicar la actualización.';

  @override
  String get notification_patch_downloaded_title => 'Actualización Descargada';

  @override
  String get notification_patch_downloaded_body =>
      'Por favor reinicia la aplicación para aplicar la actualización.';

  @override
  String label_setting_patch_number(int patchNumber) {
    return ' / Patch: $patchNumber';
  }

  @override
  String get vote_item_request_search_initial_guide =>
      'Busca un artista para solicitar';

  @override
  String get vote_item_request_search_try_other_keyword =>
      'Intenta buscar con otras palabras clave';

  @override
  String get goong_hap_what_is => '¿Qué es Goong-Hap?';

  @override
  String get goong_hap_title => 'Goong-Hap';

  @override
  String get goong_hap_subtitle => '¿Cuál es tu destino con tu idol favorito?';

  @override
  String get goong_hap_tradition_title => 'Cultura tradicional coreana';

  @override
  String get goong_hap_tradition_desc =>
      'Goong-Hap es una cultura tradicional coreana que se ha transmitido durante cientos de años. ¡Es una forma especial de descubrir la química del destino entre dos personas según sus fechas de nacimiento!';

  @override
  String get goong_hap_kpop_title => 'Mi compatibilidad con artistas K-POP';

  @override
  String get goong_hap_kpop_desc =>
      '¿Qué tan bien combinas con tu idol favorito? ¡Descubre tu compatibilidad con tu bias!';

  @override
  String get goong_hap_fun_title => 'Una nueva forma de disfrutar el fandom';

  @override
  String get goong_hap_fun_desc =>
      '¡Compara y comparte tus puntuaciones con amigos! ¿Quién es más compatible con su idol?';

  @override
  String get goong_hap_notice =>
      '¡Disfruta los resultados de Goong-Hap solo por diversión! Experimenta la cultura tradicional coreana con K-POP';

  @override
  String get goong_hap_close_button => 'Cerrar';

  @override
  String get goong_hap_zodiac_title =>
      'Los 12 Animales del Zodiaco y el Tiempo';

  @override
  String get goong_hap_zodiac_desc =>
      '¡La hora de nacimiento es importante en Goong-Hap! En Corea, hay una tradición de dividir el tiempo en 12 animales.';

  @override
  String get goong_hap_zodiac_subtitle =>
      '12 Animales del Zodiaco según la Hora de Nacimiento';

  @override
  String get goong_hap_zodiac_rat => '🐭 Hora de la Rata 23:00~01:00';

  @override
  String get goong_hap_zodiac_ox => '🐮 Hora del Buey 01:00~03:00';

  @override
  String get goong_hap_zodiac_tiger => '🐯 Hora del Tigre 03:00~05:00';

  @override
  String get goong_hap_zodiac_rabbit => '🐰 Hora del Conejo 05:00~07:00';

  @override
  String get goong_hap_zodiac_dragon => '🐲 Hora del Dragón 07:00~09:00';

  @override
  String get goong_hap_zodiac_snake => '🐍 Hora de la Serpiente 09:00~11:00';

  @override
  String get goong_hap_zodiac_horse => '🐴 Hora del Caballo 11:00~13:00';

  @override
  String get goong_hap_zodiac_sheep => '🐑 Hora de la Oveja 13:00~15:00';

  @override
  String get goong_hap_zodiac_monkey => '🐒 Hora del Mono 15:00~17:00';

  @override
  String get goong_hap_zodiac_rooster => '🐔 Hora del Gallo 17:00~19:00';

  @override
  String get goong_hap_zodiac_dog => '🐶 Hora del Perro 19:00~21:00';

  @override
  String get goong_hap_zodiac_pig => '🐷 Hora del Cerdo 21:00~23:00';

  @override
  String get patch_update_ready_title => 'Actualización Lista';

  @override
  String get patch_update_ios_message =>
      'Se ha descargado una nueva actualización. Por favor cierra y vuelve a abrir la aplicación para aplicar la actualización.';

  @override
  String get patch_update_android_message =>
      'Se ha descargado una nueva actualización. ¿Reiniciar la aplicación ahora para aplicar la actualización?';

  @override
  String get patch_button_later => 'Más tarde';

  @override
  String get patch_button_restart => 'Reiniciar';

  @override
  String get patch_button_ok => 'OK';

  @override
  String get patch_update_ios_message_detailed =>
      'Se ha descargado una nueva actualización y está lista para aplicar. Por favor cierra la aplicación completamente y vuelve a abrirla.';

  @override
  String patch_auto_restart_countdown(int seconds) {
    return 'Reinicio automático en $seconds segundos...';
  }

  @override
  String get patch_ios_how_to_close_title => 'Cómo cerrar la aplicación:';

  @override
  String get patch_ios_how_to_close_step1 =>
      '1. Desliza hacia arriba desde la parte inferior de la pantalla';

  @override
  String get patch_ios_how_to_close_step2 =>
      '2. Encuentra esta aplicación en el selector de aplicaciones';

  @override
  String get patch_ios_how_to_close_step3 =>
      '3. Desliza hacia arriba sobre la aplicación para cerrarla';

  @override
  String get patch_button_restart_now => 'Reiniciar ahora';

  @override
  String get patch_button_understood => 'Entendido';

  @override
  String get notifications_mark_all_read => 'Leer todo';

  @override
  String get error_anti_abuse_ad_title => 'Ver anuncios';

  @override
  String get error_anti_abuse_ad_message =>
      'En este momento no puedes ver anuncios. Inténtalo de nuevo más tarde.';

  @override
  String get error_anti_abuse_signup_title => 'Registro restringido';

  @override
  String get error_anti_abuse_signup_message =>
      'El registro está temporalmente restringido por actividad sospechosa. Si eres tú, contacta con atención al cliente.';

  @override
  String get error_anti_abuse_attendance_title => 'Asistencia';

  @override
  String get error_anti_abuse_attendance_message =>
      'Hay un problema con el registro de asistencia. Inténtalo de nuevo más tarde.';

  @override
  String get error_anti_abuse_artist_request_title => 'Solicitud de artista';

  @override
  String get error_anti_abuse_artist_request_message =>
      'En este momento no puedes solicitar artistas. Inténtalo de nuevo más tarde.';

  @override
  String get button_cs_inquiry => 'Contactar con soporte';

  @override
  String get wallet_star_candy => 'Star Candy';

  @override
  String get wallet_bonus_star_candy => 'Bonus Star Candy';

  @override
  String get bonus_star_candy_expiration_guide =>
      'Guía de vencimiento de Bonus Star Candy';

  @override
  String get wallet_cotton_candy => 'Cotton Candy';

  @override
  String wallet_cotton_expires_today(String amount) {
    return 'Vence hoy $amount';
  }

  @override
  String wallet_cotton_next_expiry(String date) {
    return 'Próximo vencimiento $date';
  }

  @override
  String get wallet_load_failed => 'No se pudo cargar la billetera.';

  @override
  String get wallet_history_title => 'Historial de Candy';

  @override
  String get wallet_history_empty => 'Aún no hay historial.';

  @override
  String get candy_boost_day => 'Candy Boost Day';

  @override
  String get candy_boost_exact_double =>
      'Recompensa base + bono extra del 100%';

  @override
  String get candy_boost_extra_bonus => 'Recompensa base + bono extra';

  @override
  String candy_boost_multiplier(String multiplier) {
    return 'Bono de $multiplier×';
  }

  @override
  String get candy_boost_promotion_checking => 'Verificando la promoción';

  @override
  String get candy_boost_purchase_pending =>
      'Ya hay una compra de este producto en proceso.';

  @override
  String get candy_boost_late_purchase_explanation =>
      'La autenticación tardó más de lo esperado, pero la compra se completó correctamente.';

  @override
  String candy_boost_total_multiplier(String multiplier) {
    return 'Bono del evento +$multiplier%';
  }

  @override
  String get purchase_reward_base => 'Recompensa base';

  @override
  String get purchase_reward_base_short => 'Base';

  @override
  String get purchase_reward_event_short => 'Evento';

  @override
  String get purchase_reward_product_bonus => 'Bonificación base';

  @override
  String get purchase_reward_event_bonus => 'Bono del evento';

  @override
  String get purchase_reward_expected_total => 'Total estimado';

  @override
  String get purchase_reward_total_short => 'Total';

  @override
  String purchase_current_balance(Object amount) {
    return 'Saldo actual $amount';
  }

  @override
  String purchase_expected_balance(Object amount) {
    return 'Previsto tras la compra $amount';
  }

  @override
  String purchase_reward_plus_amount(String amount) {
    return '+$amount';
  }

  @override
  String get purchase_reward_estimate_note =>
      'Es una estimación. El servidor confirma la cantidad final cuando se completa el pago.';

  @override
  String candy_reward_receipt_total(String amount) {
    return 'Total recibido $amount';
  }

  @override
  String get ad_reward_pending => 'Verificando tu recompensa';

  @override
  String get ad_reward_granted => 'Cotton Candy recibido';

  @override
  String get ad_reward_not_granted => 'La recompensa no fue otorgada';

  @override
  String get candy_reward_receipt_title => '¡Candy acreditado!';

  @override
  String get candy_reward_receipt_confirm => 'Confirmar';

  @override
  String candy_reward_receipt_amount(String amount) {
    return '+$amount';
  }

  @override
  String candy_reward_receipt_balance(String amount) {
    return 'Saldo actual $amount';
  }

  @override
  String candy_reward_receipt_purchase_balance(Object amount) {
    return 'Nuevo saldo $amount';
  }

  @override
  String get candy_reward_receipt_balance_unavailable =>
      'El saldo se actualizará en breve';

  @override
  String candy_reward_receipt_expiry(String date) {
    return 'Vence $date';
  }

  @override
  String candy_reward_receipt_semantics(
    String currency,
    String granted,
    String balance,
  ) {
    return '$currency, acreditado $granted, saldo actual $balance';
  }

  @override
  String candy_reward_receipt_semantics_balance_unavailable(
    String currency,
    String granted,
  ) {
    return '$currency, acreditado $granted, el saldo se actualizará en breve';
  }

  @override
  String candy_reward_receipt_semantics_with_expiry(
    String receipt,
    String expiry,
  ) {
    return '$receipt, $expiry';
  }

  @override
  String expiring_today_cotton_only(String cotton) {
    return 'Vence hoy: Cotton Candy $cotton';
  }

  @override
  String expiring_today_cotton_and_bonus(String cotton, String bonus) {
    return 'Vence hoy: Cotton Candy $cotton + Bonus Star Candy $bonus';
  }

  @override
  String get cotton_candy_daily_expiry_notice =>
      'Vence todos los días a las 00:00:00 (KST).';

  @override
  String get expiry_quantity_currency => 'Moneda';

  @override
  String get expiry_quantity_date => 'Fecha de vencimiento';

  @override
  String get expiry_quantity_amount => 'Cantidad';

  @override
  String get expiry_tonight_at_midnight => 'Esta noche a medianoche';

  @override
  String get expiry_policy_guide => 'Política de vencimiento';

  @override
  String get expiry_quantity_title => 'Mis caramelos por vencer';

  @override
  String get expiry_quantity_description =>
      'Cantidades programadas para vencer en la cuenta actual.';

  @override
  String get expiry_policy_description =>
      'Criterios de vencimiento por moneda.';

  @override
  String get bonus_expiry_policy_summary =>
      'Lo obtenido del día 1 al 14 vence el día 15 del mes siguiente; lo obtenido del día 15 al fin de mes vence a las 00:00 (KST) del día 15 del mes subsiguiente.';

  @override
  String get error_ad_device_account_restricted_message =>
      'El acceso a anuncios de esta cuenta en este dispositivo está restringido temporalmente.';

  @override
  String get profile_photo_change => 'Cambiar foto de perfil';

  @override
  String purchase_reward_blue_estimate(String amount) {
    return 'Blue Check $amount estimado';
  }

  @override
  String get wallet_blue_purchase_bonus => 'Bono de Blue Check por compra';

  @override
  String get shortform_playback_consent_title =>
      'Análisis de videos cortos (opcional)';

  @override
  String get shortform_playback_consent_description =>
      'PICNIC vincula las impresiones de anuncios de videos cortos internos y el tiempo real de reproducción a tu cuenta para estadísticas de visualización por artista, fandom y región. Esta opción solo se aplica a esta cuenta en este dispositivo hasta que reinicies la app o transcurran 24 horas, lo que ocurra primero. Al desactivarla se detiene la recopilación futura. No afecta a las recompensas de anuncios.';

  @override
  String get shortform_playback_consent_error =>
      'No se pudo guardar la opción. El análisis está desactivado y seguirá así al reiniciar la app. Inténtalo de nuevo.';
}
