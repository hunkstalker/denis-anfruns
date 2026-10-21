# Implementación de Devlog: Docker desde Cero (docker-basics)

**Slug del proyecto**: `docker-basics`
**Título de la serie**: "Docker desde Cero"
**Objetivo**: Aprender Docker desde cero total, de forma didáctica y verificable, para después poder aplicarlo a escenarios reales (Liferay, bases de datos, stacks de desarrollo). Es el **devlog prerrequisito** de `liferay-basics`.

---

## Filosofía del Devlog

- **Aprender verificando**: cada capítulo termina con un hito visible que el lector puede comprobar (página en el navegador, logs, datos persistentes tras un reinicio).
- **Todo nuevo**: se asume que el lector viene sin experiencia en Docker. Conceptos (imágenes, capas, contenedores, volúmenes, redes) se explican desde el principio y de forma profunda, no como "magia".
- **Rutas/libres**: a diferencia de otros devlogs, aquí NO se dependa de una ruta concreta de máquina. El lector elige su carpeta de trabajo. Los ejemplos usan la ruta relativa del shell para no atar a nadie.
- **Base preparada**: este devlog coloca al lector justo en el punto de partida del devlog `liferay-basics`, donde Docker se usará para levantar Liferay CE con MySQL.

---

## INVENTARIO DE CONTENIDO (antes de fijar capítulos)

Listado completo del temario que se quiere enseñar:

### Conceptos (teoría)
1. Problema "funciona en mi máquina": entornos inconsistentes
2. Virtualización: máquinas virtuales vs contenedores (kernel compartido, aislamiento)
3. Imagen vs contenedor: plantilla inmutable vs instancia en ejecución
4. Capas de imagen (*layers*), sistema de copia sobre escritura, cache
5. Registro de imágenes (Docker Hub), tags y versionado
6. Ciclo de vida del contenedor: created, running, paused, exited; procesos pid 1
7. Filesystem efímero del contenedor y por qué existen los volúmenes
8. Bind mounts vs named volumes; dónde vive un volumen en el host
9. Dockerfile y construcción de imágenes propias (FROM, COPY, EXPOSE, CMD)
10. Orquestación básica con Docker Compose: servicios, redes, dependencias, healthchecks
11. Variables de entorno de contenedor
12. Buenas prácticas: .dockerignore, .env, restart policies, limpieza de recursos

### Práctica/Comandos
- `docker run` (con `-d`, `-it`, `-p`, `--name`, `--rm`, `-v`, `-m`)
- `docker ps`, `docker ps -a`, `docker logs`, `docker stop`, `docker start`, `docker rm`, `docker exec`
- `docker images`, `docker pull`, `docker build`, `docker tag`, `docker system prune`
- `docker volume ls`, `docker volume inspect`
- `docker compose up -d`, `docker compose ps`, `docker compose logs`, `docker compose down`, `docker compose config`, `docker compose restart`

### Proyecto práctico (hilo conductor)
- Un stack de dos servicios con la imagen propia del lector (`web` de Nginx con HTML custom)
- Una base de datos MySQL real con persistencia comprobable vía `adminer`
- Verificación final: crear datos → `down` → `up` → los datos siguen ahí

---

## ROADMAP / CAPÍTULOS

### Intro — ¿Por qué Docker? ✅ (planificado)
- **Enfoque**: manifiesto. El problema de los entornos inconsistentes, qué vamos a conseguir, requisitos (instalar Docker Desktop, en Windows con WSL2).
- **Densidad**: Baja (sin código).

### Part 1 — Contenedores e imágenes
- **Enfoque**: teoría de virtualización ligera + primeros comandos con `nginx`.
- **Verificación**: `nginx` corriendo en `http://localhost:8080` y manipular su ciclo de vida.
- **Densidad**: Media.

### Part 2 — Persistencia con volúmenes
- **Enfoque**: filesystem efímero, bind mounts vs named volumes. Montar HTML local en Nginx y un volumen para datos.
- **Verificación**: editar un archivo desde tu máquina se refleja en el contenedor; un volumen sobrevive a `docker rm`.
- **Densidad**: Media.

### Part 3 — Tu primera imagen
- **Enfoque**: Dockerfile línea a línea, build, tag, capas y cache.
- **Verificación**: imagen propia construida con `docker build` que sirve tu HTML en el navegador.
- **Densidad**: Alta (es donde se entiende el modelo mental de imágenes).

### Part 4 — Compose: el stack
- **Enfoque**: orquestación multicontenedor con `compose.yaml`. Servicios `web` (imagen propia), `db` (MySQL) y `adminer` (UI de base de datos). Redes y healthchecks.
- **Verificación**: `adminer` conectado a MySQL desde el navegador; los servicios se relacionan por nombre.
- **Densidad**: Alta.

