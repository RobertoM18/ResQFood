# ADR-003 — Backend y seguridad inicial
Fecha: 2026-12-01. Fase 2 autorizada expresamente por el propietario; reemplaza la fase 2 de Auth propuesta en el roadmap. Pantallas de Auth quedan para una fase posterior.
Destino confirmado: resqfood-dev / zdfvzywralbmaxltmtio, organización HACK, us-east-1, ACTIVE_HEALTHY. Inicialmente cero usuarios, buckets, tablas públicas y migraciones.

## SQL y autorización
Diez tablas MVP con UUID, timestamptz, numeric(12,2), FKs, CHECK, índices y RLS. Se rechaza NaN y fechas infinitas. No se implementan entidades futuras.
Roles: consumer/admin; la cuenta nueva recibe consumer por trigger ignorando role/status de user_metadata. Membresías owner/manager/staff mediante administración de confianza. No hay escritura cliente para roles, membresías, categorías ni aprobación de establecimientos. El bootstrap administrativo se hace mediante SQL revisado por propietario, nunca mediante metadatos del registro ni Flutter.
Managers/owners gestionan catálogo/publicación; cualquier miembro activo puede confirmar una entrega de su negocio excepto su propia reserva.
Las RPC críticas son SECURITY DEFINER con search_path vacío, identidad y usuario activo obligatorios, ejecución revocada a PUBLIC/anon. Es intencional que authenticated las ejecute: el cliente no puede escribir stock, reservas, detalles ni hashes.
Reservas de un solo negocio, entre 1 y 20 ofertas distintas, inventario bloqueado por UUID ordenado, precio y total servidor. Idempotencia por usuario+UUID y fingerprint de cantidades/ofertas/código. No permitir un reintento con datos distintos.
Código de retiro: el futuro cliente debe generar un UUID v4 criptográficamente aleatorio por solicitud, conservarlo junto con su clave de idempotencia durante reintentos y enviarlo al servidor. Solo SHA-256 se persiste; no existe endpoint para recuperar el secreto. La UI deberá mostrarlo/permitir guardarlo al reservar; recuperación o rotación requeriría una nueva RPC autorizada. No usar números cortos ni UUID predecibles. En esta fase no hay UI de reserva.
Cancelación: solo comprador activo antes del inicio del retiro; repetir cancelación es inocuo. Restituir stock únicamente si oferta/producto/categoría/negocio siguen comercializables. Entrega: miembro distinto del comprador, estado confirmed, dentro de ventana, código correcto/no vencido/no usado y alimento aún apto.
Estados: confirmed → cancelled o delivered. Vencimiento se determina con pickup_end; no hay job que devuelva stock automáticamente ni contabilice impacto. Futuras estadísticas deberán filtrar delivered.

## Storage
Buckets privados de 5 MiB, JPEG/PNG/WebP, sin SVG. Ruta establecimiento UUID/archivo; producto establecimiento UUID/producto UUID/archivo. Lectura de imágenes de catálogo aprobado o miembros autorizados; subida/cambio/borrado solo owner/manager de ese negocio. URL firmada o descarga autenticada; no usar getPublicUrl de bucket privado. Restricciones MIME/extensión no sustituyen inspección de contenido: el flujo futuro de subida debe decodificar/reencodificar imágenes y validar dimensiones antes de permitir su publicación.

## SDK
supabase_flutter 2.18.3 estable; no usar v3 prerelease ni ejemplos incompatibles. Código instalado revisado: tanto LocalStorage como PKCE usan SharedPreferences por defecto. Se reemplazan ambos.
flutter_secure_storage 11.2.0 para Android (almacenamiento cifrado; no escritura de tokens en SharedPreferences desde la app). Chrome usa memoria porque WebCrypto del paquete se declara experimental. Recargar Chrome elimina sesión; no afirmar persistencia web segura.
Sesión/PKCE tienen espacio de nombres por proyecto y entorno. Sin negocio local. Autodetección de enlaces Auth desactivada hasta definir redirects y pantallas. Inicialización incluye RPC backend_health real; inicializar el SDK no se toma por prueba de conectividad.
