# Migraciones
Aplicar archivos SQL por orden de versión en un proyecto Supabase de desarrollo verificado. Las cuatro migraciones se aplicaron en resqfood-dev; no editarlas retrospectivamente.
No ejecutar tests/standalone_bootstrap.sql contra Supabase: solo prepara el arnés PostgreSQL temporal.
El seed no forma parte de las migraciones; requiere opt-in explícito. Ver docs/SUPABASE_SETUP.md.
