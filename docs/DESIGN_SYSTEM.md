# Sistema de diseño
Material 3: AppTheme.light. Paleta y dimensiones: lib/core/theme/app_tokens.dart. Tipografía Roboto, jerarquía de encabezados, títulos, cuerpo y etiquetas en app_theme.dart. La configuración no descarga fuentes mediante paquetes adicionales.
Verde #206A45 sobre blanco para acciones; texto #202C26 sobre #F6F5EE; verde claro y naranja reservados para superficies, no texto de bajo contraste.
Padding 16 compacto / 48 amplio, breakpoint 600, ancho máximo 960, radios 24/16, controles mínimo 48. Se respeta el escalado de texto. AppScaffold evita desbordamiento vertical mediante scroll; sus hijos no deben usar Expanded vertical sin restricciones.

| Componente | Uso |
|---|---|
| AppButton | label/onPressed; isLoading deshabilita acción y anuncia carga |
| AppTextField | controller, validator, onChanged, onSubmitted, autofillHints, teclado y texto oculto; dentro de Form |
| AppLoading | Mensaje y progreso indeterminado con anuncio semántico |
| AppErrorState | AppFailure seguro y reintento opcional |
| AppEmptyState | Título, mensaje e icono sin depender únicamente del color |
| AppScaffold | SafeArea, AppBar opcional (título centrado opcional), scroll, padding y límite de ancho |
| PriceDisplay | priceInCents y originalPriceInCents opcional, USD, semántica y tachado |
| SectionHeader | Título semántico y subtítulo opcional; admite alineación centrada |
| NetworkImagePlaceholder | URL HTTPS opcional, etiqueta semántica obligatoria, relación de aspecto y alternativas |

Ejemplo: AppButton(label: 'Reintentar', onPressed: viewModel.initialize).
Ejemplo: AppTextField(label: 'Nombre', validator: FormValidators.requiredText).
Las muestras de precios en pruebas son datos de componentes, no ofertas reales.

## Detalle de reserva
Tarjetas Material con separación de 16 px y relleno de 20 px. Encabezado con icono y título adaptable; tarjeta de estado destacada con primaryContainer. Cada producto muestra cantidad, precio unitario, subtotal e información alimentaria. Pago, código y cancelación tienen tarjetas independientes. Altura flexible, sin truncar información de retiro ni alérgenos.

## Tarjeta de detalle compartida
AppDetailCard en core/widgets centraliza el patrón anterior de reservas. Establecimientos: presentación y ubicación/contacto; productos: presentación, precio, alérgenos, conservación y negocio; ofertas: además disponibilidad, horario y acción de reserva. Las colecciones relacionadas conservan sus tarjetas de catálogo. Encabezados flexibles y contenido completo, sin alturas fijas.

## Navegación principal
AppBottomNavigation utiliza NavigationBar Material 3 de 72 px, cinco iconos con indicador de selección y etiquetas visuales ocultas. Los nombres siguen disponibles mediante semántica y tooltips. Se coloca en bottomNavigationBar de AppScaffold, fuera del contenido desplazable y respetando el área segura del dispositivo. Disponible en catálogo, reservas y perfil; ausente en formularios de acceso.
