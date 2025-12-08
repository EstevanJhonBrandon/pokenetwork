1. Arquitectura General del Proyecto
Pokenetwork
│
├── database/
│   ├── ddl/               # Creación de esquema, tablas, constraints, índices
│   ├── dml/               # Inserciones base, seeds y datos de prueba
│   ├── modelo_logico/     # Diagramas y definiciones lógicas
│   └── modelo_fisico/     # Definición física, tipos, claves, storage
│
├── backups/
│   ├── completos/
│   ├── diferenciales/
│   └── incrementales/
│
├── airflow/
│   └── dags/
│       └── backup_dag.py  # DAG para ejecución de respaldos automatizados
│
├── backend/
│   ├── src/               # Código del microservicio
│   ├── config/            # Variables de entorno y parámetros de conexión
│   └── docker/            # Archivos Dockerfile y configuración de imágenes
│
├── monitoring/
│   ├── pgadmin/           # Configuración y screenshots
│   ├── logs/              # Logs del sistema, queries y diagnósticos
│   └── evidencias/        # EXPLAIN, índices, vacuum, etc.
│
└── README.md              # Este archivo

2. Requerimientos del Sistema
  Software
    -Docker y Docker Compose
    -PostgreSQL 14+
    -Python 3.10+ (para Airflow y herramientas internas)
    -Node.js si se ejecuta backend localmente

  Servicios incluidos
    -PostgreSQL
    -PgAdmin
    -Backend (microservicio REST)
    -Airflow (Scheduler + Webserver)

3. Instalación y Puesta en Marcha
3.1 Clonar el proyecto
git clone https://github.com/tu_usuario/pokenetwork.git
cd pokenetwork

3.2 Configurar variables de entorno
Crear el archivo .env en la raíz o dentro del backend, según se requiera:
POSTGRES_USER=admin
POSTGRES_PASSWORD=admin
POSTGRES_DB=pokenetwork
POSTGRES_PORT=5432
DATABASE_URL=postgresql://admin:admin@postgres:5432/pokenetwork

3.3 Levantar los servicios con Docker
docker-compose up -d

Servicios Disponibles:
| Servicio | URL                                              |
| -------- | ------------------------------------------------ |
| Backend  | [http://localhost:3000/](http://localhost:3000/) |
| PgAdmin  | [http://localhost:5050/](http://localhost:5050/) |
| Airflow  | [http://localhost:8080/](http://localhost:8080/) |


4. Base de Datos
4.1 Estructura SQL

Los scripts principales están en:
database/ddl/

Incluyen:
  -Definición de tablas
  -LLaves primarias y foráneas
  -Índices y restricciones
  -Vistas
  -Roles y permisos
  -Creación del esquema principal
  
  Para ejecutar todo el esquema:
  psql -U admin -d pokenetwork -f database/ddl/schema.sql

4.2 Carga inicial de datos
psql -U admin -d pokenetwork -f database/dml/seeds.sql


5. Respaldo y Recuperación

5.1 Esquema de respaldos implementado
| Tipo        | Frecuencia | Ubicación                 |
| ----------- | ---------- | ------------------------- |
| Completo    | Semanal    | `/backups/completos/`     |
| Diferencial | Diario     | `/backups/diferenciales/` |
| Incremental | Cada hora  | `/backups/incrementales/` |

Ejemplo de comando manual para backup completo:
pg_dump -U admin -F c pokenetwork > backups/completos/backup_full_$(date +%Y%m%d).dump


6. Automatización con Airflow

El DAG ubicado en:
airflow/dags/backup_dag.py

Realiza:
  -Respaldo según calendario
  -Verificación de éxito/error
  -Notificación a Slack en caso de fallo
  -Mantenimiento opcional del motor (vacuum, analyze)

Para ver el DAG:
  1-Abrir Airflow en http://localhost:8080
  2-Activar el DAG backup_dag
  3-Ver historial de ejecución y logs

7. Backend – Acceso a Datos

El backend se conecta a PostgreSQL mediante un pool de conexiones.

Principales características:
  -Endpoints REST para lectura/escritura
  -Sanitización de entradas
  -Prepared statements
  -Manejo de errores centralizado 
  -Dockerizado para despliegue consistente

Para ejecutarlo localmente:
cd backend
npm install
npm run dev

8. Monitoreo y Administración

Dentro de monitoring/ se incluyen evidencias de:
  -Estado del sistema en PgAdmin
  -EXPLAIN/EXPLAIN ANALYZE de consultas
  -Pruebas de rendimiento
  -Uso de índices
  -Logs del servidor
  -Mantenimiento de tablas (VACUUM, ANALYZE)

9. Notas Técnicas y Comentarios del Código

El proyecto contiene comentarios técnicos en:
  -Scripts SQL (acciones administrativas, justificación de índices, normalización)
  -Backend (explicación de cada endpoint, conexión, errores)
  -DAG de Airflow (descripción del flujo, dependencias y parámetros)
  -Dockerfiles (razón de cada instrucción)

Ejemplo:
-- Índice para acelerar búsquedas por nombre de Pokémon
CREATE INDEX idx_pokemon_name
ON pokemon(name);

// Pool de conexiones para evitar crear conexiones repetidamente
const pool = new Pool({ connectionString: process.env.DATABASE_URL });
