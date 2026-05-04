# Monogoto Rails

App Rails 8.1.3 con autenticación integrada (login, registro, recuperación de contraseña), PostgreSQL y Tailwind CSS v4. Completamente contenedorizada con Docker.

## Requisitos

- Docker + Docker Compose

No se necesita Ruby ni PostgreSQL instalados localmente.

## Instalación

```bash
cp .env.example .env
# Editar .env — poner en RAILS_MASTER_KEY el contenido de config/master.key
docker compose up -d
```

App disponible en **http://localhost:3001**

## Comandos de desarrollo

```bash
# Iniciar / detener
docker compose up -d
docker compose down

# Consola Rails
docker compose exec app rails console

# Migraciones
docker compose exec app rails db:migrate

# Tests
docker compose exec app rails test
docker compose exec app rails test test/models/user_test.rb:12

# Lint
docker compose exec app bin/rubocop

# CI completo (lint + seguridad + tests)
docker compose exec app bin/ci
```

> Después de correr `rails generate` dentro del contenedor, corregir permisos:
> ```bash
> docker run --rm -v $(pwd):/rails busybox chown -R 1000:1000 /rails
> ```

## Stack

| Capa | Tecnología |
|------|-----------|
| Framework | Rails 8.1.3 |
| Lenguaje | Ruby 3.3 |
| Base de datos | PostgreSQL 16 |
| CSS | Tailwind CSS v4 (standalone, sin Node) |
| JS | Importmap + Hotwire (Turbo + Stimulus) |
| Jobs / Cache / Cable | Solid Queue / Solid Cache / Solid Cable |
| Servidor web | Puma + Thruster (prod) |

## Autenticación

Implementada con `rails generate authentication` (sin Devise).

| Ruta | Acción |
|------|--------|
| `GET /session/new` | Página de login |
| `POST /session` | Iniciar sesión |
| `DELETE /session` | Cerrar sesión |
| `GET /registration/new` | Página de registro |
| `POST /registration` | Crear cuenta |
| `GET /passwords/new` | Recuperar contraseña |

Todas las rutas requieren autenticación por defecto. Usar `allow_unauthenticated_access` en controladores para excluir.

## Producción

```bash
# Construir e iniciar (requiere .env con valores de producción)
docker compose -f docker-compose.prod.yml up -d
```

Stack de producción: Nginx → Thruster → Puma. Bases de datos PostgreSQL separadas para app, caché, cola y cable.
