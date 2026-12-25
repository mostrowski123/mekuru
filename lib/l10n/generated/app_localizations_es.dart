// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Mekuru';

  @override
  String get navLibrary => 'Biblioteca';

  @override
  String get navDictionary => 'Diccionario';

  @override
  String get navVocabulary => 'Vocabulario';

  @override
  String get navYou => 'Tú';

  @override
  String get navRecent => 'Recientes';

  @override
  String get navStats => 'Estadísticas';

  @override
  String get navFreeBooks => 'Libros gratis';

  @override
  String get recentlyReadTitle => 'Leídos recientemente';

  @override
  String get recentlyReadEmpty => 'Los libros que abras aparecerán aquí.';

  @override
  String recentlyReadDaysAgo({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count días',
      one: 'Ayer',
      zero: 'Hoy',
    );
    return '$_temp0';
  }

  @override
  String get settingsNavBarTitle => 'Barra de navegación';

  @override
  String get navBarEditorHint =>
      'Arrastra para cambiar el orden. Hasta 5 pestañas. Biblioteca siempre se muestra. Las pestañas ocultas se abren desde Configuración.';

  @override
  String get navBarLibraryNote => 'Siempre visible';

  @override
  String get navBarYouNote =>
      'Si ocultas Tú y Configuración, Configuración aparece en la barra superior de Biblioteca.';

  @override
  String get settingsSectionHiddenTabs => 'Pestañas ocultas';

  @override
  String get commonHelp => 'Ayuda';

  @override
  String get commonImport => 'Importar';

  @override
  String get commonOpenNow => 'Abrir ahora';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonDownload => 'Descargar';

  @override
  String get commonOpenDictionary => 'Abrir diccionario';

  @override
  String get commonManageDictionaries => 'Administrar diccionarios';

  @override
  String get commonClearAll => 'Borrar todo';

  @override
  String get commonClearSearch => 'Borrar búsqueda';

  @override
  String get commonBack => 'Atrás';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonOk => 'OK';

  @override
  String get commonDone => 'Listo';

  @override
  String get commonUndo => 'Deshacer';

  @override
  String get commonUnlock => 'Desbloquear';

  @override
  String get commonOpenSettings => 'Abrir configuración';

  @override
  String get commonOpenDownloads => 'Abrir Descargas';

  @override
  String get commonGotIt => 'Entendido';

  @override
  String get settingsInfoTooltip => '¿Qué hace esto?';

  @override
  String get commonNoFilePicker =>
      'Este dispositivo no tiene selector de archivos, así que Mekuru no puede abrir archivos del almacenamiento aquí.';

  @override
  String get commonPickedFileUnreadable =>
      'Mekuru no pudo leer el archivo que elegiste. Vuelve a elegirlo, o elígelo desde otra app o carpeta.';

  @override
  String ankidroidAlreadyInDeck({required String deck}) {
    return 'Ya está en “$deck”';
  }

  @override
  String libraryBatchImportProgress({
    required int current,
    required int total,
  }) {
    return 'Importando $current de $total…';
  }

  @override
  String libraryImportedBooks({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se importaron $count libros',
      one: 'Se importó $count libro',
    );
    return '$_temp0';
  }

  @override
  String libraryImportPartial({required int succeeded, required int total}) {
    return 'Se importaron $succeeded de $total.';
  }

  @override
  String libraryImportFailedFile({
    required String file,
    required String reason,
  }) {
    return 'No se pudo importar $file: $reason';
  }

  @override
  String get libraryImportReasonPasswordProtected =>
      'Este archivo está protegido con contraseña.';

  @override
  String get libraryImportReasonSolidRar =>
      'Este archivo RAR usa la compresión sólida de una versión antigua de RAR, que Mekuru no puede abrir. Vuelve a empaquetar las páginas en un archivo CBZ (ZIP) e impórtalo.';

  @override
  String get libraryImportReasonDamaged =>
      'El archivo está dañado o no tiene el formato esperado.';

  @override
  String get libraryImportReasonNoPages =>
      'No se encontraron páginas ni imágenes.';

  @override
  String libraryImportReasonImagesMissing({required String folder}) {
    return 'No se encontraron las imágenes de las páginas. Ponlas en una carpeta llamada “$folder” junto a este archivo.';
  }

  @override
  String get libraryImportReasonInICloud =>
      'Algunos de sus archivos siguen en iCloud y no se pudieron descargar. En la app Archivos, mantén pulsada la carpeta, toca Descargar ahora y vuelve a importar.';

  @override
  String get libraryImportReasonUnsupported =>
      'Este tipo de archivo no es compatible.';

  @override
  String get libraryImportReasonDictionary =>
      'Esto es un diccionario, no un libro. Impórtalo en el Gestor de diccionarios.';

  @override
  String get libraryImportReasonBackup =>
      'Esto es una copia de seguridad de Mekuru, no un libro. Restáurala desde Copia de seguridad y restauración, en Configuración.';

  @override
  String get libraryImportReasonUnreadable => 'No se pudo leer el archivo.';

  @override
  String get libraryImportReasonUnknown => 'Algo salió mal.';

  @override
  String librarySortTooltip({required String label}) {
    return 'Ordenar: $label';
  }

  @override
  String get libraryEmptyTitle =>
      'Tu biblioteca está lista para su primer libro';

  @override
  String get libraryEmptySubtitle =>
      'Importa algo para leer, instala un diccionario y podrás guardar palabras en unos minutos.';

  @override
  String get libraryFreeBooksLink => 'Ver libros gratis';

  @override
  String get libraryImportEpub => 'Importar EPUB';

  @override
  String get libraryImportManga => 'Importar Manga';

  @override
  String get libraryGetDictionaries => 'Obtener diccionarios';

  @override
  String get libraryContinueReading => 'Seguir leyendo';

  @override
  String get libraryRestoreBackup => 'Restaurar copia de seguridad';

  @override
  String get librarySupportedMediaTitle => 'Medios compatibles';

  @override
  String get libraryEpubBooksTitle => 'Libros EPUB';

  @override
  String get libraryEpubBooksDescription =>
      'Se admiten archivos .epub estándar. Toca el botón + y selecciona \"Importar EPUB\" para añadir uno desde tu dispositivo.';

  @override
  String get libraryMokuroTitle => 'Manga Mokuro';

  @override
  String get libraryMokuroDescription =>
      'Importa manga seleccionando una carpeta y luego eligiendo un archivo .mokuro o .html. Las imágenes de las páginas se cargan desde otra carpeta con el mismo nombre.';

  @override
  String get libraryMokuroFormatDescription =>
      'El archivo .mokuro es generado por la herramienta mokuro, que realiza OCR en las páginas del manga para extraer texto japonés.';

  @override
  String get libraryLearnHowToCreateMokuroFiles =>
      'Aprende a crear archivos .mokuro';

  @override
  String get librarySortBy => 'Ordenar por';

  @override
  String get librarySortDateImported => 'Fecha de importación';

  @override
  String get librarySortRecentlyRead => 'Leído recientemente';

  @override
  String get librarySortAlphabetical => 'Alfabético';

  @override
  String get libraryImportTitle => 'Importar';

  @override
  String get libraryImportEpubSubtitle => 'Importar un archivo EPUB';

  @override
  String get libraryLargeImportWarnTitle => 'Libro grande';

  @override
  String libraryLargeImportWarnBody({required int sizeMb}) {
    return 'El libro seleccionado más grande ocupa $sizeMb MB. Este dispositivo tiene memoria limitada, por lo que los libros muy grandes podrían no abrirse en el lector. ¿Importar de todos modos?';
  }

  @override
  String get libraryLargeImportWarnAction => 'Importar de todos modos';

  @override
  String get libraryFileNameTooLong =>
      'El nombre de un archivo es demasiado largo para abrirlo. Cámbiale el nombre por uno más corto e inténtalo de nuevo.';

  @override
  String get libraryImportMangaSubtitle =>
      'Elegir un archivo de manga o una carpeta Mokuro';

  @override
  String get libraryImportPdf => 'Importar PDF';

  @override
  String get libraryImportPdfSubtitle => 'Importar un archivo PDF';

  @override
  String get pdfScannedTitle => 'Este PDF parece escaneado';

  @override
  String pdfScannedBody({required String title}) {
    return 'Mekuru no encuentra texto que leer en \"$title\": sus páginas son imágenes, como en un escaneo, así que todavía no puedes tocar sus palabras. Aun así, puedes leerlo página a página.\n\nLos PDF hechos con texto, como la mayoría de los libros electrónicos, funcionan directamente. En los escaneados, el OCR (una función Pro) puede reconocer el texto para que puedas tocar las palabras.';
  }

  @override
  String libraryImportFromServer({required String serverName}) {
    return 'Descargar de $serverName';
  }

  @override
  String get libraryImportMangaTitle => 'Importar Manga';

  @override
  String get libraryImportMangaDescription =>
      'Elige si quieres importar un archivo de manga (CBZ, CBR, ZIP o RAR) o una carpeta exportada por Mokuro.';

  @override
  String get libraryImportMokuroFolder => 'Carpeta Mokuro';

  @override
  String get libraryImportMokuroFolderSubtitle =>
      'Elige una carpeta con archivos .mokuro o .html y sus carpetas de imágenes o archivos comprimidos. También se buscan las subcarpetas.';

  @override
  String get libraryWhatIsMokuro => '¿Qué es Mokuro?';

  @override
  String get libraryImportCbzArchive => 'Archivo de manga';

  @override
  String get libraryImportCbzArchiveSubtitle =>
      'Importar un archivo .cbz, .cbr, .zip o .rar con páginas de manga';

  @override
  String get libraryImportedWithoutOcrMessage =>
      'Importado sin OCR. Para obtener superposiciones de texto, importa una salida OCR externa (por ejemplo, .mokuro).';

  @override
  String get libraryCouldNotOpenMokuroProjectPage =>
      'No se pudo abrir la página del proyecto Mokuro.';

  @override
  String get libraryNoMangaManifestFound =>
      'No se encontraron archivos .mokuro ni .html en la carpeta seleccionada ni en sus subcarpetas.';

  @override
  String get librarySelectedFolder => 'Carpeta seleccionada';

  @override
  String libraryMangaFilesFound({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos de manga encontrados',
      one: '$count archivo de manga encontrado',
    );
    return '$_temp0';
  }

  @override
  String get dictionarySearchHint => 'Buscar en kanji, kana o romaji...';

  @override
  String get dictionaryNoDictionariesTitle =>
      'No se han importado diccionarios';

  @override
  String get dictionaryNoDictionariesSubtitle =>
      'Instala el paquete inicial o importa tus propios diccionarios Yomitan para empezar a buscar.';

  @override
  String get dictionaryRecommendedStarterPack => 'Paquete inicial recomendado';

  @override
  String get dictionaryNoEnabledTitle => 'Tus diccionarios están desactivados';

  @override
  String get dictionaryNoEnabledSubtitle =>
      'Activa al menos un diccionario para poder hacer búsquedas, o instala el paquete inicial recomendado.';

  @override
  String get dictionaryEnableDictionaries => 'Activar diccionarios';

  @override
  String get dictionaryStarterPack => 'Paquete inicial';

  @override
  String get dictionaryNoResultsFound => 'No se encontraron resultados.';

  @override
  String get dictionarySearchForAWord => 'Buscar una palabra';

  @override
  String get dictionarySearchForAWordSubtitle =>
      'Escribe en kanji, hiragana, katakana o romaji';

  @override
  String get dictionaryRecent => 'Reciente';

  @override
  String dictionarySavedWord({required String expression}) {
    return '\"$expression\" guardada';
  }

  @override
  String get dictionaryWordAlreadyExistsInVocab =>
      'La palabra ya existe en la lista de vocabulario';

  @override
  String dictionaryCopiedWord({required String expression}) {
    return 'Copiado \"$expression\"';
  }

  @override
  String get dictionaryWordAlreadyExistsInAnki =>
      'La palabra ya existe en el mazo predeterminado';

  @override
  String dictionaryAddedToAnki({required String expression}) {
    return 'Añadido \"$expression\" a Anki';
  }

  @override
  String dictionarySentToAnkiMobile({required String expression}) {
    return 'Enviado \"$expression\" a AnkiMobile';
  }

  @override
  String get dictionaryCopyTooltip => 'Copiar';

  @override
  String get dictionaryAlreadyInAnkiTooltip =>
      'Ya está en el mazo predeterminado de Anki. Mantén pulsado para agregar de todas formas';

  @override
  String get dictionaryCheckingAnkiTooltip =>
      'Comprobando el mazo predeterminado de Anki';

  @override
  String dictionarySendToAnkiTooltip({required String app}) {
    return 'Enviar a $app';
  }

  @override
  String get dictionaryAlreadyInVocabTooltip =>
      'Ya está en la lista de vocabulario';

  @override
  String get dictionarySaveToVocabularyTooltip => 'Guardar en Vocabulario';

  @override
  String get dictionaryVeryCommon => 'Muy común';

  @override
  String get dictionaryCommon => 'Común';

  @override
  String get dictionaryUncommon => 'Poco común';

  @override
  String get dictionaryRare => 'Infrecuente';

  @override
  String get dictionaryOnyomiLabel => 'Onyomi: ';

  @override
  String get dictionaryKunyomiLabel => 'Kunyomi: ';

  @override
  String dictionaryKanjiStrokeCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trazos',
      one: '$count trazo',
    );
    return '$_temp0';
  }

  @override
  String get dictionaryAnimateStrokeOrderTooltip =>
      'Animar el orden de los trazos';

  @override
  String get vocabularySearchSavedWordsHint => 'Buscar palabras guardadas';

  @override
  String get vocabularyExportCsvTooltip => 'Exportar CSV';

  @override
  String get vocabularyEmptyTitle => 'Aún no hay palabras guardadas';

  @override
  String get vocabularyEmptySubtitle =>
      'Guarda palabras desde búsquedas en el diccionario o mientras lees, y aparecerán aquí junto con el contexto.';

  @override
  String vocabularyNoMatches({required String query}) {
    return 'No hay coincidencias para \"$query\"';
  }

  @override
  String get vocabularyNoMatchesSubtitle =>
      'Prueba con la expresión, la lectura o parte de una definición.';

  @override
  String vocabularySelectedCount({required int count}) {
    return '$count seleccionadas';
  }

  @override
  String get vocabularyDeselectAllTooltip => 'Deseleccionar todas';

  @override
  String get vocabularySelectAllTooltip => 'Seleccionar todas';

  @override
  String get vocabularyExportSelectedTooltip => 'Exportar seleccionadas';

  @override
  String get vocabularyCsvExported => 'CSV exportado';

  @override
  String get vocabularyNoDefinition => 'Sin definición';

  @override
  String get vocabularyContextLabel => 'Contexto:';

  @override
  String vocabularyAddedOn({required String date}) {
    return 'Añadido: $date';
  }

  @override
  String get vocabularyTabSaved => 'Guardadas';

  @override
  String get vocabularyTabLookedUp => 'Consultadas';

  @override
  String get vocabularySearchLookedUpHint => 'Buscar palabras consultadas';

  @override
  String vocabularyLookedUpTimes({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Consultada $count veces',
      one: 'Consultada una vez',
    );
    return '$_temp0';
  }

  @override
  String get vocabularySortMostLookedUp => 'Más consultadas';

  @override
  String get vocabularyHistoryEmptyTitle => 'Aún no hay consultas';

  @override
  String get vocabularyHistoryEmptySubtitle =>
      'Aquí aparecen las palabras que tocas mientras lees, para que puedas volver a encontrarlas y guardar las que quieras aprender.';

  @override
  String get vocabularyClearHistory => 'Borrar historial';

  @override
  String get vocabularyClearHistoryBody =>
      'Se quitarán de la lista todas las palabras consultadas. Tus palabras guardadas se conservan.';

  @override
  String vocabularyDeletedWord({required String expression}) {
    return '\"$expression\" eliminado';
  }

  @override
  String ocrPagesProgress({required int completed, required int total}) {
    return '$completed/$total páginas';
  }

  @override
  String ocrEtaSecondsRemaining({required int seconds}) {
    return '~${seconds}s restantes';
  }

  @override
  String ocrEtaMinutesRemaining({required int minutes}) {
    return '~$minutes min restantes';
  }

  @override
  String ocrEtaHoursMinutesRemaining({
    required int hours,
    required int minutes,
  }) {
    return '~${hours}h ${minutes}m restantes';
  }

  @override
  String get ocrPaused => 'OCR en pausa';

  @override
  String get ocrComplete => 'OCR completo';

  @override
  String get ocrFailed => 'Error de OCR';

  @override
  String get ocrTapForDetails => 'Toca para más detalles';

  @override
  String get ocrCustomServerRequiredTitle =>
      'Servidor OCR personalizado requerido';

  @override
  String get ocrCustomServerRequiredBody =>
      'El OCR remoto de manga ahora utiliza tu propio servidor. Ve a Configuración y añade la URL de tu servidor OCR personalizado junto con la clave compartida correspondiente.';

  @override
  String get ocrCustomServerKeyRequiredTitle =>
      'Configuración de servidor personalizado requerida';

  @override
  String get ocrCustomServerKeyRequiredBody =>
      'Los servidores OCR personalizados requieren una clave compartida. Abre la configuración del servidor OCR personalizado e introduce el mismo valor de AUTH_API_KEY configurado en tu servidor.';

  @override
  String get proTitle => 'Pro';

  @override
  String get proPurchaseConfirmed => '¡Tu compra ha sido confirmada!';

  @override
  String get proUnlockOnceTitle => 'Desbloquear Pro una vez';

  @override
  String get proStatusUnlocked => 'Desbloqueado';

  @override
  String get proStatusLocked => 'Bloqueado';

  @override
  String get proUnlockDescription =>
      'Compra única para funciones avanzadas de lectura.';

  @override
  String get proRestorePurchase => 'Restaurar compra';

  @override
  String get proFeatureAutoCropTitle => 'Recorte automático';

  @override
  String get proFeatureAutoCropDescription =>
      'Recorta los márgenes vacíos de las páginas de manga después de una configuración única por libro.';

  @override
  String get proFeatureHighlightsTitle => 'Resaltados del libro';

  @override
  String get proFeatureHighlightsDescription =>
      'Guarda y revisa pasajes destacados mientras lees libros EPUB.';

  @override
  String get proFeatureLocalOcrTitle => 'OCR en el dispositivo';

  @override
  String get proFeatureLocalOcrDescription =>
      'Reconoce el texto del manga sin conexión, en tu teléfono, con el modelo manga-ocr de kha-white y Comic Text Detector. Es un trabajo pesado: la velocidad varía mucho de un teléfono a otro, y consume batería. Prueba tu dispositivo antes de comprar.';

  @override
  String get proFeatureLocalOcrDescriptionIos =>
      'Reconoce el texto del manga sin conexión, en tu dispositivo, con el reconocimiento de texto de Apple. El escaneo sigue en marcha aunque salgas de Mekuru y queda en pausa si iOS lo detiene.';

  @override
  String get proFeatureCustomOcrTitle => 'Servidor OCR personalizado';

  @override
  String get proFeatureCustomOcrDescription =>
      'Ejecuta OCR remoto de manga usando tu propio servidor y clave compartida.';

  @override
  String get proServerRepo => 'Repositorio del servidor';

  @override
  String get proActiveTitle => 'Tienes Mekuru Pro';

  @override
  String get proActiveSubtitle =>
      'Tu compra está activa en este dispositivo. Todas las funciones Pro están desbloqueadas.';

  @override
  String get proUnlock => 'Desbloquear Pro';

  @override
  String proUnlockWithPrice({required String price}) {
    return 'Desbloquear Pro $price';
  }

  @override
  String get downloadsTitle => 'Descargas';

  @override
  String get downloadsRecommendedStarterPackTitle =>
      'Paquete inicial recomendado';

  @override
  String get downloadsRecommendedStarterPackSubtitle =>
      'Instala Jitendex y datos de frecuencia de palabras juntos para una configuración más rápida.';

  @override
  String get downloadsStarterPackJmdict => 'JMdict English';

  @override
  String get downloadsStarterPackWordFrequency => 'Frecuencia de palabras';

  @override
  String downloadsStarterPackMobileDataBody({required String size}) {
    return 'Los diccionarios ocupan unos $size. Estás usando datos móviles o un punto de acceso, así que descargarlos puede consumir tu plan de datos.';
  }

  @override
  String get downloadsInstallStarterPack => 'Instalar paquete inicial';

  @override
  String get downloadsSectionDictionaries => 'Diccionarios';

  @override
  String get downloadsSectionAssets => 'Recursos';

  @override
  String downloadsDownloadingPercent({required int percent}) {
    return 'Descargando... $percent%';
  }

  @override
  String get downloadsImporting => 'Importando...';

  @override
  String get downloadsExtractingFiles => 'Extrayendo archivos...';

  @override
  String get downloadsJpdbAttribution =>
      'Datos de frecuencia de palabras de JPDB (jpdb.io), distribuidos por Kuuuube.';

  @override
  String get commonListSeparator => ', ';

  @override
  String get downloadsEdrdgAttributionSuffix =>
      ' del Electronic Dictionary Research and Development Group (EDRDG), con licencia CC BY-SA 4.0.';

  @override
  String get downloadsKanjiVgAttributionPrefix =>
      'Datos del orden de trazos de kanji de ';

  @override
  String get downloadsKanjiVgAttributionSuffix =>
      ' (Ulrich Apel), con licencia CC BY-SA 3.0.';

  @override
  String get downloadsUniDicAttributionPrefix => 'Con la tecnología de ';

  @override
  String get downloadsUniDicAttributionSuffix =>
      ' (NINJAL), distribuido bajo la triple licencia BSD/GPL/LGPL.';

  @override
  String get downloadsKanjiStrokeOrderTitle => 'Orden de los trazos de kanji';

  @override
  String downloadsKanjiStrokeOrderDownloaded({required int count}) {
    return '$count archivos de orden de trazos descargados';
  }

  @override
  String get downloadsKanjiStrokeOrderDescription =>
      'Descargar datos del orden de trazos de kanji desde KanjiVG';

  @override
  String downloadsKanjiStrokeOrderMobileDataBody({required String size}) {
    return 'Los datos del orden de trazos ocupan unos $size. Estás usando datos móviles o un punto de acceso, así que descargarlos puede consumir tu plan de datos.';
  }

  @override
  String get downloadsDeleteKanjiDataTooltip => 'Eliminar datos de kanji';

  @override
  String get downloadsDeleteKanjiDataTitle => 'Eliminar datos de kanji';

  @override
  String get downloadsDeleteKanjiDataBody =>
      '¿Eliminar todos los archivos descargados del orden de trazos de kanji? Puedes volver a descargarlos más tarde.';

  @override
  String get downloadsWordFrequencyDownloaded =>
      'Datos de frecuencia descargados';

  @override
  String get downloadsWordFrequencyDescription =>
      'Descargar datos de frecuencia de palabras para ordenar resultados de búsqueda';

  @override
  String get downloadsDeleteFrequencyDataTooltip =>
      'Eliminar datos de frecuencia';

  @override
  String get downloadsDeleteFrequencyDataTitle =>
      'Eliminar datos de frecuencia';

  @override
  String get downloadsDeleteFrequencyDataBody =>
      '¿Eliminar los datos de frecuencia de palabras? Los resultados de búsqueda ya no se ordenarán por frecuencia. Puedes volver a descargarlos más tarde.';

  @override
  String get downloadsJmdictDownloaded =>
      'Diccionario japonés-inglés descargado';

  @override
  String get downloadsJmdictDescription =>
      'Descargar diccionario japonés-inglés';

  @override
  String get downloadsDeleteJmdictTooltip => 'Eliminar JMdict';

  @override
  String get downloadsChooseJmdictVariant => 'Elegir variante de JMdict';

  @override
  String get downloadsJmdictStandardSubtitle => 'Diccionario estándar (~15 MB)';

  @override
  String get downloadsJmdictExamplesTitle => 'JMdict inglés con ejemplos';

  @override
  String get downloadsJmdictExamplesSubtitle =>
      'Incluye oraciones de ejemplo (~18 MB)';

  @override
  String get downloadsDeleteJmdictTitle => 'Eliminar JMdict';

  @override
  String get downloadsDeleteJmdictBody =>
      '¿Eliminar JMdict y todas sus entradas? Puedes volver a descargarlo más tarde.';

  @override
  String get downloadsKanjidicDownloaded => 'Diccionario de kanji descargado';

  @override
  String get downloadsKanjidicDescription => 'Descargar diccionario de kanji';

  @override
  String get downloadsDeleteKanjidicTooltip => 'Eliminar KANJIDIC';

  @override
  String get downloadsDeleteKanjidicTitle => 'Eliminar KANJIDIC';

  @override
  String get downloadsDeleteKanjidicBody =>
      '¿Eliminar KANJIDIC y todas sus entradas? Puedes volver a descargarlo más tarde.';

  @override
  String get downloadsEnhancedFuriganaTitle =>
      'Diccionario de furigana mejorado';

  @override
  String get downloadsEnhancedFuriganaInstalled =>
      'Activo. Reinicia la aplicación si los cambios no aparecen.';

  @override
  String get downloadsEnhancedFuriganaUseTitle => 'Usar diccionario mejorado';

  @override
  String get downloadsEnhancedFuriganaUseSubtitle =>
      'Esto solo afecta a la precisión de las lecturas: no muestra ni oculta el furigana. Desactívalo si dejan de funcionar los toques en las palabras; la descarga se conserva y puedes volver a activarlo cuando quieras. Reinicia la aplicación para aplicarlo.';

  @override
  String get downloadsEnhancedFuriganaDescription =>
      'Mejora la precisión de lectura del furigana generado y de las búsquedas de palabras (unas 10.000 palabras adicionales). No activa ni desactiva el furigana. 45 MB de descarga, 250 MB en el disco.';

  @override
  String get downloadsEnhancedFuriganaRemoveTooltip =>
      'Eliminar diccionario mejorado';

  @override
  String downloadsEnhancedFuriganaDownloadingPercent({required int percent}) {
    return 'Descargando diccionario mejorado... $percent%';
  }

  @override
  String get downloadsEnhancedFuriganaExtracting => 'Extrayendo...';

  @override
  String get downloadsEnhancedFuriganaConfirmRemoveTitle =>
      '¿Eliminar diccionario mejorado?';

  @override
  String get downloadsEnhancedFuriganaConfirmRemoveBody =>
      'Esto libera unos 250 MB de almacenamiento. En el próximo inicio, la aplicación usará el diccionario incluido. Podrás volver a descargarlo más tarde desde esta pantalla.';

  @override
  String get commonClear => 'Limpiar';

  @override
  String get commonShow => 'Mostrar';

  @override
  String get commonHide => 'Ocultar';

  @override
  String get commonSubmit => 'Enviar';

  @override
  String get commonLoading => 'Cargando...';

  @override
  String get commonError => 'Error';

  @override
  String get commonRestore => 'Restaurar';

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get settingsSectionGeneral => 'General';

  @override
  String get settingsAppLanguageTitle => 'Idioma de la aplicación';

  @override
  String settingsAppLanguageSystemValue({required String language}) {
    return 'Predeterminado del sistema ($language)';
  }

  @override
  String get settingsAppLanguageEnglish => 'English';

  @override
  String get settingsAppLanguageSpanish => 'Español';

  @override
  String get settingsAppLanguageIndonesian => 'Bahasa Indonesia';

  @override
  String get settingsAppLanguageJapanese => '日本語';

  @override
  String get settingsAppLanguageRussian => 'Русский';

  @override
  String get settingsAppLanguageSimplifiedChinese => '简体中文';

  @override
  String get settingsSectionAppearance => 'Apariencia';

  @override
  String get settingsSectionDictionary => 'Diccionario';

  @override
  String get settingsSectionVocabularyExport => 'Vocabulario y exportación';

  @override
  String get settingsSectionServerSync => 'Sincronización con servidores';

  @override
  String get settingsServerSyncTitle => 'Servidores de libros';

  @override
  String get settingsServerSyncSubtitle =>
      'Explora y sincroniza con Komga o Kavita';

  @override
  String get settingsSectionPro => 'Pro';

  @override
  String get settingsSectionDownloads => 'Descargas';

  @override
  String get settingsSectionBackupRestore =>
      'Copia de seguridad y restauración';

  @override
  String get settingsSectionAboutFeedback => 'Acerca de y comentarios';

  @override
  String get settingsStartupScreenTitle => 'Pantalla de inicio';

  @override
  String get settingsStartupScreenLastRead => 'Último libro leído';

  @override
  String get settingsThemeTitle => 'Tema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsThemeSystemDefault => 'Predeterminado del sistema';

  @override
  String get settingsColorThemeTitle => 'Color del tema';

  @override
  String get settingsPureBlackTitle => 'Tema oscuro negro puro';

  @override
  String get settingsPureBlackSubtitle =>
      'Para pantallas AMOLED: fondos negros en el modo oscuro y en las páginas oscuras del lector';

  @override
  String get settingsLibraryColumnsTitle => 'Columnas de la biblioteca';

  @override
  String get settingsLibraryColumnsAuto => 'Automático';

  @override
  String get settingsColorThemeMekuruRed => 'Rojo Mekuru';

  @override
  String get settingsColorThemeIndigo => 'Índigo';

  @override
  String get settingsColorThemeTeal => 'Verde azulado';

  @override
  String get settingsColorThemeDeepPurple => 'Púrpura intenso';

  @override
  String get settingsColorThemeBlue => 'Azul';

  @override
  String get settingsColorThemeGreen => 'Verde';

  @override
  String get settingsColorThemeOrange => 'Naranja';

  @override
  String get settingsColorThemePink => 'Rosa';

  @override
  String get settingsColorThemeBlueGrey => 'Gris azul';

  @override
  String get settingsFontSizeTitle => 'Tamaño de fuente';

  @override
  String settingsPointsValue({required int points}) {
    return '$points pt';
  }

  @override
  String get settingsColorModeTitle => 'Modo de color';

  @override
  String get settingsColorModeNormal => 'Normal';

  @override
  String get settingsColorModeSepia => 'Sepia';

  @override
  String get settingsColorModeDark => 'Oscuro';

  @override
  String get settingsFontFamilyTitle => 'Fuente';

  @override
  String get settingsFontFamilyBook => 'Del libro';

  @override
  String get settingsFontFamilyMincho => 'Mincho';

  @override
  String get settingsFontFamilyGothic => 'Gótica';

  @override
  String get settingsFontAdd => 'Añadir fuente…';

  @override
  String get settingsFontAddNotAFont => 'Este archivo no es una fuente.';

  @override
  String get settingsFontAddCollection =>
      'No se admiten colecciones de fuentes (.ttc). Elige un archivo .ttf u .otf.';

  @override
  String get settingsFontAddTooLarge =>
      'Esta fuente es demasiado grande (más de 29,99 MB).';

  @override
  String get settingsFontAddFailed => 'No se pudo añadir esta fuente.';

  @override
  String get settingsFontRemoveTooltip => 'Quitar fuente';

  @override
  String get settingsFontRemoveTitle => '¿Quitar fuente?';

  @override
  String settingsFontRemoveBody({required String name}) {
    return '“$name” se quitará de Mekuru. El archivo desde el que la añadiste no se modifica.';
  }

  @override
  String get settingsSepiaIntensityTitle => 'Intensidad de sepia';

  @override
  String get settingsKeepScreenOnTitle => 'Mantener pantalla encendida';

  @override
  String get settingsKeepScreenOnSubtitle =>
      'Evitar que la pantalla se apague mientras lees';

  @override
  String settingsHorizontalMarginValue({required int pixels}) {
    return 'Margen horizontal: ${pixels}px';
  }

  @override
  String settingsVerticalMarginValue({required int pixels}) {
    return 'Margen vertical: ${pixels}px';
  }

  @override
  String get settingsLineSpacingTitle => 'Interlineado';

  @override
  String get settingsLetterSpacingTitle => 'Espaciado entre letras';

  @override
  String get settingsSpacingBook => 'Del libro';

  @override
  String settingsLineSpacingValue({required double value}) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String valueString = valueNumberFormat.format(value);

    return '$valueString';
  }

  @override
  String settingsLetterSpacingValue({required int percent}) {
    return '+$percent%';
  }

  @override
  String get settingsSwipeSensitivityTitle => 'Sensibilidad del deslizamiento';

  @override
  String settingsPercentValue({required int percent}) {
    return '$percent%';
  }

  @override
  String get settingsSwipeSensitivityHint =>
      'Más bajo = menos movimiento de dedo para deslizar';

  @override
  String get settingsManageDictionariesSubtitle =>
      'Importar, reordenar, activar/desactivar';

  @override
  String get settingsLookupFontSizeTitle => 'Tamaño de fuente para búsquedas';

  @override
  String get settingsFilterRomanLetterEntriesTitle =>
      'Ocultar palabras inglesas como entrada';

  @override
  String get settingsFilterRomanLetterEntriesSubtitle =>
      'Busca \"dog\" y verás 犬, no la palabra inglesa \"dog\"';

  @override
  String get settingsAutoFocusSearchTitle => 'Búsqueda con autoenfoque';

  @override
  String get settingsAutoFocusSearchSubtitle =>
      'Abrir el teclado al seleccionar la pestaña del diccionario';

  @override
  String settingsAnkiDroidIntegrationTitle({required String app}) {
    return 'Integración con $app';
  }

  @override
  String get settingsAnkiDroidIntegrationSubtitle =>
      'Configura el tipo de nota, mazo y asignación de campos';

  @override
  String get settingsProUnavailableSubtitle =>
      'Los servicios Pro no están disponibles temporalmente.';

  @override
  String get settingsProSubtitle =>
      'Desbloquea recorte automático, resaltados de libros y OCR de manga';

  @override
  String get settingsWhiteThresholdTitle => 'Umbral de blanco';

  @override
  String settingsWhiteThresholdSubtitle({required int threshold}) {
    return '$threshold (valores más bajos ignoran más artefactos casi blancos)';
  }

  @override
  String get settingsCustomOcrServerTitle => 'Servidor OCR personalizado';

  @override
  String get settingsCustomOcrServerNotConfigured =>
      'No configurado. Añade la URL de tu servidor y la clave compartida.';

  @override
  String settingsCustomOcrServerConfigured({required String url}) {
    return '$url\nUsa la misma clave compartida configurada en tu servidor.';
  }

  @override
  String get settingsCustomOcrServerUrlLabel => 'URL del servidor';

  @override
  String get settingsCustomOcrServerUrlHint => 'http://192.168.1.100:8000';

  @override
  String get settingsCustomOcrServerLearnHow =>
      'Aprende cómo ejecutar tu propio servidor';

  @override
  String get settingsCustomOcrServerTestAction => 'Probar conexión';

  @override
  String get settingsCustomOcrServerTesting => 'Probando conexión...';

  @override
  String settingsCustomOcrServerHealthy({required String status}) {
    return 'Conectado. /health devolvió el estado: $status.';
  }

  @override
  String get settingsCustomOcrServerKeyLabel =>
      'Clave compartida personalizada';

  @override
  String get settingsCustomOcrServerKeyHint => 'AUTH_API_KEY requerido';

  @override
  String get settingsCustomOcrServerDescription =>
      'Introduce el mismo AUTH_API_KEY compartido que utiliza tu servidor OCR. Mekuru lo envía como Authorization: Bearer <key> para solicitudes de OCR remoto de manga.';

  @override
  String get settingsCustomOcrServerUrlRequired =>
      'Introduce la URL de tu servidor.';

  @override
  String get settingsCustomOcrServerUrlInvalid =>
      'Introduce una URL completa del servidor http:// o https://.';

  @override
  String get settingsCustomOcrServerUrlSpacesOrSymbols =>
      'Quita los espacios y símbolos como < > de la dirección del servidor.';

  @override
  String get settingsCustomOcrServerAllowSelfSigned =>
      'Aceptar certificado autofirmado';

  @override
  String get settingsCustomOcrServerAllowSelfSignedSubtitle =>
      'Para un servidor https:// con su propio certificado. Mekuru aceptará cualquier certificado que presente este servidor.';

  @override
  String get settingsCustomOcrServerKeyRequired =>
      'Se requiere una clave compartida para servidores personalizados.';

  @override
  String get settingsDownloadsSubtitle => 'Diccionarios, datos de kanji y más';

  @override
  String get settingsBackupRestoreTitle => 'Copia de seguridad y restaurar';

  @override
  String get settingsBackupRestoreSubtitle =>
      'Haz copias de seguridad y restaura tus datos';

  @override
  String get settingsSendFeedbackSubtitle =>
      'Informa de un error o sugiere una función';

  @override
  String get settingsFeedbackThanks => '¡Gracias por tu comentario!';

  @override
  String get settingsFeedbackFailed =>
      'Error al enviar el comentario. Por favor, inténtalo de nuevo.';

  @override
  String get settingsRateMekuruTitle => 'Valorar Mekuru';

  @override
  String get settingsRateMekuruSubtitle => '¿Te gusta Mekuru? Deja una reseña';

  @override
  String get settingsDocumentationTitle => 'Documentación';

  @override
  String get settingsDocumentationSubtitle => 'Guías y artículos explicativos';

  @override
  String get settingsAboutMekuruTitle => 'Acerca de Mekuru';

  @override
  String get settingsAboutMekuruSubtitle => 'Versión, licencias y más';

  @override
  String get feedbackTitle => 'Enviar comentarios';

  @override
  String get feedbackNameLabel => 'Nombre';

  @override
  String get feedbackNameHint => 'Tu nombre';

  @override
  String get feedbackEmailLabel => 'Correo electrónico';

  @override
  String get feedbackEmailHint => 'tu@email.com';

  @override
  String get feedbackMessageLabel => 'Mensaje';

  @override
  String get feedbackRequired => '(obligatorio)';

  @override
  String get feedbackMessageHint => 'Describe tu error o sugerencia...';

  @override
  String get feedbackMessageRequiredError => 'Por favor, introduce un mensaje';

  @override
  String get backupTitle => 'Copia de seguridad y restauración';

  @override
  String get backupSectionBackup => 'Copia de datos de lectura';

  @override
  String get backupCreateNowTitle => 'Crear copia de datos de lectura';

  @override
  String get backupCreateNowSubtitle =>
      'Guarda tu configuración, progreso de lectura, marcadores, resaltados, vocabulario y estadísticas en un pequeño archivo .mekuru. No incluye libros, manga ni diccionarios.';

  @override
  String get backupExportTitle =>
      'Exportar copia de datos de lectura (.mekuru)';

  @override
  String get backupExportSubtitle =>
      'Guarda la copia de datos de lectura más reciente en el archivo que elijas.';

  @override
  String get backupScopeNoteTitle => 'Dos tipos de copia de seguridad';

  @override
  String get backupScopeNoteBody =>
      'Copia de datos de lectura (.mekuru): un archivo pequeño con tu configuración, el orden de los diccionarios, marcadores, resaltados, vocabulario y estadísticas de lectura. Al importarla, se fusiona con lo que ya hay en Mekuru. Copia completa (.zip): todo, incluidos tus libros, manga y diccionarios. Al restaurarla, se reemplaza todo lo que hay en Mekuru en este dispositivo.';

  @override
  String get backupScopeNoteRestore =>
      'Después de importar los datos de lectura, vuelve a importar el mismo contenido EPUB o manga y su historial volverá. El historial de tiempo de lectura solo se restaura si este dispositivo aún no tiene ninguno; las estadísticas de vocabulario se fusionan con las existentes. La configuración de diccionarios coincidente se puede aplicar más tarde desde el Gestor de diccionarios.';

  @override
  String get backupAutoBackupIntervalTitle => 'Intervalo de copia automática';

  @override
  String get backupIntervalOff => 'Desactivado';

  @override
  String get backupIntervalDaily => 'Diario';

  @override
  String get backupIntervalWeekly => 'Semanal';

  @override
  String get backupImportFileTitle => 'Importar datos de lectura (.mekuru)';

  @override
  String get backupImportFileSubtitle =>
      'Fusiona la configuración, el progreso, los marcadores, los resaltados y el vocabulario de un archivo .mekuru con los de Mekuru. Vuelve a importar el mismo contenido EPUB o manga para recuperar su historial.';

  @override
  String get backupSectionHistory => 'Historial de copias de datos de lectura';

  @override
  String get backupNoBackupsYet => 'Aún no hay copias de datos de lectura';

  @override
  String get backupCreatedSuccess => 'Copia de datos de lectura creada';

  @override
  String get backupNoBackupsToExport =>
      'No hay copias de datos de lectura para exportar. Crea una primero.';

  @override
  String get backupExportedSuccess => 'Copia de datos de lectura exportada';

  @override
  String get backupInvalidFile =>
      'Selecciona un archivo de copia de datos de lectura .mekuru.';

  @override
  String backupBooksUpdatedFromBackup({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros actualizados desde la copia de seguridad',
      one: '$count libro actualizado desde la copia de seguridad',
    );
    return '$_temp0';
  }

  @override
  String get backupConflictDialogTitle => 'Libros en conflicto';

  @override
  String get backupConflictDialogBody =>
      'Los siguientes libros ya tienen datos de lectura. Selecciona cuáles sobrescribir con los datos de la copia de seguridad:';

  @override
  String backupConflictInBackup({required String progress}) {
    return 'En la copia: $progress';
  }

  @override
  String backupConflictOnDevice({required String progress}) {
    return 'En este dispositivo: $progress';
  }

  @override
  String get backupConflictSkipAll => 'Omitir todo';

  @override
  String backupConflictOverwriteSelected({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sobrescribir $count',
      one: 'Sobrescribir $count',
    );
    return '$_temp0';
  }

  @override
  String get backupBookTypeEpub => 'EPUB';

  @override
  String get backupBookTypeManga => 'Manga';

  @override
  String get backupRestoreSummarySettingsRestored => 'Ajustes restaurados';

  @override
  String get backupRestoreSummarySettingsPartial =>
      'Algunos ajustes no se pudieron restaurar';

  @override
  String backupRestoreSummaryWords({required int added, required int skipped}) {
    return '$added palabras añadidas, $skipped omitidas';
  }

  @override
  String backupRestoreSummaryBooksRestored({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros restaurados',
      one: '$count libro restaurado',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreSummaryBooksPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count libros están esperando que se vuelva a importar el mismo contenido EPUB o manga',
      one:
          '$count libro está esperando que se vuelva a importar el mismo contenido EPUB o manga',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreComplete => 'Restauración completada';

  @override
  String get backupRestoreDialogTitle => '¿Importar datos de lectura?';

  @override
  String backupRestoreDialogBody({required String fileName}) {
    return 'Esto fusiona la configuración y los datos de lectura de $fileName con los de Mekuru: marcadores, resaltados, listas de vocabulario y progreso. No restaura archivos de libros, manga ni diccionarios. Después de importar, vuelve a importar el mismo contenido EPUB o manga para recuperar su historial. El historial de tiempo de lectura solo se restaura si este dispositivo aún no tiene ninguno; las estadísticas de vocabulario se fusionan con las existentes. Tu configuración actual será sobrescrita.';
  }

  @override
  String get backupQueueDictionaryPreferencesTitle =>
      'Poner en cola los ajustes de diccionarios de esta copia';

  @override
  String get backupQueueDictionaryPreferencesBody =>
      'Podrás aplicar más tarde el orden y el estado de activación de los diccionarios coincidentes desde el Gestor de diccionarios.';

  @override
  String backupRestoreSummaryDictionaryPreferencesQueued({
    required int matching,
    required int missing,
  }) {
    return 'Ajustes de diccionarios en cola: $matching listos para aplicar, $missing no encontrados y se omitirán';
  }

  @override
  String get backupRestoreSummaryDictionaryPreferencesSkipped =>
      'Los ajustes de diccionarios no se pusieron en cola';

  @override
  String get backupDeleteDialogTitle => '¿Eliminar copia de seguridad?';

  @override
  String backupDeleteDialogBody({required String fileName}) {
    return '¿Eliminar $fileName? Esta acción no se puede deshacer.';
  }

  @override
  String get backupHistoryTypeAuto => 'Copia de seguridad automática';

  @override
  String get backupHistoryTypeManual => 'Copia de seguridad manual';

  @override
  String get readerDismiss => 'Cerrar';

  @override
  String get readerLoadTimeout =>
      'El lector tardó demasiado en cargar. Toca reintentar para volver a intentarlo.';

  @override
  String get readerStorageFullPlaceNotSaved =>
      'Este dispositivo se ha quedado sin espacio, así que Mekuru no puede guardar tu posición de lectura en este libro hasta que liberes algo de espacio.';

  @override
  String get readerUserFontFailed =>
      'No se pudo cargar esta fuente; se muestra la fuente del libro.';

  @override
  String get readerVerticalTextNonNativeWarning =>
      'Este libro no fue originalmente formateado para texto vertical. Puede haber problemas de visualización.';

  @override
  String get readerHorizontalTextNonNativeWarning =>
      'Este libro fue originalmente formateado para texto vertical. Puede haber problemas de visualización en modo horizontal.';

  @override
  String get readerBookmarkRemoved => 'Marcador eliminado';

  @override
  String get readerDictionaryLoading =>
      'El diccionario aún se está cargando: inténtalo de nuevo en un momento.';

  @override
  String get readerDictionaryUnavailable =>
      'No se pudo cargar el diccionario. Reinicia la aplicación para volver a intentarlo.';

  @override
  String get readerPageBookmarked => 'Página marcada';

  @override
  String get readerTableOfContents => 'Tabla de contenido';

  @override
  String get readerRemoveBookmarkTooltip => 'Eliminar marcador';

  @override
  String get readerBookmarkPageTooltip => 'Marcar página';

  @override
  String get readerViewBookmarksTooltip => 'Ver marcadores';

  @override
  String get readerHighlightsTooltip => 'Destacados';

  @override
  String get readerQuickSettings => 'Ajustes rápidos';

  @override
  String get readerBrightnessFollowSystem => 'Seguir el brillo del sistema';

  @override
  String get readerBrightnessTitle => 'Brillo';

  @override
  String get readerSettingsSectionDisplay => 'Pantalla';

  @override
  String get readerSettingsSectionBehavior => 'Comportamiento';

  @override
  String get readerFuriganaTitle => 'Furigana';

  @override
  String get readerFuriganaOff => 'Desactivado';

  @override
  String get readerFuriganaBook => 'Libro';

  @override
  String get readerFuriganaAllKanji => 'Todos los kanji';

  @override
  String get readerFuriganaAboveLevel => 'JLPT';

  @override
  String get readerFuriganaJlptLevelTitle => 'Furigana para kanji superiores a';

  @override
  String get readerSmallKanaFuriganaTitle => 'Kana pequeños en el furigana';

  @override
  String get readerSmallKanaFuriganaSubtitle => 'Muestra いっしょ, no いつしよ';

  @override
  String get readerSmallKanaFuriganaInfo =>
      'Algunos libros antiguos imprimen el furigana con kana de tamaño normal, así que 一緒 se lee いつしよ. Con esta opción activada, Mekuru muestra いっしょ cuando su propia lectura de la palabra coincide. El archivo del libro no cambia.';

  @override
  String get readerAllSettingsTooltip => 'Todos los ajustes';

  @override
  String get mangaSettingsSectionReading => 'Lectura';

  @override
  String get mangaSettingsSectionImage => 'Imagen';

  @override
  String get mangaSettingsSectionLookup => 'Búsqueda';

  @override
  String get mangaViewModeTitle => 'Modo de visualización';

  @override
  String get readerAnimationsTitle => 'Animaciones';

  @override
  String get readerAnimationsSubtitle =>
      'Desactívalas en pantallas de tinta electrónica';

  @override
  String get settingsReadingTitle => 'Ajustes del lector';

  @override
  String get settingsSectionReading => 'Lectura';

  @override
  String get settingsReadingSubtitle =>
      'Tamaño del texto, colores, márgenes y ajustes predeterminados de manga';

  @override
  String get settingsReadingSectionShared => 'Todos los libros';

  @override
  String get settingsReadingSectionEpub => 'EPUB';

  @override
  String get settingsReadingSectionManga => 'Manga';

  @override
  String get settingsReadingEpubSubtitle =>
      'Texto, página, furigana y controles';

  @override
  String get settingsReadingMangaSubtitle =>
      'Modo de visualización, fondo y paso de página';

  @override
  String get settingsReadingLookupTitle => 'Hoja del diccionario';

  @override
  String get settingsReadingLookupSubtitle =>
      'Tamaño del texto y transparencia';

  @override
  String get settingsReadingBothTitle => 'Ambos lectores';

  @override
  String get settingsReadingBothSubtitle =>
      'Pantalla, animaciones y botones de volumen';

  @override
  String get settingsReadingBothSubtitleIos => 'Pantalla y animaciones';

  @override
  String get settingsReadingHeaderText => 'Texto';

  @override
  String get settingsReadingHeaderPage => 'Página';

  @override
  String get settingsReadingHeaderControls => 'Controles';

  @override
  String get settingsReadingHeaderDefaults => 'Valores predeterminados';

  @override
  String get settingsReadingMangaDefaultsHint =>
      'Un manga conserva su propia opción cuando la eliges mientras lo lees.';

  @override
  String get readerVerticalTextTitle => 'Texto vertical';

  @override
  String get readerSplitVerticalTextTitle => 'Dividir texto vertical';

  @override
  String get readerSplitVerticalTextSubtitle =>
      'Mostrar dos bloques de texto apilados por página';

  @override
  String get readerTwoPageTitle => 'Dos páginas en pantallas anchas';

  @override
  String get readerScrollViewTitle => 'Vista de desplazamiento';

  @override
  String get readerScrollViewSubtitle =>
      'Desliza por cada capítulo en lugar de pasar páginas';

  @override
  String get readerThisBook => 'Este libro';

  @override
  String get readerReadingDirectionTitle => 'Dirección de lectura';

  @override
  String get readerReadingDirectionRtl => 'De derecha a izquierda';

  @override
  String get readerReadingDirectionLtr => 'De izquierda a derecha';

  @override
  String get readerDisableLinksTitle => 'Desactivar enlaces';

  @override
  String get readerDisableLinksSubtitle =>
      'Toca el texto enlazado para buscar palabras en lugar de navegar';

  @override
  String get readerHighlightSelectionTooltip => 'Resaltar selección';

  @override
  String get commonCopy => 'Copiar';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonNotSelected => 'No seleccionado';

  @override
  String get commonUnknown => 'Desconocido';

  @override
  String get commonRename => 'Renombrar';

  @override
  String get commonTitleLabel => 'Título';

  @override
  String get libraryBookmarksTitle => 'Marcadores';

  @override
  String get libraryChangeCoverAction => 'Cambiar portada';

  @override
  String get libraryExportFuriganaTitle => 'Exportar como EPUB';

  @override
  String get libraryExportFuriganaDialogTitle =>
      'Furigana en el libro exportado';

  @override
  String get libraryExportFuriganaMatchBook => 'Como en el original';

  @override
  String get libraryExportFuriganaAboveLevel =>
      'Kanji por encima del nivel JLPT';

  @override
  String get libraryExportFuriganaNone => 'Ninguno (eliminar el existente)';

  @override
  String get libraryExportFuriganaAction => 'Exportar';

  @override
  String get libraryExportFuriganaProgress => 'Preparando EPUB…';

  @override
  String get libraryExportFuriganaDone => 'EPUB exportado';

  @override
  String get libraryExportFuriganaUnavailable =>
      'El motor de furigana no está disponible: inténtalo de nuevo en un momento';

  @override
  String get libraryConvertToMangaTitle => 'Convertir a manga';

  @override
  String get libraryConvertToMangaSubtitle =>
      'Para EPUB de manga donde cada página es una imagen';

  @override
  String get libraryConvertToMangaConfirmTitle => '¿Convertir a manga?';

  @override
  String get libraryConvertToMangaConfirmBody =>
      'Después, el libro se abre en el lector de manga, pero las consultas al tocar no funcionarán hasta que sus páginas tengan OCR: ejecuta el OCR desde el menú del libro con el servidor autoalojado de Mekuru Pro, o exporta el libro como CBZ y procésalo con mokuro. La copia EPUB guardada en la app se elimina y la posición de lectura se restablece. Para deshacerlo, vuelve a importar el archivo original.';

  @override
  String get libraryConvertToMangaAction => 'Convertir';

  @override
  String get libraryConvertToMangaProgress => 'Convirtiendo…';

  @override
  String get libraryConvertToMangaDone => 'Convertido a manga';

  @override
  String get libraryConvertToMangaNotEligible =>
      'Este EPUB no parece un manga: sus páginas no son imágenes individuales';

  @override
  String get libraryExportCbzTitle => 'Exportar como CBZ';

  @override
  String get libraryExportCbzSubtitle =>
      'Comparte las imágenes de las páginas como un archivo de cómic';

  @override
  String get libraryExportCbzProgress => 'Preparando CBZ…';

  @override
  String get libraryExportCbzDone => 'CBZ exportado';

  @override
  String get libraryExportCbzEmpty => 'No hay páginas que exportar';

  @override
  String get libraryExportCbzSafUnsupported =>
      'Las imágenes de este libro están guardadas fuera de la app, así que no se puede exportar';

  @override
  String get libraryFolderEmpty =>
      'Aún no hay libros aquí. Mantén pulsado un libro de tu biblioteca y elige \"Añadir a colección\".';

  @override
  String get librarySelectTooltip => 'Seleccionar';

  @override
  String librarySelectedCount({required int count}) {
    return '$count seleccionados';
  }

  @override
  String get librarySelectAllTooltip => 'Seleccionar todos';

  @override
  String get libraryDeselectAllTooltip => 'Deseleccionar todos';

  @override
  String get libraryRemoveFromFolderAction => 'Quitar de esta colección';

  @override
  String get commonAdd => 'Añadir';

  @override
  String get libraryAddToCollectionAction => 'Añadir a colección';

  @override
  String get libraryAddToFavorites => 'Añadir a favoritos';

  @override
  String get libraryRemoveFromFavorites => 'Quitar de favoritos';

  @override
  String get libraryFavoriteBadge => 'Favorito';

  @override
  String get libraryNewCollectionAction => 'Nueva colección';

  @override
  String get libraryCollectionNameLabel => 'Nombre';

  @override
  String get libraryRenameCollectionTitle => 'Renombrar colección';

  @override
  String get libraryDeleteCollectionConfirmTitle => '¿Eliminar colección?';

  @override
  String libraryDeleteCollectionConfirmBody({required String name}) {
    return 'Se eliminará \"$name\". Los libros permanecerán en tu biblioteca.';
  }

  @override
  String libraryRemoveFromFolderConfirmTitle({required int count}) {
    return '¿Quitar $count libros de esta colección?';
  }

  @override
  String get libraryRemoveFromFolderConfirmBody =>
      'Los libros permanecerán en tu biblioteca.';

  @override
  String get commonRemove => 'Quitar';

  @override
  String get libraryRenameBookTitle => 'Renombrar libro';

  @override
  String get libraryDeleteBookTitle => 'Eliminar libro';

  @override
  String libraryDeleteBookBody({required String title}) {
    return '¿Eliminar \"$title\" de tu biblioteca?';
  }

  @override
  String get dictionaryManagerTitle => 'Gestor de diccionarios';

  @override
  String get dictionaryManagerImportTooltip => 'Importar diccionario';

  @override
  String get dictionaryManagerEmptySubtitle =>
      'Toca + para importar un diccionario Yomitan (.zip)\no una colección (.json)';

  @override
  String get dictionaryManagerBrowseDownloads => 'Explorar descargas';

  @override
  String get dictionaryManagerBrowseDownloadsCaption =>
      'Descarga diccionarios y otros recursos';

  @override
  String dictionaryManagerImportedOn({required String date}) {
    return 'Importado el $date';
  }

  @override
  String get dictionaryManagerSupportedFormatsTitle => 'Formatos compatibles';

  @override
  String get dictionaryManagerSupportedFormatsYomitan =>
      'Diccionario Yomitan (.zip)\nSe admite cualquier diccionario que pueda importarse en Yomitan. Estos son archivos .zip que contienen archivos JSON de bancos de términos.';

  @override
  String get dictionaryManagerSupportedFormatsCollection =>
      'Colección Yomitan (.json)\nUna exportación de base de datos Dexie que contiene varios diccionarios en un solo archivo. Puedes exportarlo desde la configuración de Yomitan en Copia de seguridad.';

  @override
  String get dictionaryManagerOrderTitle => 'Orden de los diccionarios';

  @override
  String get dictionaryManagerOrderBody =>
      'Arrastra los diccionarios usando el asa a la izquierda para reordenarlos. El orden aquí controla cómo aparecen las definiciones al pulsar una palabra mientras lees.';

  @override
  String get dictionaryManagerPendingBackupTitle =>
      'Ajustes de diccionarios de la copia listos';

  @override
  String get dictionaryManagerPendingBackupBody =>
      'Aplica el orden y el estado de activación de los diccionarios guardados en la copia restaurada. Los diccionarios que falten se omitirán.';

  @override
  String dictionaryManagerPendingBackupMatching({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count diccionarios coincidentes instalados',
      one: '1 diccionario coincidente instalado',
      zero: '0 diccionarios coincidentes instalados',
    );
    return '$_temp0';
  }

  @override
  String dictionaryManagerPendingBackupMissing({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count diccionarios no encontrados y se omitirán',
      one: '1 diccionario no encontrado y se omitirá',
      zero: '0 diccionarios no encontrados',
    );
    return '$_temp0';
  }

  @override
  String get dictionaryManagerPendingBackupNoMatches =>
      'Instala al menos un diccionario coincidente para aplicar estos ajustes de la copia.';

  @override
  String get dictionaryManagerPendingBackupApplyButton =>
      'Aplicar ajustes de la copia';

  @override
  String get dictionaryManagerPendingBackupWarningTitle =>
      '¿Sobrescribir los ajustes actuales de diccionarios?';

  @override
  String get dictionaryManagerPendingBackupWarningBody =>
      'Esto sobrescribirá el orden actual y el estado activado o desactivado de los diccionarios coincidentes. Los diccionarios que falten se omitirán.';

  @override
  String dictionaryManagerPendingBackupApplied({
    required int applied,
    required int missing,
  }) {
    return 'Se aplicaron los ajustes de la copia a $applied diccionarios. Se omitieron $missing diccionarios no encontrados.';
  }

  @override
  String get dictionaryManagerEnablingTitle => 'Activar y desactivar';

  @override
  String get dictionaryManagerEnablingBody =>
      'Usa el interruptor para activar o desactivar un diccionario. Los diccionarios desactivados no se buscarán al consultar palabras.';

  @override
  String get dictionaryManagerFindingTitle => 'Encontrar diccionarios';

  @override
  String get dictionaryManagerFindingPrefix =>
      'Explora diccionarios compatibles en ';

  @override
  String get dictionaryManagerDeleteTitle => 'Eliminar diccionario';

  @override
  String dictionaryManagerDeleteBody({required String name}) {
    return '¿Eliminar \"$name\" y todas sus entradas?\nEsta acción no se puede deshacer.';
  }

  @override
  String get ankidroidDataSourceExpression => 'Expresión';

  @override
  String get ankidroidDataSourceReading => 'Lectura';

  @override
  String get ankidroidDataSourceFurigana => 'Furigana (formato Anki)';

  @override
  String get ankidroidDataSourceGlossary => 'Glosario / Significado';

  @override
  String get ankidroidDataSourceSentenceContext => 'Contexto de la frase';

  @override
  String get ankidroidDataSourceFrequency => 'Rango de frecuencia';

  @override
  String get ankidroidDataSourceDictionaryName => 'Nombre del diccionario';

  @override
  String get ankidroidDataSourcePitchAccent => 'Acento de tono';

  @override
  String get ankidroidDataSourceEmpty => '(Vacío)';

  @override
  String get ankidroidPermissionNotGrantedLong =>
      'No se ha concedido el permiso de AnkiDroid. Asegúrate de que AnkiDroid esté instalado e inténtalo de nuevo.';

  @override
  String get ankidroidCouldNotConnectLong =>
      'No se pudo conectar con AnkiDroid. Asegúrate de que AnkiDroid esté instalado y en funcionamiento.';

  @override
  String get ankidroidPermissionNotGrantedShort =>
      'Permiso de AnkiDroid no concedido.';

  @override
  String ankidroidCouldNotConnectShort({required String app}) {
    return 'No se pudo conectar con $app.';
  }

  @override
  String ankidroidFailedToAddNote({required String app}) {
    return 'No se pudo añadir la nota. Asegúrate de que $app esté en funcionamiento y que el tipo de nota y baraja seleccionados sigan existiendo.';
  }

  @override
  String get ankidroidSettingsNoteTypeSection => 'Tipo de nota';

  @override
  String get ankidroidSettingsNoteTypeTitle => 'Tipo de nota de Anki';

  @override
  String get ankidroidSettingsDefaultDeckSection => 'Baraja predeterminada';

  @override
  String get ankidroidSettingsTargetDeckTitle => 'Baraja objetivo';

  @override
  String get ankidroidSettingsFieldMappingSection => 'Asignación de campos';

  @override
  String get ankidroidSettingsFieldMappingHelp =>
      'Estos son los campos de tu tipo de nota de Anki. Toca uno para elegir con qué lo rellena Mekuru.';

  @override
  String get ankidroidSettingsDefaultTagsSection => 'Etiquetas predeterminadas';

  @override
  String get ankidroidSettingsDefaultTagsHelp =>
      'Etiquetas separadas por comas que se aplican a cada nota exportada.';

  @override
  String get ankidroidTagsHint => 'mekuru, japanese';

  @override
  String get ankidroidSettingsSelectNoteType => 'Seleccionar tipo de nota';

  @override
  String get ankidroidSettingsSelectDeck => 'Seleccionar baraja';

  @override
  String ankidroidSettingsMapFieldTo({required String ankiFieldName}) {
    return 'Asignar \"$ankiFieldName\" a:';
  }

  @override
  String ankidroidSettingsMapPreviewLookedUp({required String word}) {
    return 'Las vistas previas usan \"$word\", la palabra que buscaste.';
  }

  @override
  String ankidroidSettingsMapPreviewExample({required String word}) {
    return 'Las vistas previas usan la palabra de ejemplo \"$word\".';
  }

  @override
  String ankidroidCardSettingsTooltip({required String app}) {
    return 'Ajustes de $app en Mekuru';
  }

  @override
  String get ankidroidCardDeckTitle => 'Baraja';

  @override
  String get ankidroidCardTagsTitle => 'Etiquetas';

  @override
  String get ankidroidCardAddToAnki => 'Añadir a Anki';

  @override
  String ankidroidNoteTypeMissing({required String app}) {
    return 'El tipo de nota configurado ya no existe en Anki. Elige uno nuevo en los ajustes de $app de Mekuru.';
  }

  @override
  String ankidroidStaleMappingBanner({required String fields}) {
    return 'Algunos campos asignados ya no existen en Anki: $fields. Toca para corregir la asignación de campos.';
  }

  @override
  String ankidroidMissingInAnki({required String name}) {
    return '$name — ya no existe en Anki';
  }

  @override
  String ankidroidStaleFieldSubtitle({required String source}) {
    return 'Ya no existe en Anki — asignado a $source';
  }

  @override
  String ankidroidReassignFieldTo({required String source}) {
    return 'Mover \"$source\" a:';
  }

  @override
  String get mangaReaderSettingsTitle => 'Ajustes del lector';

  @override
  String get mangaViewModeSingle => 'Página única';

  @override
  String get mangaViewModeSpread => 'Dos páginas';

  @override
  String get mangaViewModeScroll => 'Desplazamiento';

  @override
  String get mangaAutoCropSubtitle => 'Eliminar márgenes vacíos';

  @override
  String get mangaAutoCropInfo =>
      'Recorta los márgenes blancos de cada página para que el dibujo ocupe más pantalla. Tus archivos de imagen no cambian.\n\nSi recorta demasiado o demasiado poco, ajusta el Umbral de blanco en Configuración › Ajustes del lector › Manga y luego toca Volver a ejecutar Auto-Recorte.';

  @override
  String get mangaAutoCropRerunTitle => 'Volver a ejecutar Auto-Recorte';

  @override
  String get mangaAutoCropRerunSubtitle =>
      'Volver a escanear todas las páginas de este libro';

  @override
  String get mangaTransparentLookupTitle => 'Búsqueda Transparente';

  @override
  String get mangaTransparentLookupSubtitle =>
      'Hoja de diccionario translúcida';

  @override
  String get mangaPageTurnEdgeZoneTitle => 'Zona lateral para pasar página';

  @override
  String get mangaPageTurnEdgeZoneSubtitle =>
      'Cuánto de cada borde del dispositivo se reserva para pasar de página.';

  @override
  String get mangaDebugWordOverlayTitle => 'Depurar Superposición de Palabras';

  @override
  String get mangaDebugWordOverlaySubtitle =>
      'Mostrar cajas delimitadoras de palabras';

  @override
  String get mangaAutoCropComputeTitle => '¿Calcular Auto-Recorte?';

  @override
  String get mangaAutoCropComputeBody =>
      'El auto-recorte necesita escanear todas las páginas de este libro antes de poder activarse. Esto puede tomar un minuto.';

  @override
  String get mangaAutoCropRerunDialogTitle =>
      '¿Volver a ejecutar Auto-Recorte?';

  @override
  String get mangaAutoCropRerunDialogBody =>
      'El auto-recorte volverá a escanear todas las páginas de este libro y reemplazará los límites recortados guardados. Esto puede tomar un minuto.';

  @override
  String get mangaAutoCropComputingProgress =>
      'Calculando límites del auto-recorte. Esto puede tomar un minuto.';

  @override
  String get mangaAutoCropRecomputingProgress =>
      'Recalculando límites del auto-recorte. Esto puede tomar un minuto.';

  @override
  String get mangaAutoCropBoundsRefreshed =>
      'Límites del auto-recorte actualizados.';

  @override
  String get mangaAutoCropSetupFailed =>
      'No se pudo configurar el auto-recorte. Vuelve a intentarlo.';

  @override
  String get ocrRunActionTitle => 'Ejecutar OCR';

  @override
  String get ocrRemoveActionTitle => 'Eliminar OCR';

  @override
  String get ocrRemoveBody =>
      '¿Eliminar todo el texto OCR y las superposiciones de palabras de este manga? Puedes ejecutar OCR de nuevo más tarde.';

  @override
  String get ocrRemoveSubtitle => 'Eliminar todo el texto OCR de este libro';

  @override
  String get ocrRemovedFromBook => 'OCR eliminado de este libro';

  @override
  String get ocrRestoreOriginalMokuroBody =>
      '¿Eliminar el OCR actual y restaurar el OCR original importado desde el archivo Mokuro/HTML?';

  @override
  String get ocrRestoreOriginalMokuroSubtitle =>
      'Eliminar el OCR actual y restaurar el OCR original de Mokuro/HTML';

  @override
  String get ocrRemovePdfSubtitle =>
      'Eliminar el texto OCR añadido a este PDF; su propio texto se conserva';

  @override
  String get ocrRemovePdfBody =>
      '¿Eliminar el texto OCR añadido a este PDF? El texto que trae el PDF se conserva.';

  @override
  String get ocrOriginalMokuroRestored =>
      'Se restauró el OCR original de Mokuro/HTML';

  @override
  String get readerEditNoteTitle => 'Editar nota';

  @override
  String get readerAddNoteHint => 'Añadir una nota...';

  @override
  String get readerCopiedToClipboard => 'Copiado al portapapeles';

  @override
  String get aboutPrivacyPolicyTitle => 'Política de privacidad';

  @override
  String get aboutPrivacyPolicySubtitle =>
      'Consulta cómo Mekuru gestiona los datos locales y de OCR';

  @override
  String get aboutOpenSourceLicensesTitle => 'Licencias de código abierto';

  @override
  String get aboutOpenSourceLicensesSubtitle => 'Ver licencias de dependencias';

  @override
  String get aboutTagline => '\"pasar páginas\"';

  @override
  String get aboutEpubJsLicenseTitle => 'Licencia de epub.js';

  @override
  String get downloadsKanjidicTitle => 'KANJIDIC';

  @override
  String get readerBookmarksTitle => 'Marcadores';

  @override
  String get readerNoBookmarksYet =>
      'Aún no hay marcadores.\nToca el icono de marcador mientras lees para añadir uno.';

  @override
  String get readerNoHighlightsYet =>
      'Aún no hay destacados.\nSelecciona texto mientras lees para añadir uno.';

  @override
  String readerBookmarkProgressDate({
    required String progress,
    required String date,
  }) {
    return '$progress - $date';
  }

  @override
  String aboutVersion({required String version}) {
    return 'Versión $version';
  }

  @override
  String get aboutDescription =>
      'Un lector EPUB enfocado en japonés con texto vertical, diccionario sin conexión y gestión de vocabulario.';

  @override
  String get attributionsTitle => 'Atribuciones';

  @override
  String get aboutAttributionsTitle => 'Atribuciones';

  @override
  String get aboutAttributionsSubtitle =>
      'Fuentes de datos, licencias y créditos';

  @override
  String get attributionUniDicTitle => 'UniDic';

  @override
  String get attributionUniDicDescription =>
      'El análisis morfológico mejorado del furigana se realiza con UniDic, un diccionario de corpus mantenido por el Instituto Nacional de Lengua y Lingüística Japonesa (NINJAL).';

  @override
  String get attributionUniDicLicense =>
      'Distribuido bajo la triple licencia BSD/GPL/LGPL.';

  @override
  String get aboutKanjiVgTitle => 'KanjiVG';

  @override
  String get aboutKanjiVgDescription =>
      'Los datos de orden de trazos kanji son proporcionados por el proyecto KanjiVG, creado por Ulrich Apel.';

  @override
  String get aboutLicensedUnderPrefix => 'Licenciado bajo la ';

  @override
  String get aboutLicenseSuffix => ' licencia.';

  @override
  String get aboutProjectLabel => 'Proyecto: ';

  @override
  String get aboutSourceLabel => 'Fuente: ';

  @override
  String get aboutJpdbTitle => 'Diccionario de Frecuencias JPDB';

  @override
  String get aboutJpdbDescription =>
      'Los datos de frecuencia de palabras provienen del diccionario de frecuencias JPDB, distribuidos a través de yomitan-dictionaries por Kuuuube.';

  @override
  String get aboutDataSourceLabel => 'Fuente de datos: ';

  @override
  String get aboutDictionaryLabel => 'Diccionario: ';

  @override
  String get aboutJmdictKanjidicTitle => 'JMdict, JMnedict & KANJIDIC';

  @override
  String get aboutJmdictKanjidicDescriptionPrefix =>
      'Los datos del diccionario japonés multilingüe provienen del proyecto JMdict/EDICT y los datos de kanji del proyecto KANJIDIC, ambos creados por Jim Breen y el ';

  @override
  String get aboutJmdictLabel => 'JMdict: ';

  @override
  String get aboutKanjidicLabel => 'KANJIDIC: ';

  @override
  String get aboutEpubJsTitle => 'epub.js';

  @override
  String get aboutEpubJsDescription =>
      'La visualización de EPUB funciona con epub.js, una biblioteca EPUB de JavaScript de código abierto.';

  @override
  String get dictionaryPartOfSpeechNoun => 'Sustantivo';

  @override
  String get dictionaryPartOfSpeechPronoun => 'Pronombre';

  @override
  String get dictionaryPartOfSpeechPrefix => 'Prefijo';

  @override
  String get dictionaryPartOfSpeechSuffix => 'Sufijo';

  @override
  String get dictionaryPartOfSpeechCounter => 'Contador';

  @override
  String get dictionaryPartOfSpeechNumeric => 'Numeral';

  @override
  String get dictionaryPartOfSpeechExpression => 'Expresión';

  @override
  String get dictionaryPartOfSpeechInterjection => 'Interjección';

  @override
  String get dictionaryPartOfSpeechConjunction => 'Conjunción';

  @override
  String get dictionaryPartOfSpeechParticle => 'Partícula';

  @override
  String get dictionaryPartOfSpeechCopula => 'Cópula';

  @override
  String get dictionaryPartOfSpeechAuxiliary => 'Auxiliar';

  @override
  String get dictionaryPartOfSpeechAuxiliaryVerb => 'Verbo auxiliar';

  @override
  String get dictionaryPartOfSpeechAuxiliaryAdjective => 'Adjetivo auxiliar';

  @override
  String get dictionaryPartOfSpeechIAdjective => 'Adjetivo -i';

  @override
  String get dictionaryPartOfSpeechNaAdjective => 'Adjetivo -na';

  @override
  String get dictionaryPartOfSpeechNoAdjective => 'Adjetivo -no';

  @override
  String get dictionaryPartOfSpeechPreNounAdjectival => 'Adjetivo prenominal';

  @override
  String get dictionaryPartOfSpeechAdverb => 'Adverbio';

  @override
  String get dictionaryPartOfSpeechToAdverb => 'Adverbio -to';

  @override
  String get dictionaryPartOfSpeechAdverbialNoun => 'Sustantivo adverbial';

  @override
  String get dictionaryPartOfSpeechSuruVerb => 'Verbo suru';

  @override
  String get dictionaryPartOfSpeechKuruVerb => 'Verbo kuru';

  @override
  String get dictionaryPartOfSpeechIchidanVerb => 'Verbo ichidan';

  @override
  String get dictionaryPartOfSpeechGodanVerb => 'Verbo godan';

  @override
  String get dictionaryPartOfSpeechZuruVerb => 'Verbo zuru';

  @override
  String get dictionaryPartOfSpeechIntransitiveVerb => 'Verbo intransitivo';

  @override
  String get dictionaryPartOfSpeechTransitiveVerb => 'Verbo transitivo';

  @override
  String get statsHeroReadingTime => 'Tiempo de lectura';

  @override
  String get statsHeroCharactersRead => 'Caracteres leídos';

  @override
  String get statsHeroWordsAdded => 'Palabras añadidas';

  @override
  String get statsFormatAll => 'Todos';

  @override
  String get statsFormatEpub => 'EPUB';

  @override
  String get statsFormatManga => 'Manga';

  @override
  String get statsPeriodWeek => 'Semana';

  @override
  String get statsPeriodMonth => 'Mes';

  @override
  String get statsPeriodYear => 'Año';

  @override
  String get statsPeriodAll => 'Todo';

  @override
  String get statsUnavailable =>
      'Las estadísticas de lectura no están disponibles en este momento.';

  @override
  String get statsHeatmapTitle => 'Actividad de lectura';

  @override
  String get statsHeatmapLegendLess => 'Menos';

  @override
  String get statsHeatmapLegendMore => 'Más';

  @override
  String get statsHeatmapLookups => 'Consultas';

  @override
  String get statsBestDayMarker => 'Mejor día';

  @override
  String statsVolumePageCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas',
      one: '$count página',
    );
    return '$_temp0';
  }

  @override
  String get statsLookupRateTitle => 'Frecuencia de consultas';

  @override
  String get statsLookupRateSubtitle => 'Consultas por cada 1000 caracteres';

  @override
  String get statsVocabGrowthTitle => 'Crecimiento del vocabulario';

  @override
  String statsVocabWordCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palabras',
      one: '$count palabra',
    );
    return '$_temp0';
  }

  @override
  String statsDurationHoursMinutes({required int hours, required int minutes}) {
    return '$hours h $minutes min';
  }

  @override
  String statsDurationMinutes({required int minutes}) {
    return '$minutes min';
  }

  @override
  String get mangaReaderFailedToLoad => 'No se pudo cargar el manga';

  @override
  String get mangaReaderNoPages => 'No se encontraron páginas';

  @override
  String get serverSettingsSyncNow => 'Sincronizar ahora';

  @override
  String serverSettingsConnectionSubtitle({
    required String serverType,
    required String baseUrl,
  }) {
    return '$serverType · $baseUrl';
  }

  @override
  String get serverSettingsDisabled => 'desactivado';

  @override
  String get serverSettingsLinkExisting => 'Vincular libros existentes';

  @override
  String get serverSettingsEdit => 'Editar';

  @override
  String get serverSettingsEmptyHint =>
      'Conecta un servidor Komga o Kavita autoalojado para explorar y descargar sus libros y mantener el progreso de lectura sincronizado.';

  @override
  String get serverSettingsAddServer => 'Añadir servidor';

  @override
  String get serverSettingsMatching =>
      'Buscando coincidencias en tu biblioteca…';

  @override
  String get serverSettingsNoMatches =>
      'No se encontraron coincidencias nuevas; los libros también se pueden vincular desde el explorador del servidor';

  @override
  String serverSettingsLinkedCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se vincularon $count libros y se sincronizó su progreso',
      one: 'Se vinculó 1 libro y se sincronizó su progreso',
    );
    return '$_temp0';
  }

  @override
  String serverSettingsLinkFailed({required String reason}) {
    return 'Error al vincular: $reason';
  }

  @override
  String get serverSettingsSyncing => 'Sincronizando…';

  @override
  String serverSettingsSyncedWithFailures({
    required int pushed,
    required int failed,
  }) {
    return 'Se sincronizaron $pushed libros, $failed fallaron';
  }

  @override
  String serverSettingsSynced({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se sincronizaron $count libros',
      one: 'Se sincronizó 1 libro',
    );
    return '$_temp0';
  }

  @override
  String get serverSettingsAlreadyInSync => 'Todo ya está sincronizado';

  @override
  String get serverDialogEditTitle => 'Editar servidor';

  @override
  String get serverDialogNameLabel => 'Nombre';

  @override
  String get serverDialogNameHint => 'Mi servidor';

  @override
  String get serverDialogUrlLabel => 'URL del servidor';

  @override
  String get serverDialogUrlHint => 'https://servidor:puerto';

  @override
  String get serverDialogSecretLabel => 'Clave de API';

  @override
  String get serverDialogSecretLabelKomga =>
      'Clave de API (o usuario:contraseña)';

  @override
  String get serverDialogSecretKeepHint =>
      'Déjalo en blanco para conservar la actual';

  @override
  String get serverDialogEnabled => 'Activado';

  @override
  String get serverDialogAllowSelfSigned => 'Aceptar certificado autofirmado';

  @override
  String get serverDialogAllowSelfSignedSubtitle =>
      'Para un servidor https:// con su propio certificado. Mekuru aceptará cualquier certificado que presente este servidor.';

  @override
  String get serverDialogConnectionOk => 'Conexión correcta';

  @override
  String serverDialogConnectionFailed({required String reason}) {
    return 'Error: $reason';
  }

  @override
  String get serverDialogTest => 'Probar';

  @override
  String get serverDialogRemoveTitle => '¿Quitar el servidor?';

  @override
  String get serverDialogRemoveBody =>
      'Los libros descargados y el progreso de lectura se conservan en este dispositivo; solo se elimina el vínculo con el servidor.';

  @override
  String get serverBrowseNoLibraries => 'Este servidor no tiene bibliotecas';

  @override
  String get serverBrowseSearchHint => 'Buscar en este servidor';

  @override
  String get serverBrowseNoSeries => 'No se encontraron series';

  @override
  String serverBrowseBookCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros',
      one: '$count libro',
    );
    return '$_temp0';
  }

  @override
  String get serverBrowseAlreadyInLibraryTitle =>
      'Este libro ya está en tu dispositivo';

  @override
  String serverBrowseAlreadyInLibraryBody({required String title}) {
    return 'Vincula \"$title\" para sincronizar su progreso de lectura con el servidor, o descarga una copia aparte.';
  }

  @override
  String get serverBrowseDownloadAnyway => 'Descargar de todos modos';

  @override
  String get serverBrowseLinkExistingCopy => 'Vincular copia existente';

  @override
  String serverBrowseLinked({required String title}) {
    return 'Se vinculó \"$title\"';
  }

  @override
  String serverBrowseAddedToLibrary({required String title}) {
    return '\"$title\" se añadió a la biblioteca';
  }

  @override
  String serverBrowseDownloadFailed({required String reason}) {
    return 'Error al descargar: $reason';
  }

  @override
  String get serverBrowseDownloadStopped => 'Descarga detenida';

  @override
  String get serverCertificateUntrusted =>
      'El certificado del servidor no es de confianza. Si usa su propio certificado (autofirmado), activa «Aceptar certificado autofirmado».';

  @override
  String get serverErrorSignInRejected =>
      'El servidor rechazó la clave de API o la contraseña.';

  @override
  String get serverErrorUnreachable =>
      'No se pudo conectar con el servidor. Comprueba la URL y tu conexión.';

  @override
  String serverErrorStatus({required int status}) {
    return 'El servidor devolvió el error $status.';
  }

  @override
  String backgroundWorkDownloading({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Descargando $count libros',
      one: 'Descargando 1 libro',
    );
    return '$_temp0';
  }

  @override
  String backgroundWorkScanning({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reconociendo texto en $count libros',
      one: 'Reconociendo texto en 1 libro',
    );
    return '$_temp0';
  }

  @override
  String backgroundWorkPercent({required int percent}) {
    return '$percent % completado';
  }

  @override
  String get serverBrowseBookGone => 'El libro ya no está en este dispositivo';

  @override
  String serverLinkDropped({required String title}) {
    return '\"$title\" ya no está en el servidor, así que dejó de sincronizarse. Vuelve a vincularlo desde la lista de libros del servidor.';
  }

  @override
  String get serverBrowseNoBooks => 'Esta serie no tiene libros';

  @override
  String serverBrowsePageCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas',
      one: '$count página',
    );
    return '$_temp0';
  }

  @override
  String get backupReadingDataBadge => '.mekuru';

  @override
  String get backupFullBadge => '.zip';

  @override
  String get backupWrongKindFullBackup =>
      'Este es un archivo .zip, no una copia de datos de lectura. Si es una copia completa de Mekuru, usa Restaurar copia completa.';

  @override
  String get backupWrongKindReadingData =>
      'Esta es una copia de datos de lectura (.mekuru), no una copia completa. Usa Importar datos de lectura.';

  @override
  String get backupFullSectionTitle => 'Copia completa';

  @override
  String get backupFullScopeBody =>
      'Todo en un único archivo .zip de gran tamaño: libros, manga, diccionarios, fuentes, configuración y datos de lectura. Al restaurarla, se reemplaza todo lo que hay en Mekuru en este dispositivo; las demás apps y archivos no se tocan. Solo manual.';

  @override
  String get backupFullNotIncluded =>
      'No incluye: los datos de orden de trazos de KanjiVG, los modelos de OCR y de traducción descargados (vuelve a descargarlos desde los ajustes) ni el historial de copias de datos de lectura.';

  @override
  String get backupFullNotIncludedIos =>
      'No incluye: los datos de orden de trazos de KanjiVG y los modelos de OCR descargados (vuelve a descargarlos desde los ajustes) ni el historial de copias de datos de lectura.';

  @override
  String get backupFullExportTitle => 'Exportar copia completa (.zip)…';

  @override
  String get backupFullExportSubtitle =>
      'Elige una carpeta. El archivo puede ocupar varios gigabytes; la copia sigue en segundo plano y muestra su progreso en una notificación.';

  @override
  String get backupFullRestoreTitle => 'Restaurar copia completa (.zip)…';

  @override
  String get backupFullRestoreSubtitle =>
      'Reemplaza todo lo que hay en Mekuru en este dispositivo con el contenido de una copia completa. Se ejecuta en segundo plano; Mekuru se cierra cuando termina de copiar los archivos.';

  @override
  String get backupFullReplacesChip => 'Reemplaza los datos de Mekuru';

  @override
  String get backupFullProgressPreparing => 'Preparando…';

  @override
  String backupFullProgressBytes({
    required String done,
    required String total,
  }) {
    return '$done de $total';
  }

  @override
  String backupFullExported({required String size}) {
    return 'Copia completa guardada ($size)';
  }

  @override
  String backupFullExportedWithSkipped({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Copia completa guardada; $count archivos no se pudieron leer y se omitieron',
      one:
          'Copia completa guardada; $count archivo no se pudo leer y se omitió',
    );
    return '$_temp0';
  }

  @override
  String get backupFullCancelled => 'Cancelado. No se cambió nada.';

  @override
  String get backupFullBusy =>
      'Todavía se está importando un libro. Espera a que termine y vuelve a intentarlo.';

  @override
  String backupFullNotEnoughSpace({required String size}) {
    return 'No hay suficiente espacio libre en este dispositivo. Se necesitan unos $size más.';
  }

  @override
  String backupFullTooNew({required String version}) {
    return 'Esta copia completa se creó con Mekuru $version. Actualiza Mekuru y vuelve a intentarlo.';
  }

  @override
  String get backupFullInvalid =>
      'Este archivo no es una copia completa de Mekuru.';

  @override
  String get backupFullPendingRestore =>
      'Una restauración completa anterior aún está pendiente de terminar. Cierra Mekuru por completo y vuelve a abrirlo primero.';

  @override
  String get backupFullFailed =>
      'La copia completa se detuvo antes de terminar.';

  @override
  String get backupFullRestoreFailed =>
      'La restauración completa se detuvo antes de terminar.';

  @override
  String get backupFullFailedFolder =>
      'Mekuru ya no puede escribir en la carpeta que elegiste. Vuelve a iniciar la copia y elige una carpeta.';

  @override
  String get backupFullFailedFileMoved =>
      'El archivo de la copia sin terminar se movió o se eliminó. Vuelve a iniciar la copia y deja el archivo donde está hasta que termine.';

  @override
  String get backupFullFailedStorage =>
      'Mekuru no pudo leer ni escribir un archivo en este dispositivo. Asegúrate de que haya suficiente espacio libre y vuelve a intentarlo.';

  @override
  String get backupFullFailedSource =>
      'Mekuru ya no puede abrir el archivo de la copia. Comprueba que sigue donde lo elegiste y vuelve a iniciar la restauración.';

  @override
  String get backupFullFailedStuck =>
      'Se detuvo una y otra vez sin avanzar, así que Mekuru lo terminó. Vuelve a intentarlo.';

  @override
  String get backupFullFailedStaging =>
      'Faltaban algunos de los archivos copiados para la restauración. Vuelve a restaurar la copia.';

  @override
  String get backupFullReviewTitle => 'Revisar copia completa';

  @override
  String get backupFullReviewInFile => 'En este archivo';

  @override
  String backupFullReviewCreated({
    required String date,
    required String version,
  }) {
    return 'Creada el $date con Mekuru $version';
  }

  @override
  String backupFullCountBooks({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros',
      one: '$count libro',
    );
    return '$_temp0';
  }

  @override
  String backupFullCountDictionaries({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count diccionarios',
      one: '$count diccionario',
    );
    return '$_temp0';
  }

  @override
  String backupFullReviewExternalManga({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count manga estaban vinculados desde carpetas fuera de Mekuru. Sus páginas están en esta copia y se guardarán dentro de Mekuru.',
      one:
          '$count manga estaba vinculado desde una carpeta fuera de Mekuru. Sus páginas están en esta copia y se guardarán dentro de Mekuru.',
    );
    return '$_temp0';
  }

  @override
  String get backupFullReviewOnDevice => 'Ahora en Mekuru en este dispositivo';

  @override
  String get backupFullReviewContinue => 'Continuar';

  @override
  String get backupFullReplaceTitle =>
      '¿Eliminar los datos de Mekuru y reemplazarlos?';

  @override
  String backupFullReplaceBody({
    required String books,
    required String dictionaries,
  }) {
    return 'Se eliminará todo lo que hay actualmente en Mekuru en este dispositivo: $books, $dictionaries y toda la configuración y los datos de lectura de Mekuru. No se toca nada fuera de Mekuru. Esto no se puede deshacer. Mekuru se cerrará; vuelve a abrirlo para terminar.';
  }

  @override
  String get backupFullReplaceAcknowledge =>
      'Entiendo que se eliminarán los datos de Mekuru en este dispositivo';

  @override
  String get backupFullReplaceConfirm =>
      'Eliminar datos de Mekuru y reemplazar';

  @override
  String get backupFullRestartTitle => 'Mekuru se cerrará ahora';

  @override
  String get backupFullRestartBody =>
      'La copia completa está lista. Mekuru se cierra para terminar la restauración; ábrelo de nuevo para continuar con tu biblioteca restaurada.';

  @override
  String get backupFullRestartButton => 'Cerrar Mekuru';

  @override
  String get backupFullExportSubtitleIos =>
      'El archivo puede ocupar varios gigabytes. Mantén Mekuru abierto mientras se escribe; al final eliges dónde guardarlo.';

  @override
  String get backupFullRestoreSubtitleIos =>
      'Reemplaza todo lo que hay en Mekuru en este dispositivo con el contenido de una copia completa. Mantén Mekuru abierto mientras se copian los archivos; al final se recarga.';

  @override
  String backupFullReplaceBodyIos({
    required String books,
    required String dictionaries,
  }) {
    return 'Se eliminará todo lo que hay actualmente en Mekuru en este dispositivo: $books, $dictionaries y toda la configuración y los datos de lectura de Mekuru. No se toca nada fuera de Mekuru. Esto no se puede deshacer. Mekuru se recarga al final para terminar.';
  }

  @override
  String get backupFullReloadTitle => 'Mekuru se recargará ahora';

  @override
  String get backupFullReloadBody =>
      'La copia completa está lista. Mekuru se recarga para terminar la restauración y luego abre tu biblioteca restaurada.';

  @override
  String get backupFullReloadButton => 'Recargar Mekuru';

  @override
  String get backupFullRestoreComplete => 'Restauración completa finalizada';

  @override
  String backupFullRestoreBootFailed({required String reason}) {
    return '$reason Se conservaron tus datos anteriores.';
  }

  @override
  String get backupFullJobExportTitle => 'Creando copia';

  @override
  String get backupFullJobRestoreTitle => 'Restaurando';

  @override
  String get backupFullJobPhaseWriting => 'Escribiendo la copia…';

  @override
  String get backupFullJobPhaseChecking =>
      'Comprobando los archivos ya copiados…';

  @override
  String get backupFullJobPhaseExtracting => 'Copiando archivos…';

  @override
  String get backupFullJobPhaseFinishing => 'Finalizando…';

  @override
  String get backupFullJobPhaseResuming => 'Reanudando…';

  @override
  String backupFullJobPaused({required String reason}) {
    return '$reason Mekuru lo volverá a intentar cuando lo abras de nuevo.';
  }

  @override
  String get backupFullJobBackgroundHint =>
      'Esto sigue en marcha aunque salgas de Mekuru. El progreso también se muestra en tus notificaciones.';

  @override
  String get backupFullJobBackgroundHintIos =>
      'Mantén Mekuru abierto en pantalla hasta que termine. La pantalla se mantiene encendida mientras tanto.';

  @override
  String get backupFullJobCancelConfirmExport =>
      '¿Detener la copia? Se eliminará lo que se haya escrito hasta ahora.';

  @override
  String get backupFullJobCancelConfirmRestore =>
      '¿Detener la restauración? Todavía no ha cambiado nada en Mekuru; los archivos copiados se eliminarán.';

  @override
  String get backupFullJobKeepGoing => 'Continuar';

  @override
  String get backupFullJobStop => 'Detener';

  @override
  String get backupFullJobDone => 'Listo';

  @override
  String get backupFullSaveButton => 'Guardar copia…';

  @override
  String get backupFullJobClose => 'Cerrar';

  @override
  String get backupFullJobRenameFailed =>
      'El archivo se guardó con un nombre temporal que termina en .partial. Cámbiale el nombre para que termine en .zip antes de restaurar desde él.';

  @override
  String get backupFullIncomplete =>
      'Este archivo está incompleto o dañado. Vuelve a copiarlo desde donde se guardó.';

  @override
  String get readerFuriganaWanikani => 'WaniKani';

  @override
  String get readerFuriganaWanikaniStageTitle => 'Ocultar furigana a partir de';

  @override
  String get wanikaniStageApprentice => 'Apprentice en adelante';

  @override
  String get wanikaniStageGuru => 'Guru en adelante';

  @override
  String get wanikaniStageMaster => 'Master en adelante';

  @override
  String get wanikaniStageEnlightened => 'Enlightened en adelante';

  @override
  String get wanikaniStageBurned => 'Burned';

  @override
  String get readerFuriganaWanikaniLinkPrompt =>
      'Vincular tu cuenta de WaniKani';

  @override
  String get settingsWanikaniSubtitle =>
      'Oculta el furigana de los kanji que ya conoces';

  @override
  String settingsWanikaniLinkedAs({required String username}) {
    return 'Vinculado como $username';
  }

  @override
  String get wanikaniSettingsIntro =>
      'Pega un token de API de WaniKani (basta con uno de solo lectura). Mekuru descarga la etapa SRS de cada kanji y oculta el furigana de las palabras formadas solo por kanji que conoces.';

  @override
  String get wanikaniSettingsTokenLabel => 'Token de API';

  @override
  String get wanikaniSettingsGetToken => 'Obtener un token de API';

  @override
  String get wanikaniSettingsLink => 'Vincular cuenta';

  @override
  String get wanikaniSettingsUnlink => 'Desvincular';

  @override
  String get wanikaniSettingsUnlinkConfirm =>
      '¿Desvincular WaniKani? Mekuru olvidará el token y la lista de kanji.';

  @override
  String get wanikaniSettingsSyncNow => 'Sincronizar ahora';

  @override
  String wanikaniSettingsStatus({required int level, required int count}) {
    return 'Nivel $level · $count kanji sincronizados';
  }

  @override
  String wanikaniSettingsLastSynced({required String time}) {
    return 'Última sincronización: $time';
  }

  @override
  String get wanikaniSettingsRestoredNoToken =>
      'Lista de kanji restaurada desde una copia de seguridad. Vuelve a vincular para mantenerla actualizada.';

  @override
  String get wanikaniSettingsThresholdCaption =>
      'Elige WaniKani en Furigana dentro de los ajustes del lector para decidir qué kanji se ocultan.';

  @override
  String wanikaniSettingsSyncDone({required int count}) {
    return '$count kanji sincronizados';
  }

  @override
  String get wanikaniErrorTokenInvalid =>
      'WaniKani rechazó este token. Crea uno nuevo e inténtalo de nuevo.';

  @override
  String get wanikaniErrorNetwork =>
      'No se pudo conectar con WaniKani. Comprueba tu conexión.';

  @override
  String get wanikaniErrorRateLimited =>
      'WaniKani está limitando las solicitudes. Inténtalo de nuevo en un minuto.';

  @override
  String get wanikaniErrorGeneric =>
      'La sincronización con WaniKani falló. Inténtalo más tarde.';

  @override
  String get libraryExportFuriganaWanikani =>
      'Kanji que aún no conoces en WaniKani';

  @override
  String get readerFuriganaWanikaniStagePickerTitle =>
      'Ocultar furigana de kanji a partir de';

  @override
  String get localOcrRecognize => 'Reconocer texto';

  @override
  String get localOcrRecognizeQuick =>
      'Reconocer esta página. Mantén pulsado para ver más opciones';

  @override
  String localOcrQuickStartedOnDevice({
    required int count,
    required String pages,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reconociendo las páginas $pages en el dispositivo',
      one: 'Reconociendo la página $pages en el dispositivo',
    );
    return '$_temp0';
  }

  @override
  String localOcrQuickStartedRemote({
    required int count,
    required String pages,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reconociendo las páginas $pages en tu servidor OCR',
      one: 'Reconociendo la página $pages en tu servidor OCR',
    );
    return '$_temp0';
  }

  @override
  String get localOcrOptions => 'Opciones';

  @override
  String get localOcrAlreadyDone => 'Esta página ya tiene OCR';

  @override
  String get localOcrOnDevice => 'En el dispositivo';

  @override
  String get localOcrOnDeviceSubtitle =>
      'Sin conexión tras descargar los modelos';

  @override
  String get localOcrOnDeviceSubtitleIos =>
      'Sin conexión, con el reconocimiento de texto de Apple. El escaneo sigue en marcha aunque salgas de Mekuru y queda en pausa si iOS lo detiene.';

  @override
  String get localOcrRemote => 'Remoto';

  @override
  String get localOcrRemoteSubtitle =>
      'Usa tu servidor OCR y sus requisitos de acceso actuales';

  @override
  String get localOcrEntireManga => 'Todo el manga';

  @override
  String localOcrThisPage({required int page}) {
    return 'Página $page';
  }

  @override
  String localOcrCoverage({required int done, required int total}) {
    return '$done de $total páginas ya tienen OCR';
  }

  @override
  String get localOcrMissingOnly => 'Solo las páginas sin OCR';

  @override
  String get localOcrReplace => 'Reemplazar el OCR existente';

  @override
  String get localOcrReplaceDescription =>
      'Los resultados existentes se conservan hasta que cada reemplazo termina con éxito. Si cancelas, los reemplazos completados se mantienen.';

  @override
  String get localOcrChargingOnly => 'Solo mientras se carga';

  @override
  String localOcrStartPages({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reconocer $count páginas',
      one: 'Reconocer 1 página',
    );
    return '$_temp0';
  }

  @override
  String get localOcrNothingToDo =>
      'Las páginas seleccionadas ya tienen OCR. Elige Reemplazar el OCR existente para volver a escanearlas.';

  @override
  String get localOcrModelTitle => 'OCR de manga japonés — manga-ocr';

  @override
  String get localOcrModelDescription =>
      'Reconoce manga japonés sin conexión. Las imágenes de las páginas no salen de tu dispositivo. Usarlo requiere Mekuru Pro, pero cualquiera puede descargar los modelos para probar antes su dispositivo.';

  @override
  String get localOcrModelDescriptionIos =>
      'Opcional. El reconocimiento de texto de Apple encuentra y lee el texto del manga sin él; con él, manga-ocr lee el texto con más precisión. Las imágenes no salen de tu dispositivo.';

  @override
  String localOcrDownloadSize({required String done, required String total}) {
    return '$done / $total descargados';
  }

  @override
  String get localOcrDownloadRequired =>
      'Descarga los modelos de OCR en Configuración → Descargas y vuelve aquí para empezar.';

  @override
  String get localOcrModelsMissingBody =>
      'El OCR en el dispositivo necesita descargar sus modelos primero. Abre Descargas para obtenerlos y luego vuelve y toca OCR de nuevo.';

  @override
  String get localOcrModelReady => 'Modelos instalados · funciona sin conexión';

  @override
  String get localOcrModelVerifying => 'Verificando los archivos del modelo…';

  @override
  String get localOcrUnsupported =>
      'El OCR en el dispositivo requiere un dispositivo Android ARM de 64 bits compatible. El OCR remoto sigue disponible.';

  @override
  String get localOcrPause => 'Pausar';

  @override
  String get localOcrResume => 'Reanudar';

  @override
  String get localOcrCancelJob => 'Cancelar escaneo';

  @override
  String get localOcrCancelDescription =>
      '¿Detener este escaneo y descartar el trabajo pendiente? El OCR completado se conservará.';

  @override
  String get localOcrPaused => 'En pausa';

  @override
  String get localOcrQueued => 'En cola';

  @override
  String get localOcrPreparing => 'Preparando modelos…';

  @override
  String get localOcrDetecting => 'Buscando texto…';

  @override
  String get localOcrRecognizing => 'Reconociendo texto…';

  @override
  String get localOcrPausing => 'Pausando…';

  @override
  String get localOcrCancelling => 'Cancelando…';

  @override
  String get localOcrCancelled =>
      'Escaneo cancelado · OCR completado conservado';

  @override
  String get localOcrCompleted => 'OCR completado';

  @override
  String get localOcrCompletedErrors =>
      'Terminado con errores en algunas páginas';

  @override
  String get localOcrFailed =>
      'El OCR se detuvo tras errores repetidos en las páginas';

  @override
  String localOcrProgress({required int processed, required int total}) {
    return '$processed / $total páginas procesadas';
  }

  @override
  String localOcrOutcomeCounts({
    required int succeeded,
    required int skipped,
    required int failed,
  }) {
    return '$succeeded guardadas · $skipped omitidas · $failed con error';
  }

  @override
  String get localOcrRetryFailed => 'Reintentar páginas con error';

  @override
  String get localOcrDismiss => 'Cerrar';

  @override
  String get localOcrInterrupted =>
      'El escaneo se interrumpió. Reanuda para continuar desde el progreso guardado.';

  @override
  String get localOcrLowMemory =>
      'En pausa porque el dispositivo tiene poca memoria. Cierra otras aplicaciones antes de reanudar.';

  @override
  String get localOcrTooHot =>
      'En pausa porque el dispositivo está demasiado caliente. Deja que se enfríe antes de reanudar.';

  @override
  String get localOcrLowBattery =>
      'En pausa porque la batería está por debajo del 15 %. Carga el dispositivo antes de reanudar.';

  @override
  String get localOcrChargingRequired =>
      'Conecta un cargador antes de reanudar este escaneo.';

  @override
  String get localOcrBackgroundLimit =>
      'Android detuvo el procesamiento en segundo plano. Abre Mekuru y reanuda el escaneo.';

  @override
  String get localOcrRuntimeError =>
      'El motor de OCR no pudo continuar en este dispositivo. El progreso está guardado.';

  @override
  String get localOcrAccessLost =>
      'No se pudo leer una imagen del manga. Restaura el acceso a la carpeta antes de reintentar.';

  @override
  String get localOcrStorageFull =>
      'No hay suficiente espacio libre para continuar.';

  @override
  String get localOcrBusy =>
      'Este manga ya tiene un trabajo de OCR. Páusalo o cancélalo antes de iniciar otro.';

  @override
  String get localOcrModelBusy =>
      'Detén el OCR y las descargas activas antes de cambiar los modelos instalados.';

  @override
  String get localOcrLicenseTitle => 'Modelos y motor de OCR de manga';

  @override
  String get localOcrLicenseRecognizer =>
      'manga-ocr de kha-white. Se usa para el reconocimiento de texto. Apache-2.0.';

  @override
  String get localOcrLicenseDetector =>
      'Comic Text Detector de dmMaze y colaboradores. Se usa para detectar el texto del manga. Proyecto GPL-3.0; consulta la procedencia de los artefactos y los avisos de código fuente.';

  @override
  String get localOcrLicenseRuntime =>
      'ONNX Runtime de Microsoft y colaboradores; OpenCV de los colaboradores de OpenCV. Se usan para la inferencia local y el procesamiento de imágenes.';

  @override
  String get localOcrLicenseOpen => 'Ver licencias y avisos de código fuente';

  @override
  String get localOcrPageErrors => 'Errores de página';

  @override
  String localOcrPageError({required int page, required String reason}) {
    return 'Página $page: $reason';
  }

  @override
  String get localOcrModelCorrupt =>
      'Los archivos del modelo no superaron la verificación. Quita los modelos de OCR y descárgalos de nuevo.';

  @override
  String get localOcrMobileDownloadTitle => '¿Descargar con datos móviles?';

  @override
  String localOcrMobileDownloadBody({required String size}) {
    return 'El modelo de OCR ocupa $size. Estás usando datos móviles o un punto de acceso, así que descargarlo puede consumir tu plan de datos. Se reutilizará el progreso de descarga guardado.';
  }

  @override
  String get localOcrWifiLostIos =>
      'La descarga se detuvo porque se desconectó el Wi-Fi. Los archivos terminados se conservan. Toca Descargar para continuar.';

  @override
  String get localOcrWaitingWifi =>
      'Esperando Wi-Fi. Cancela y reanuda para usar datos móviles.';

  @override
  String get localOcrDownloadQueued => 'Esperando para descargar…';

  @override
  String get mobileDataVpnTitle => '¿Descargar a través de tu VPN?';

  @override
  String mobileDataVpnBody({required String size}) {
    return 'Estás conectado a través de una VPN, así que Mekuru no puede saber si esta descarga ($size) usaría datos móviles.';
  }

  @override
  String get localOcrEstimating => 'Calculando el tiempo restante…';

  @override
  String localOcrReadingRegions({required int done, required int total}) {
    return '$done / $total regiones de texto leídas';
  }

  @override
  String localOcrCurrentPage({required int page}) {
    return 'Reconociendo la página $page';
  }

  @override
  String get localOcrCopyDiagnostics => 'Copiar diagnóstico de OCR';

  @override
  String get localOcrDiagnosticsCopied => 'Diagnóstico de OCR copiado';

  @override
  String get localOcrSpeedTest => 'Probar velocidad del dispositivo';

  @override
  String get localOcrSpeedTestRunning =>
      'Probando la velocidad del OCR en el dispositivo…';

  @override
  String localOcrSpeedTestResult({
    required String pageSeconds,
    required int minutes,
  }) {
    return 'Unos $pageSeconds s por página · un tomo de 200 páginas tarda unos $minutes min';
  }

  @override
  String get localOcrSpeedTestCancelled => 'Prueba de velocidad cancelada';

  @override
  String get ankiConnectAddressLabel => 'Dirección de AnkiConnect';

  @override
  String get ankiConnectSetupHelp =>
      'En Anki en tu ordenador, instala el complemento AnkiConnect (código 2055492159), pon \"webBindAddress\": \"0.0.0.0\" en su configuración y reinicia Anki. Mantén este dispositivo y el ordenador en la misma red y permite el acceso a la red local cuando se solicite. Luego introduce la dirección del ordenador, p. ej. http://192.168.1.20:8765.';

  @override
  String get ankiConnectInvalidAddress =>
      'Introduce una dirección como http://192.168.1.20:8765';

  @override
  String get ankiConnectConnect => 'Conectar';

  @override
  String get ankiConnectCouldNotConnect =>
      'No se pudo conectar con Anki. Comprueba la dirección y que Anki esté abierto en tu ordenador.';

  @override
  String get ankiBackendLabel => 'Enviar tarjetas a';

  @override
  String get ankiBackendAnkiMobile => 'AnkiMobile (este dispositivo)';

  @override
  String get ankiBackendAnkiConnect => 'Anki en un ordenador (AnkiConnect)';

  @override
  String get ankiMobileSetupHelp =>
      'AnkiMobile no puede indicar a otras apps sus tipos de nota, barajas ni campos, así que escríbelos aquí. Los nombres deben coincidir exactamente con los de AnkiMobile.';

  @override
  String get ankiMobileNoteTypeLabel => 'Tipo de nota';

  @override
  String get ankiMobileDeckLabel => 'Baraja';

  @override
  String get ankiMobileFieldNamesLabel =>
      'Nombres de los campos, separados por comas';

  @override
  String get ankiMobileNamesRequired =>
      'Introduce un tipo de nota, una baraja y al menos un nombre de campo.';

  @override
  String get ankiMobileCouldNotOpen =>
      'No se pudo abrir AnkiMobile. Comprueba que esté instalado en este dispositivo.';

  @override
  String get catalogTitle => 'Más diccionarios';

  @override
  String get catalogEntrySubtitle =>
      'Nombres, japonés–japonés, otros idiomas y más';

  @override
  String get catalogSectionJapaneseEnglish => 'Japonés–inglés';

  @override
  String get catalogSectionJapaneseJapanese => 'Japonés–japonés';

  @override
  String get catalogSectionNames => 'Nombres';

  @override
  String get catalogSectionOtherLanguages => 'Otros idiomas';

  @override
  String get catalogJitendexDescription =>
      'Diccionario japonés–inglés moderno basado en JMdict, con oraciones de ejemplo y una presentación más clara.';

  @override
  String get catalogWiktionaryEnglishDescription =>
      'Palabras japonesas del Wiktionary en inglés, con etimología, notas gramaticales y ejemplos.';

  @override
  String get catalogWiktionaryJapaneseDescription =>
      'Diccionario japonés–japonés del Wiktionary en japonés. Las definiciones están en japonés.';

  @override
  String get catalogWiktionaryChineseDescription =>
      'Palabras japonesas del Wiktionary en chino, con definiciones en chino.';

  @override
  String get catalogJmnedictDescription =>
      'Lecturas de nombres japoneses: personas, lugares, empresas y más.';

  @override
  String get catalogJmdictLanguageDescription =>
      'JMdict con definiciones en este idioma.';

  @override
  String get catalogKanjidicLanguageDescription =>
      'Significados de kanji en este idioma, con lecturas on y kun.';

  @override
  String catalogSizes({required String download, required String installed}) {
    return 'Descarga de $download · unos $installed en el dispositivo';
  }

  @override
  String catalogMobileDataBody({required String size}) {
    return 'Este diccionario ocupa unos $size. Estás usando datos móviles o un punto de acceso, así que descargarlo puede consumir tu plan de datos.';
  }

  @override
  String get dictionaryDownloadWifiLost =>
      'La descarga se detuvo porque se desconectó el Wi-Fi. Toca Descargar para intentarlo de nuevo.';

  @override
  String get downloadWifiLostShort =>
      'La descarga se detuvo porque se desconectó el Wi-Fi.';

  @override
  String get downloadStoppedInBackground =>
      'La descarga se detuvo porque Mekuru estaba en segundo plano. Toca Descargar para reanudarla.';

  @override
  String get catalogFindMoreTitle => 'Encontrar más diccionarios';

  @override
  String get catalogFindMoreBody =>
      'Estos sitios enumeran muchos más diccionarios Yomitan, incluidos algunos que Mekuru no puede descargar por ti. Descarga el archivo .zip de un diccionario y luego impórtalo en el Gestor de diccionarios con el botón +.';

  @override
  String get dictionaryManagerMoreDictionariesTooltip => 'Más diccionarios';

  @override
  String get aboutCatalogDictionariesTitle => 'Jitendex & Wiktionary';

  @override
  String get aboutCatalogDictionariesDescription =>
      'Jitendex, de Stephen Kraus, se basa en JMdict y en oraciones de ejemplo del proyecto Tatoeba (CC BY 2.0 FR). Los diccionarios de Wiktionary se crean a partir de Wiktionary con los proyectos wiktextract, Kaikki.org y Wiktionary to Yomitan.';

  @override
  String get aboutJmnedictLabel => 'JMnedict: ';

  @override
  String dictionaryManagerImportedOnVersion({
    required String date,
    required String version,
  }) {
    return 'Importado el $date · versión $version';
  }

  @override
  String get dictionaryImportParsingCollection => 'Leyendo la colección…';

  @override
  String dictionaryImportImportingCollection({
    required String name,
    required int current,
    required int total,
  }) {
    return 'Importando $name… ($current/$total diccionarios)';
  }

  @override
  String dictionaryImportImportingEntries({
    required int processed,
    required int total,
  }) {
    return 'Importando… $processed/$total';
  }

  @override
  String get dictionaryImportFinishing => 'Terminando… puede tardar un minuto';

  @override
  String dictionaryImportEntriesProgress({
    required int processed,
    required int total,
  }) {
    return '$processed/$total entradas';
  }

  @override
  String dictionaryImportedEntries({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¡Se importaron $count entradas correctamente!',
      one: '¡Se importó 1 entrada correctamente!',
    );
    return '$_temp0';
  }

  @override
  String dictionaryImportedCollection({
    required int dictionaries,
    required int entries,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      dictionaries,
      locale: localeName,
      other: 'Se importaron $dictionaries diccionarios ($entries entradas)',
      one: 'Se importó 1 diccionario ($entries entradas)',
    );
    return '$_temp0';
  }

  @override
  String get dictionaryImportNoneInCollection =>
      'No se encontraron diccionarios en la colección';

  @override
  String backgroundWorkDictionaries({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Descargando $count diccionarios',
      one: 'Descargando 1 diccionario',
    );
    return '$_temp0';
  }

  @override
  String get catalogJmdictInstalledTitle => 'Ya tienes JMdict';

  @override
  String get catalogJmdictInstalledBody =>
      'Jitendex se basa en JMdict, así que con los dos instalados verás la mayoría de las definiciones dos veces. Jitendex tiene una presentación más clara y oraciones de ejemplo.\n\n«Reemplazar JMdict» elimina JMdict cuando Jitendex termina de instalarse. Puedes volver a descargar JMdict cuando quieras desde «Más diccionarios».';

  @override
  String get catalogReplaceJmdict => 'Reemplazar JMdict';

  @override
  String youFreeBooksSubtitle({required int classics, required int readers}) {
    final intl.NumberFormat classicsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String classicsString = classicsNumberFormat.format(classics);

    return 'Más de $classicsString clásicos y $readers lecturas graduadas';
  }

  @override
  String youStatsSubtitle({required String duration}) {
    return '$duration esta semana';
  }

  @override
  String get youSettingsSubtitle =>
      'Lector, diccionarios, copia de seguridad y más';

  @override
  String get statsScreenTitle => 'Estadísticas de lectura';

  @override
  String get libraryFreeBooksTipInApp =>
      'Consejo: consigue libros japoneses gratuitos, desde lecturas graduadas hasta clásicos, aquí mismo en la app.';

  @override
  String get freeBooksTitle => 'Libros gratuitos';

  @override
  String get freeBooksSearchHint => 'Buscar títulos o autores';

  @override
  String get freeBooksNoResults =>
      'Ningún libro coincide. Prueba a quitar algunos filtros.';

  @override
  String get freeBooksCatalogFailed => 'No se pudo cargar la lista de libros.';

  @override
  String get freeBooksSortPopular => 'Más populares';

  @override
  String get freeBooksSortEasiest => 'Más fáciles primero';

  @override
  String get freeBooksSortHardest => 'Más difíciles primero';

  @override
  String get freeBooksSortShortest => 'Más cortos primero';

  @override
  String get freeBooksSortLongest => 'Más largos primero';

  @override
  String get freeBooksSortByTitle => 'Título (orden kana)';

  @override
  String get freeBooksSortByAuthor => 'Autor (orden kana)';

  @override
  String get freeBooksLevel => 'Nivel';

  @override
  String freeBooksLevelEstimate({required int level}) {
    return '~N$level';
  }

  @override
  String get freeBooksLevelBeyondN1 => 'Más allá de N1';

  @override
  String get freeBooksLevelEstimateNote =>
      'Los niveles son estimaciones basadas en los kanji y la longitud de las frases de cada libro, no clasificaciones oficiales del JLPT.';

  @override
  String get freeBooksEstimatedLevel => 'Nivel estimado';

  @override
  String get freeBooksLength => 'Duración';

  @override
  String get freeBooksLengthNote =>
      'Los tiempos de lectura usan la velocidad de un estudiante típico.';

  @override
  String get freeBooksLengthUnder10Minutes => 'Menos de 10 min';

  @override
  String get freeBooksLengthUnder30Minutes => '10–30 min';

  @override
  String get freeBooksLengthUnder1Hour => '30–60 min';

  @override
  String get freeBooksLengthUnder3Hours => '1–3 horas';

  @override
  String get freeBooksLengthLonger => 'Más de 3 horas';

  @override
  String freeBooksLengthAtLearnerPace({
    required String time,
    required int characters,
  }) {
    final intl.NumberFormat charactersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String charactersString = charactersNumberFormat.format(characters);

    return 'Unos $time al ritmo de un estudiante típico · $charactersString caracteres';
  }

  @override
  String get freeBooksGenre => 'Género';

  @override
  String get freeBooksGenreFiction => 'Ficción';

  @override
  String get freeBooksGenreChildren => 'Cuentos infantiles';

  @override
  String get freeBooksGenrePoetry => 'Poesía';

  @override
  String get freeBooksGenrePlays => 'Teatro';

  @override
  String get freeBooksGenreEssays => 'Ensayos';

  @override
  String get freeBooksGenreDiaries => 'Diarios y viajes';

  @override
  String get freeBooksGenreHistory => 'Historia y biografía';

  @override
  String get freeBooksGenrePhilosophy => 'Filosofía y religión';

  @override
  String get freeBooksGenreNonfiction => 'Otra no ficción';

  @override
  String get freeBooksGenreOther => 'Otros';

  @override
  String get freeBooksSpelling => 'Ortografía';

  @override
  String get freeBooksSpellingNote =>
      'La ortografía de antes de la guerra usa kana o formas de kanji antiguas, mucho más difíciles para quien aprende.';

  @override
  String get freeBooksSpellingModern => 'Moderna';

  @override
  String get freeBooksSpellingOldKana => 'Kana de antes de la guerra';

  @override
  String get freeBooksSpellingOldKanji => 'Kanji y kana de antes de la guerra';

  @override
  String get freeBooksSpellingOther => 'Otra';

  @override
  String get freeBooksHideInLibrary => 'Ocultar libros de mi biblioteca';

  @override
  String freeBooksResultCount({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString libros',
      one: '$countString libro',
    );
    return '$_temp0';
  }

  @override
  String get freeBooksClearFilters => 'Quitar filtros';

  @override
  String get freeBooksEasyPicks => 'Lecturas fáciles';

  @override
  String get freeBooksInLibrary => 'En tu biblioteca';

  @override
  String get freeBooksViewOnAozora => 'Ver en Aozora Bunko';

  @override
  String get freeBooksDownloading => 'Descargando…';

  @override
  String get freeBooksRead => 'Leer';

  @override
  String get freeBooksDownloadFailed =>
      'No se pudo descargar el libro. Puede que el sitio esté saturado o que se haya cortado la conexión; inténtalo de nuevo.';

  @override
  String get freeBooksImportFailed =>
      'Mekuru no pudo añadir este libro a tu biblioteca.';

  @override
  String get freeBooksAozoraAttribution =>
      'De Aozora Bunko, una biblioteca gratuita de libros japoneses transcritos por voluntarios. Cada libro conserva sus créditos en la última página.';

  @override
  String get freeBooksTabGradedReaders => 'Lecturas graduadas';

  @override
  String get freeBooksTabAozora => 'Aozora Bunko';

  @override
  String get freeBooksTadokuSearchHint => 'Buscar lecturas graduadas';

  @override
  String get freeBooksTadokuLevelStart => 'Inicio';

  @override
  String get freeBooksTadokuPagesOnly => 'Solo páginas';

  @override
  String get freeBooksTadokuPagesOnlyNote =>
      'El PDF de este libro son imágenes de páginas, así que no puedes tocar sus palabras. El OCR (una función Pro) puede hacer que se puedan tocar.';

  @override
  String get freeBooksTadokuAudio =>
      'Su audio se puede escuchar en tadoku.org.';

  @override
  String get freeBooksViewOnTadoku => 'Ver en tadoku.org';

  @override
  String get freeBooksTadokuLicense => 'Licencia: CC BY-NC-ND 4.0';

  @override
  String freeBooksTadokuLevel({required int level}) {
    return 'L$level';
  }

  @override
  String freeBooksTadokuLevelJlpt({required int level, required String jlpt}) {
    return 'L$level · $jlpt';
  }

  @override
  String freeBooksTadokuCharacters({required int characters}) {
    final intl.NumberFormat charactersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String charactersString = charactersNumberFormat.format(characters);

    return '$charactersString caracteres';
  }

  @override
  String freeBooksTadokuAttribution({required String publisher}) {
    return 'Lectura graduada de NPO Tadoku Supporters ($publisher), gratuita bajo CC BY-NC-ND 4.0. Mekuru la descarga de tadoku.org sin cambios.';
  }

  @override
  String get attributionFreeBooksTitle => 'Libros gratuitos';

  @override
  String get attributionFreeBooksDescription =>
      'Los clásicos vienen de Aozora Bunko, cuyo catálogo se comparte bajo CC BY 4.0. Sus niveles de lectura y su duración se estiman con el conjunto de datos aozorabunko-clean (CC BY 4.0). Las lecturas graduadas son de NPO Tadoku Supporters, se comparten bajo CC BY-NC-ND 4.0 y se descargan sin cambios de tadoku.org.';

  @override
  String readingProgressPercent({required int percent}) {
    return '$percent % leído';
  }

  @override
  String get libraryBookOptions => 'Opciones del libro';

  @override
  String get highlightColorYellow => 'Amarillo';

  @override
  String get readerSelectSentence => 'Seleccionar oración';

  @override
  String readerPageOf({required int page, required int total}) {
    return 'Página $page de $total';
  }

  @override
  String get readerNextPage => 'Página siguiente';

  @override
  String get readerPreviousPage => 'Página anterior';

  @override
  String get readerShowHideControls => 'mostrar u ocultar los controles';

  @override
  String get readerSeekBarLabel => 'Posición de lectura';

  @override
  String get readerVolumeKeysTitle => 'Pasar página con los botones de volumen';

  @override
  String get readerVolumeKeysDownNext => 'Bajar: siguiente';

  @override
  String get readerVolumeKeysUpNext => 'Subir: siguiente';

  @override
  String get ndlTextModelTitle => 'Lector de libros escaneados — NDLOCR-Lite';

  @override
  String get ndlTextModelDescription =>
      'El OCR en el dispositivo lo usa para los libros importados de PDF, cuyas líneas largas de texto lee con mucha más precisión. Las lecturas graduadas escaneadas de Libros gratuitos lo necesitan. Las imágenes no salen de tu dispositivo.';

  @override
  String get ndlTextModelPromptTitle =>
      'Se necesita el lector de libros escaneados';

  @override
  String ndlTextModelPromptBody({required String size}) {
    return 'Este libro gratuito son páginas de texto escaneadas. El OCR en el dispositivo las lee con el lector de libros escaneados, una descarga de $size en Descargas.';
  }

  @override
  String get localOcrLicenseNdl =>
      'Modelo de reconocimiento de texto NDLOCR-Lite © Biblioteca Nacional de la Dieta, Japón (国立国会図書館). Se usa sin modificaciones para leer libros escaneados. CC BY 4.0.';

  @override
  String get lookupTabDictionary => 'Diccionario';

  @override
  String get lookupTabSentence => 'Frase';

  @override
  String get sentenceTranslationTapToShow => 'Toca para ver la traducción';

  @override
  String sentenceTranslationDownload({required String size}) {
    return 'Descarga la traducción del japonés ($size) para traducir frases sin conexión.';
  }

  @override
  String get sentenceTranslationDownloadIos =>
      'Para traducir hace falta el paquete de idioma japonés de Apple.';

  @override
  String get sentenceTranslationUnsupported =>
      'La traducción de frases no está disponible en este dispositivo.';

  @override
  String get sentenceTranslationFailed => 'No se pudo traducir esta frase.';

  @override
  String get sentenceTranslationEngine => 'Traducción automática';

  @override
  String get sentenceTranslationEngineIos => 'Traducido por Apple';

  @override
  String get sentenceTranslationEdit => 'Editar frase';

  @override
  String get sentenceTranslateElsewhere => 'Traducir en otra aplicación';

  @override
  String get sentenceTranslateElsewhereIos => 'Compartir';

  @override
  String get sentenceTranslateElsewhereChooser => 'Traducir con';

  @override
  String get sentenceTranslateElsewhereNone =>
      'Ninguna aplicación de este dispositivo puede traducir texto';

  @override
  String get settingsSentenceTranslationTitle => 'Traducción de frases';

  @override
  String get settingsSentenceTranslationShown => 'Mostrar la traducción';

  @override
  String get settingsSentenceTranslationHidden => 'Ocultar hasta tocar';

  @override
  String get settingsSentenceTranslationOff => 'Desactivado';

  @override
  String get downloadsSentenceTranslationTitle => 'Traducción del japonés';

  @override
  String get downloadsSentenceTranslationSubtitle =>
      'Traduce sin conexión la frase de la palabra que consultas.';

  @override
  String get ankidroidDataSourceSentenceTranslation => 'Traducción de la frase';

  @override
  String get attributionFirefoxTranslationsTitle => 'Firefox Translations';

  @override
  String get attributionFirefoxTranslationsDescription =>
      'En Android, la traducción de frases usa el motor y los modelos Firefox Translations de Mozilla en tu dispositivo.';

  @override
  String get sentenceTranslationLowMemoryTitle =>
      'Puede que este teléfono no dé abasto';

  @override
  String get sentenceTranslationLowMemoryBody =>
      'La traducción de frases necesita unos 250 MB de memoria. En este teléfono puede ir lenta o cerrar Mekuru. Si pasa, desactívala en Configuración › Traducción de frases.';

  @override
  String get sentenceTranslationTurnOff => 'Desactivar';

  @override
  String get settingsTranslationModelTitle => 'Modelo de traducción';

  @override
  String get translationModelStandard => 'Estándar';

  @override
  String get translationModelHigh => 'Alta calidad';

  @override
  String translationModelStandardOption({required String size}) {
    return 'Estándar ($size)';
  }

  @override
  String translationModelHighOption({required String size}) {
    return 'Alta calidad ($size)';
  }

  @override
  String translationHighQualityDownloading({required String percent}) {
    return 'Alta calidad: descargando $percent %';
  }

  @override
  String translationModelHighDownloadFirst({required String size}) {
    return 'Aún no se ha descargado. Toca para descargar ($size).';
  }

  @override
  String get translationHighQualityNotReady =>
      'La alta calidad aún no está lista; se usa la estándar.';

  @override
  String get translationHighQualityCouldNotLoad =>
      'La alta calidad no se pudo cargar; se usa la estándar.';

  @override
  String get translationHighQualityTooSlow =>
      'La alta calidad está tardando demasiado; por ahora se usa la estándar.';

  @override
  String get translationHighQualityStarting =>
      'Iniciando la alta calidad. La primera traducción puede tardar un poco.';

  @override
  String get translationHighQualityDownloadFailedTitle =>
      'Falló la descarga de la alta calidad';

  @override
  String get translationHighQualityDownloadFailedBody =>
      'Vuelve a intentarlo desde Descargas en Mekuru.';

  @override
  String get translationHighQualityNeedsStandard =>
      'La alta calidad no se pudo cargar. Descarga la estándar para traducir esta frase.';

  @override
  String get translationHighQualityLowMemoryBody =>
      'El modelo de alta calidad necesita unos 2 GB de memoria. En este teléfono puede ir lento o cerrar Mekuru. Si pasa, vuelve al estándar en Configuración › Modelo de traducción.';

  @override
  String get translationHighQualityUseStandard => 'Usar la estándar';

  @override
  String get downloadsHighQualityTitle =>
      'Traducción de alta calidad (Gemma 4)';

  @override
  String get downloadsHighQualitySubtitle =>
      'Un modelo más grande para traducir mejor las frases, para teléfonos con bastante memoria.';

  @override
  String get attributionGemmaTitle => 'Gemma 4';

  @override
  String get attributionGemmaDescription =>
      'En Android, el modelo de traducción de alta calidad es Gemma 4 de Google, que se ejecuta en tu dispositivo con LiteRT-LM.';

  @override
  String translationMobileDataBody({required String size}) {
    return 'El modelo de traducción ocupa unos $size. Estás usando datos móviles o un punto de acceso, así que descargarlo puede consumir tu plan de datos.';
  }

  @override
  String get serverBrowseDownloadInterrupted =>
      'La descarga se interrumpió. Vuelve a descargar el libro.';

  @override
  String get serverErrorConnectionGone =>
      'Se eliminó o desactivó la conexión con el servidor.';

  @override
  String get ocrErrorCertificateUntrusted =>
      'El certificado del servidor OCR no es de confianza. Si usa su propio certificado (autofirmado), activa «Aceptar certificado autofirmado» en la configuración del servidor OCR personalizado.';

  @override
  String get ocrErrorAuthFailed =>
      'Error de autenticación. Comprueba la clave compartida en la configuración del servidor OCR personalizado.';

  @override
  String get ocrErrorJobForbidden =>
      'Este trabajo de OCR pertenece a otra cuenta. Inicia un nuevo OCR.';

  @override
  String get ocrErrorNoCredits => 'No tienes suficientes créditos de OCR.';

  @override
  String get ocrErrorJobNotFound =>
      'No se encontró el trabajo de OCR. Inicia un nuevo OCR.';

  @override
  String get ocrErrorJobInactive =>
      'El trabajo de OCR ya no está activo. Inicia un nuevo OCR.';

  @override
  String ocrErrorRejected({required String details}) {
    return 'El servidor OCR rechazó la solicitud: $details';
  }

  @override
  String ocrErrorServer({required int status}) {
    return 'Error del servidor OCR ($status). Puede que el servidor no esté funcionando o esté mal configurado.';
  }

  @override
  String get ocrErrorConnectFailed =>
      'No se pudo conectar con el servidor OCR. Comprueba la URL y que el servidor esté en marcha.';

  @override
  String get ocrErrorTimedOut =>
      'El servidor OCR no responde (se agotó el tiempo de espera).';

  @override
  String get ocrErrorHostNotFound =>
      'No se encontró la dirección del servidor OCR. Comprueba la URL.';

  @override
  String ocrErrorStatus({required int status, required String details}) {
    return 'El servidor OCR devolvió el error $status: $details';
  }

  @override
  String get ocrErrorMalformedResponse =>
      'El servidor OCR envió una respuesta que Mekuru no puede leer. Asegúrate de que la URL apunte a un servidor OCR compatible.';

  @override
  String get ocrErrorServerUrlInvalid =>
      'La URL del servidor OCR no es válida. Usa una URL completa que empiece por http:// o https://.';

  @override
  String get ocrErrorSignInFailed =>
      'No se pudo iniciar sesión en el servicio de OCR.';

  @override
  String ocrErrorPageImageMissing({required String path}) {
    return 'No se pudo leer la imagen del manga «$path». Comprueba que la carpeta de imágenes del manga siga disponible.';
  }

  @override
  String ocrErrorPageImageAccessLost({required String path}) {
    return 'No se pudo leer la imagen del manga «$path» desde la carpeta que elegiste. Si cambió el acceso a la carpeta, vuelve a importar el manga.';
  }

  @override
  String get ocrErrorRecognitionFailed => 'No se pudo reconocer el texto.';

  @override
  String get localOcrImageUnsupported =>
      'El formato o el tamaño de la imagen de la página no se puede leer para el OCR.';

  @override
  String get localOcrTooManyFailures =>
      'Fallaron varias páginas seguidas, así que el escaneo se detuvo. El progreso está guardado.';

  @override
  String get localOcrBookChanged =>
      'El manga cambió o faltan sus archivos. Inicia un nuevo escaneo.';

  @override
  String get localOcrStillRunning =>
      'El OCR todavía se está ejecutando o deteniendo. Espera un momento y vuelve a intentarlo.';

  @override
  String get localOcrJobEnded => 'Este escaneo ya se detuvo o terminó.';

  @override
  String get localOcrDownloadNetwork =>
      'La descarga no pudo conectarse. Comprueba tu conexión a internet y vuelve a intentarlo.';

  @override
  String get localOcrDownloadDamaged =>
      'El archivo descargado estaba dañado. Vuelve a descargarlo.';

  @override
  String get localOcrModelInstallFailed =>
      'No se pudieron instalar los modelos descargados. Vuelve a intentarlo.';

  @override
  String get proErrorLoadAccess =>
      'No se pudo comprobar tu acceso a Pro. Vuelve a intentarlo más tarde.';

  @override
  String get proErrorOffline =>
      'No hay conexión a internet. Comprueba tu conexión y vuelve a intentarlo.';

  @override
  String get proErrorSignInRequired =>
      'Inicia sesión con Google antes de usar las funciones de pago del OCR.';

  @override
  String get proErrorAppCheck =>
      'Mekuru no pudo verificarse con el servidor. Espera unos minutos y vuelve a intentarlo.';

  @override
  String proErrorStore({required String store}) {
    return 'No se pudo conectar con $store. Vuelve a intentarlo más tarde.';
  }

  @override
  String get proErrorPurchasesUnavailable =>
      'Las compras no están disponibles en este dispositivo.';

  @override
  String get proErrorPurchaseNotStarted =>
      'La compra no se inició. Vuelve a intentarlo.';

  @override
  String proErrorPurchaseTimeout({required String store}) {
    return '$store no terminó la compra a tiempo. Si se te cobró, toca Restaurar compra.';
  }

  @override
  String get proPurchasePending =>
      'Tu pago se está procesando. Pro se desbloqueará automáticamente cuando se confirme.';

  @override
  String get proErrorPaymentDeclined =>
      'No se pudo procesar tu pago. Prueba con otro método de pago.';

  @override
  String get proErrorPurchaseCancelled => 'Se canceló la compra.';

  @override
  String get proErrorPurchaseNotConfirmed =>
      'No se pudo confirmar la compra. Toca Restaurar compra para volver a intentarlo.';

  @override
  String get proRestoreNothingFound =>
      'No se encontró ninguna compra de Pro en la cuenta de Google con la que iniciaste sesión en Google Play.';

  @override
  String get proRestoreNothingFoundIos =>
      'No se encontró ninguna compra de Pro en la cuenta de Apple con la que iniciaste sesión en el App Store.';

  @override
  String get proErrorSignInCancelled =>
      'Se canceló el inicio de sesión con Google.';

  @override
  String get proErrorTooManySignIns =>
      'Demasiados intentos recientes de inicio de sesión. Espera unos minutos y vuelve a intentarlo.';

  @override
  String settingsCustomOcrServerUnhealthy({required String status}) {
    return 'Conectado, pero /health devolvió el estado «$status» en lugar de «ok».';
  }

  @override
  String get downloadInterrupted =>
      'La descarga se interrumpió. Toca Descargar para volver a intentarlo.';

  @override
  String get downloadsDownloadComplete => 'Descarga completada.';

  @override
  String get downloadsDeleted => 'Eliminado.';

  @override
  String get downloadsDeleteFailed =>
      'No se pudieron eliminar los archivos. Vuelve a intentarlo.';

  @override
  String get downloadsEnhancedFuriganaInstalledRestart =>
      'Diccionario mejorado instalado. Reinicia la aplicación para usarlo.';

  @override
  String get downloadsEnhancedFuriganaInstalledLowRam =>
      'Diccionario mejorado instalado. Desactiva el modo de poca RAM y reinicia la aplicación para usarlo.';

  @override
  String get downloadsEnhancedFuriganaRemoved =>
      'Diccionario mejorado eliminado. Reinicia la aplicación para volver al diccionario incluido.';

  @override
  String get downloadNotFinished =>
      'La descarga no se completó. Vuelve a intentarlo.';

  @override
  String get commonNoSaveDialog =>
      'Este dispositivo no tiene selector de archivos, así que Mekuru no puede guardar archivos en el almacenamiento aquí.';

  @override
  String get downloadWaitingConnection => 'Esperando conexión a internet.';

  @override
  String get downloadRetrying =>
      'La descarga se interrumpió. Se volverá a intentar en breve…';

  @override
  String get downloadsWordFrequencySwitchedOff =>
      'Instalado, pero desactivado. Actívalo en Administrar diccionarios para ordenar los resultados de búsqueda.';

  @override
  String get localOcrCouldNotContinue =>
      'El OCR no pudo continuar. Vuelve a intentarlo.';

  @override
  String get serverErrorUnreadable =>
      'El servidor envió una respuesta que Mekuru no puede leer. Asegúrate de que la URL apunte a tu servidor Komga o Kavita.';

  @override
  String get serverErrorUnknown =>
      'No se pudo completar la solicitud. Vuelve a intentarlo.';

  @override
  String get serverErrorSecureConnection =>
      'No se pudo establecer una conexión segura con el servidor. Si no usa https, empieza su dirección con http://.';

  @override
  String get dictionaryImportUnreadable =>
      'Este archivo no se pudo leer como diccionario. Importa un diccionario Yomitan (.zip) o una colección (.json).';

  @override
  String get dictionaryImportFailed =>
      'No se pudo importar el diccionario. Vuelve a intentarlo.';

  @override
  String get settingsLowRamModeTitle => 'Modo de poca RAM';

  @override
  String get settingsLowRamModeSubtitle =>
      'Para lectores de tinta electrónica y dispositivos con 4 GB de RAM o menos';

  @override
  String get lowRamModeHintTitle => '¿Activar el modo de poca RAM?';

  @override
  String get lowRamModeHintBody =>
      'Este dispositivo tiene 4 GB de RAM o menos. El modo de poca RAM hace que Mekuru use menos memoria, así que es menos probable que Android lo cierre cuando cambies de app. Desactiva la traducción de frases, el OCR en el dispositivo, el diccionario de furigana mejorado y las animaciones. Puedes cambiarlo en Configuración › Modo de poca RAM.';

  @override
  String get lowRamModeHintDontShowAgain => 'No volver a mostrar';

  @override
  String get lowRamModeTurnOn => 'Activar';

  @override
  String get lowRamModeNotNow => 'Ahora no';

  @override
  String get lowRamModeCloseBody =>
      'El diccionario de furigana mejorado ocupa unos 250 MB de memoria hasta que Mekuru se cierra. Cierra Mekuru ahora para liberarla y vuelve a abrirlo.';

  @override
  String get lowRamModeCloseNow => 'Cerrar Mekuru ahora';

  @override
  String get lowRamModeOffHere => 'Desactivado en el modo de poca RAM';

  @override
  String get readerSearchTooltip => 'Buscar en el libro';

  @override
  String get readerSearchHint => 'Buscar en este libro';

  @override
  String get readerSearchNoResults => 'No hay coincidencias en este libro';

  @override
  String readerSearchResultCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coincidencias',
      one: '1 coincidencia',
    );
    return '$_temp0';
  }

  @override
  String readerSearchResultsCapped({required int count}) {
    return 'Se muestran las primeras $count coincidencias';
  }

  @override
  String get mangaDetectSpreadsTitle => 'Detectar páginas dobles';

  @override
  String get mangaDetectSpreadsSubtitle =>
      'Muestra solas las páginas anchas en la vista de dos páginas';

  @override
  String get mangaShiftSpreadsTitle => 'Desplazar las parejas una página';

  @override
  String get mangaShiftSpreadsSubtitle =>
      'Para libros cuyas páginas se emparejan mal';

  @override
  String get mangaBackgroundTitle => 'Fondo';

  @override
  String get mangaBackgroundBlack => 'Negro';

  @override
  String get mangaBackgroundGray => 'Gris';

  @override
  String get mangaBackgroundWhite => 'Blanco';

  @override
  String get mangaBackgroundAuto => 'Automático';

  @override
  String get mangaBackgroundBlur => 'Desenfoque';

  @override
  String get readerAddNote => 'Añadir nota';

  @override
  String get libraryDeleteBookFailed =>
      'No se pudo eliminar el libro. Sigue en tu biblioteca. Vuelve a intentarlo.';

  @override
  String get readerBookmarkDeleteFailed =>
      'No se pudo eliminar el marcador. Vuelve a intentarlo.';

  @override
  String get readerHighlightDeleteFailed =>
      'No se pudo eliminar el destacado. Vuelve a intentarlo.';

  @override
  String get readerNoteSaveFailed =>
      'No se pudo guardar la nota. Vuelve a intentarlo.';

  @override
  String get commonLoadFailed =>
      'No se pudo cargar. Cierra Mekuru y vuelve a abrirlo.';

  @override
  String get commonSearchFailed =>
      'La búsqueda no funcionó. Vuelve a intentarlo.';

  @override
  String commonExportFailed({required String format}) {
    return 'No se pudo exportar el $format. Vuelve a intentarlo.';
  }

  @override
  String get ocrDeleteFailed =>
      'No se pudo eliminar el texto del OCR. Vuelve a intentarlo.';

  @override
  String get libraryConvertToMangaFailed =>
      'No se pudo convertir el libro. Vuelve a intentarlo.';

  @override
  String get libraryCoverChangeFailed =>
      'No se pudo cambiar la portada. Vuelve a intentarlo.';

  @override
  String get libraryReadFolderFailed =>
      'No se pudo leer la carpeta. Vuelve a elegirla.';

  @override
  String get backupFullJobExportDoneTitle => 'Copia terminada';

  @override
  String get backupFullNotSavedTitle => 'La copia aún no está guardada';

  @override
  String backupFullNotSaved({required String size}) {
    return 'La copia completa ($size) está lista, pero aún no está guardada. Elige dónde guardarla.';
  }

  @override
  String get backupFullDiscardButton => 'Cerrar sin guardar';

  @override
  String get backupFullDiscardConfirm =>
      '¿Eliminar esta copia? No la has guardado en ningún sitio.';

  @override
  String get backupFullJobRestoreDoneTitle => 'Restauración lista';

  @override
  String get backupNotCreated =>
      'No se pudo crear la copia de seguridad. Vuelve a intentarlo.';

  @override
  String get backupExportNotFinished =>
      'No se pudo exportar la copia de seguridad. Vuelve a intentarlo.';

  @override
  String get backupFileNotOpened =>
      'No se pudo abrir el archivo. Vuelve a intentarlo.';

  @override
  String get backupRestoreNotFinished =>
      'No se pudo restaurar la copia de seguridad. Vuelve a intentarlo.';

  @override
  String get backupTooNew =>
      'Esta copia se creó con una versión más reciente de Mekuru. Actualiza Mekuru y vuelve a intentarlo.';

  @override
  String get backupFileUnreadable =>
      'No se puede leer este archivo de copia. Elige otro.';

  @override
  String get backupApplyNotFinished =>
      'No se pudieron actualizar los libros desde la copia. Vuelve a intentarlo.';

  @override
  String get backupFullNotStarted =>
      'No se pudo iniciar la copia completa. Vuelve a intentarlo.';

  @override
  String get backupFullRestoreNotStarted =>
      'No se pudo iniciar la restauración completa. Vuelve a intentarlo.';

  @override
  String get dictionaryManagerPendingBackupFailed =>
      'No se pudieron aplicar los ajustes de la copia. Vuelve a intentarlo.';

  @override
  String get libraryFavoriteChangeFailed =>
      'No se pudieron cambiar tus favoritos. Vuelve a intentarlo.';

  @override
  String get libraryRenameBookFailed =>
      'No se pudo renombrar el libro. Vuelve a intentarlo.';

  @override
  String get libraryRenameCollectionFailed =>
      'No se pudo renombrar la colección. Vuelve a intentarlo.';

  @override
  String get libraryDeleteCollectionFailed =>
      'No se pudo eliminar la colección. Vuelve a intentarlo.';

  @override
  String get libraryCreateCollectionFailed =>
      'No se pudo crear la colección. Vuelve a intentarlo.';

  @override
  String get libraryCollectionChangeFailed =>
      'No se pudo guardar el cambio en tus colecciones. Vuelve a intentarlo.';

  @override
  String get mangaPageImageLoadFailed =>
      'No se pudo cargar la imagen de esta página.';

  @override
  String get mangaReaderPagesMissing =>
      'Faltan los datos de las páginas de este manga. Vuelve a importar el manga.';

  @override
  String get readerStoppedWhileOpening =>
      'El lector se detuvo al abrir el libro. Toca Reintentar para volver a intentarlo.';

  @override
  String get readerBookFileUnreadable =>
      'Falta el archivo de este libro o no se puede leer. Vuelve a importar el libro.';

  @override
  String get readerCouldNotOpen =>
      'No se pudo abrir el libro. Toca Reintentar para volver a intentarlo.';

  @override
  String get userDictionaryName => 'Mis definiciones';

  @override
  String get userDictionarySubtitle => 'Definiciones que has añadido';

  @override
  String get userDictionaryDeleteBody =>
      '¿Eliminar Mis definiciones?\nSe perderán todas las definiciones que escribiste. Esta acción no se puede deshacer.';

  @override
  String get userDefinitionAdd => 'Añadir mi definición';

  @override
  String get userDefinitionEdit => 'Editar mi definición';

  @override
  String get userDefinitionTermLabel => 'Palabra';

  @override
  String get userDefinitionReadingLabel => 'Lectura (opcional)';

  @override
  String get userDefinitionDefinitionLabel => 'Definición';

  @override
  String userDefinitionDeleteTitle({required String term}) {
    return '¿Eliminar tu definición de “$term”?';
  }

  @override
  String get wordAudioPlayTooltip => 'Reproducir el audio de la palabra';

  @override
  String get wordAudioFailed =>
      'No se pudo reproducir el audio de esta palabra.';

  @override
  String wordAudioMobileBody({required String size}) {
    return 'El audio de palabras necesita una lista de palabras de $size. Estás usando datos móviles o un punto de acceso, así que descargarla puede consumir tu plan de datos.';
  }

  @override
  String get wordAudioTitle => 'Audio de palabras';

  @override
  String get wordAudioDescription =>
      'Una voz de IA lee en voz alta las palabras del diccionario. Esta lista de palabras se necesita una sola vez; el sonido de cada palabra se descarga luego al tocar su altavoz. El acento tonal es del dialecto de Tokio y puede fallar en las palabras menos comunes.';

  @override
  String get wordAudioReady =>
      'Lista de palabras instalada. Toca el altavoz en una consulta.';

  @override
  String get aboutWordAudioTitle => 'Audio de palabras';

  @override
  String get aboutWordAudioDescription =>
      'El audio de palabras se genera con IA usando Google Cloud Text-to-Speech. No es la grabación de una persona. El acento tonal es del dialecto de Tokio y puede fallar en las palabras menos comunes.';

  @override
  String get aboutWordAudioVoiceLabel => 'Voz: ';

  @override
  String get aboutWordAudioAccentsLabel => 'Acento tonal: ';

  @override
  String get aboutWordAudioOtherAccentsLabel => 'Acento de otras palabras: ';

  @override
  String get aboutWordAudioWordsLabel => 'Lista de palabras: ';

  @override
  String get ankidroidDataSourceWordAudio => 'Audio de la palabra';

  @override
  String get ankidroidWordAudioPreview => 'Audio de esta palabra';

  @override
  String ankidroidPitchGraphPreview({required String readings}) {
    return 'Gráfico de acento de tono de $readings';
  }

  @override
  String get wordAudioAnkiFailed =>
      'La tarjeta se envió sin audio porque no se pudo añadir el audio de la palabra.';

  @override
  String get wordAudioPackTitle => 'Paquete sin conexión de audio de palabras';

  @override
  String get wordAudioPackDescription =>
      'El audio de todas las palabras en este dispositivo, para que el altavoz y las tarjetas de Anki funcionen sin conexión.';

  @override
  String get wordAudioPackReady =>
      'Instalado. El audio de palabras funciona sin conexión.';

  @override
  String wordAudioPackWarning({required String size}) {
    return 'Esta descarga ocupa $size y se queda en tu dispositivo. El audio de palabras funciona sin ella: cada palabra se descarga entonces al tocar su altavoz.';
  }

  @override
  String wordAudioPackMobileBody({required String size}) {
    return 'El paquete sin conexión ocupa $size. Estás usando datos móviles o un punto de acceso, así que descargarlo puede consumir tu plan de datos.';
  }

  @override
  String get wordAudioPackFailedTitle =>
      'Falló la descarga del audio de palabras';

  @override
  String get backgroundWorkWordAudio => 'Descargando audio de palabras';

  @override
  String get dictionarySearchByRadical => 'Buscar por radical';

  @override
  String get radicalPickerHint => 'Toca las partes que ves en el kanji';

  @override
  String radicalPickerMatches({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString kanji coinciden',
      one: '$countString kanji coincide',
    );
    return '$_temp0';
  }

  @override
  String get aboutRadkfileLabel => 'Búsqueda por radical (RADKFILE/KRADFILE): ';

  @override
  String get dictionarySearchByHandwriting => 'Dibujar un kanji';

  @override
  String get handwritingHint =>
      'Escribe un kanji, en el orden de trazos si puedes';

  @override
  String get handwritingUndoStroke => 'Deshacer trazo';

  @override
  String handwritingMobileDataBody({required String size}) {
    return 'El modelo de escritura a mano ocupa unos $size. Estás con datos móviles o un punto de acceso, así que descargarlo puede consumir tu plan de datos.';
  }

  @override
  String get downloadsHandwritingTitle => 'Reconocimiento de escritura a mano';

  @override
  String downloadsHandwritingDescription({required String size}) {
    return 'Dibuja kanji para buscarlos. Modelo ML Kit de Google, unos $size';
  }

  @override
  String get downloadsHandwritingDownloaded =>
      'Dibuja kanji en la búsqueda del diccionario y en las consultas';

  @override
  String get downloadsDeleteHandwritingTooltip =>
      'Eliminar el modelo de escritura a mano';

  @override
  String get downloadsDeleteHandwritingTitle =>
      'Eliminar modelo de escritura a mano';

  @override
  String get downloadsDeleteHandwritingBody =>
      '¿Eliminar el modelo de reconocimiento de escritura a mano? Puedes volver a descargarlo más tarde.';

  @override
  String get downloadsHandwritingAttributionPrefix =>
      'Reconocimiento de escritura a mano: ';
}