### Part 5 — Cierre y buenas prácticas
- **Enfoque**: recap del modelo mental, `.env`, `restart: unless-stopped`, limpieza (`prune`), y la **prueba de persistencia**: insertar datos, `down`, `up` y comprobar que siguen ahí.
- **Verificación**: datos sobreviven al ciclo completo. Puente hacia `liferay-basics`.
- **Densidad**: Media.

---

## DOCUMENTACIÓN DE CADA CAPÍTULO (notas de desarrollo)

### Intro
- Mensaje clave: Docker no es "otra cosa que instalar", es la solución de un dolor real (entornos inconsistentes, onboarding, reproducción de bugs).
- Requisitos: Docker Desktop (Windows/Mac) o Docker Engine (Linux). En Windows: WSL2.
- Comprobación inicial: `docker --version` y `docker run hello-world`.
- SEO: términos "qué es docker", "docker para principiantes", "docker desarrollo".

### Part 1
- Explicar antes de correr: qué es una imagen (plantilla), qué es un contenedor (proceso aislado con su propio FS).
- Concepto de puertos: el contenedor no expone nada por defecto; `-p host:contenedor`.
- `-d` para despegar la terminal, `logs` para ver, `exec` para entrar.
- Ciclo de vida: `stop`, `start`, `rm`. Por qué eliminar contenedores no es peligroso (son desechables por diseño; los datos van en volúmenes → Part 2).
- Cuidar el Command: PowerShell nota sobre `$(pwd)` (en PowerShell usa `${PWD}` o rutas absolutas).

### Part 2
- El FS del contenedor es efímero: cualquier cambio muere al eliminarlo.
- Bind mount: compartir carpeta del host (`-v C:\ruta\html:/usr/share/nginx/html`).
- Named volume: `-v mi-volumen:/ruta/contenedor`, Docker gestiona la ubicación en el host.
- Verificación práctica: `docker volume ls` + `docker volume inspect`.
- Callout de error común: `docker run` con volumen + imagen ya construida no "actualiza la imagen"; los volúmenes viven fuera del ciclo de vida del contenedor.

### Part 3
- El Dockerfile como receta reproducible. Desglosar cada instrucción.
- Orden de instrucciones y cache: lo que cambia (COPY de código) va al final.
- `.dockerignore` para no mandar basura al build.
- Ejemplo de proyecto: carpeta `mi-sitio/` con `index.html` + `Dockerfile`.
- `docker build -t mi-web:1.0 .` y correrla. Aspecto del `docker images`.
- Tagging y mención de registros (sin profundizar push todavía).

### Part 4
- Compose = definir el stack en YAML en vez de memorizar `docker run` gigantes.
- Servicios `web` (imagen propia de la part 3), `db` (mysql:8.4) y `adminer`.
- Variables de entorno (`MYSQL_ROOT_PASSWORD`, `MYSQL_DATABASE`).
- `healthcheck` + `depends_on: condition: service_healthy` (por qué "depende de" no basta).
- Redes: los servicios se ven por nombre de servicio.
- CLI de compose: up -d, ps, logs, down.

### Part 5
- Recap visual del modelo mental (imágenes → contenedores → volúmenes → compose).
- `.env` para secretos y settings; `docker compose config` para validar.
- `restart: unless-stopped` y por qué no es magia.
- Limpieza: `docker system prune` y amigos.
- Prueba final de persistencia (insertar datos en adminer, `down`, `up`).
- Puente: "en el próximo devlog, esto mismo será Liferay + MySQL".

---

## REQUISITOS SEO Y PALABRAS CLAVE

- Términos objetivo: "docker para principiantes", "qué es docker compose", "volúmenes docker explicados", "crear imagen docker propia", "docker tutorial escrito".
- Intención de búsqueda: personas que empiezan Docker y prefieren leer/explicar antes de ejecutar.
- Estructura H2 orientada: "¿Qué es una imagen?", "¿Contenedor vs máquina virtual?", "¿Por qué usar volúmenes?".

---

## NOTAS FINALES

- **Solo `es.mdx`** como master. Traducciones `en`/`ca` solo bajo petición explícita.
- Componentes permitidos: `<CodeTabs>` (progresiones/comparativas) y `<Callout>` (info secundaria, trampas, tips). Nada de bloques de código markdown para código real mostrable.
- Capitulos en `draft: true` hasta revisión del usuario.
- La serie `docker-basics` será referenciada desde `liferay-basics` (part 1).