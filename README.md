# 🔴⚪ PokéNetwork

![PostgreSQL](https://img.shields.io/badge/postgres-%23316192.svg?style=for-the-badge&logo=postgresql&logoColor=white)
![Docker](https://img.shields.io/badge/docker-%230db7ed.svg?style=for-the-badge&logo=docker&logoColor=white)
![Python](https://img.shields.io/badge/python-3670A0?style=for-the-badge&logo=python&logoColor=ffdd54)
![NodeJS](https://img.shields.io/badge/node.js-6DA55F?style=for-the-badge&logo=node.js&logoColor=white)
![Airflow](https://img.shields.io/badge/Airflow-017CEE?style=for-the-badge&logo=Apache%20Airflow&logoColor=white)

> **Proyecto integral de Administración de Bases de Datos**
> *Incluye backend, automatización de backups con Airflow y monitoreo.*

---

## 1. Arquitectura General del Proyecto

```txt
📁 pokenetwork
 ┣ 📁 database
 ┃ ┣ 📁 ddl
 ┃ ┣ 📁 dml
 ┃ ┣ 📁 modelo_logico
 ┃ ┗ 📁 modelo_fisico
 ┣ 📁 backups
 ┃ ┣ 📁 completos
 ┃ ┣ 📁 diferenciales
 ┃ ┗ 📁 incrementales
 ┣ 📁 airflow
 ┃ ┗ 📁 dags
 ┣ 📁 backend
 ┃ ┣ 📁 src
 ┃ ┣ 📁 config
 ┃ ┗ 📁 docker
 ┣ 📁 monitoring
 ┃ ┣ 📁 pgadmin
 ┃ ┣ 📁 logs
 ┃ ┗ 📁 evidencias
 ┗ 📄 README.md
```

## 2. Requerimientos del Sistema

### Software
- Docker y Docker Compose
- PostgreSQL 14+
- Python 3.10+ (para Airflow y herramientas internas)
- Node.js (si se ejecuta backend localmente)

### Servicios incluidos
- PostgreSQL
- PgAdmin
- Backend (microservicio REST)
- Airflow (Scheduler + Webserver)

## 3. Instalación y Puesta en Marcha

### 3.1 Clonar el proyecto
```bash
git clone https://github.com/tu_usuario/pokenetwork.git
cd pokenetwork
```

### 3.2 Configurar variables de entorno
Crear el archivo `.env` en la raíz o dentro del backend, según se requiera:

```properties
POSTGRES_USER=admin
POSTGRES_PASSWORD=admin
POSTGRES_DB=pokenetwork
POSTGRES_PORT=5432
DATABASE_URL=postgresql://admin:admin@postgres:5432/pokenetwork
```

### 3.3 Levantar los servicios con Docker
```bash
docker-compose up -d
```

### Servicios Disponibles
| Servicio | URL |
| -------- | --- |
| Backend  | [http://localhost:3000/](http://localhost:3000/) |
| PgAdmin  | [http://localhost:5050/](http://localhost:5050/) |
| Airflow  | [http://localhost:8080/](http://localhost:8080/) |

## 4. Base de Datos

### 4.1 Estructura SQL
Los scripts principales están en `database/ddl/`. Incluyen:
- Definición de tablas
- Llaves primarias y foráneas
- Índices y restricciones
- Vistas, Roles y permisos

Para ejecutar todo el esquema:
```bash
psql -U admin -d pokenetwork -f database/ddl/schema.sql
```

### 4.2 Carga inicial de datos
```bash
psql -U admin -d pokenetwork -f database/dml/seeds.sql
```

## 5. Respaldo y Recuperación

### 5.1 Esquema de respaldos implementado

| Tipo | Frecuencia | Ubicación |
|Data | ---------- | --------- |
| Completo | Semanal | `/backups/completos/` |
| Diferencial | Diario | `/backups/diferenciales/` |
| Incremental | Cada hora | `/backups/incrementales/` |

Ejemplo de comando manual para backup completo:
```bash
pg_dump -U admin -F c pokenetwork > backups/completos/backup_full_$(date +%Y%m%d).dump
```

## 6. Automatización con Airflow

El DAG ubicado en `airflow/dags/backup_dag.py` realiza:
1. Respaldo según calendario
2. Verificación de éxito/error
3. Notificación a Slack en caso de fallo
4. Mantenimiento opcional del motor (vacuum, analyze)

**Para ver el DAG:**
1. Abrir Airflow en [http://localhost:8080](http://localhost:8080)
2. Activar el DAG `backup_dag`
3. Ver historial de ejecución y logs

## 7. Backend – Acceso a Datos

El backend se conecta a PostgreSQL mediante un pool de conexiones.

**Principales características:**
- Endpoints REST para lectura/escritura
- Sanitización de entradas
- Prepared statements
- Manejo de errores centralizado 
- Dockerizado para despliegue consistente

Para ejecutarlo localmente:
```bash
cd backend
npm install
npm run dev
```

## 8. Monitoreo y Administración

Dentro de `monitoring/` se incluyen evidencias de:
- Estado del sistema en PgAdmin
- EXPLAIN/EXPLAIN ANALYZE de consultas
- Pruebas de rendimiento
- Uso de índices
- Logs del servidor

## 9. Notas Técnicas y Comentarios del Código

El proyecto contiene comentarios técnicos detallados.

**Ejemplo SQL:**
```sql
-- Índice para acelerar búsquedas por nombre de Pokémon
CREATE INDEX idx_pokemon_name
ON pokemon(name);
```

**Ejemplo Backend (Node.js):**
```javascript
// Pool de conexiones para evitar crear conexiones repetidamente
const pool = new Pool({ connectionString: process.env.DATABASE_URL });
```
