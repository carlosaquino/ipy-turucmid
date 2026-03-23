# PRD — TuRuc Middleware

## 1. Resumen ejecutivo

Middleware Python liviano que actúa como proxy local de los servicios de [turuc.com.py](https://turuc.com.py). Al ejecutar un solo archivo `.py`, el usuario dispone localmente de todos los endpoints de TuRuc expuestos como una API REST con documentación Swagger integrada.

---

## 2. Problema que resuelve

- Aplicaciones internas necesitan consultar datos de contribuyentes (RUC Paraguay) sin depender directamente de `turuc.com.py`.
- Se requiere un punto de acceso local que centralice y re-exponga los servicios de TuRuc en la red local o en un servidor propio.

---

## 3. Objetivo

> Donde corra el `.py`, ya están disponibles localmente los mismos servicios que expone TuRuc.

---

## 4. Stack técnico

| Componente       | Elección    | Justificación                              |
|------------------|-------------|---------------------------------------------|
| Framework web    | **FastAPI**  | Async, liviano, Swagger automático          |
| Cliente HTTP     | **httpx**    | Async, moderno, compatible con FastAPI      |
| Servidor ASGI    | **uvicorn**  | Standard para FastAPI, fácil de embeber     |
| Dependencias     | 3 paquetes   | `fastapi`, `httpx`, `uvicorn`               |

---

## 5. Endpoints a exponer (proxy 1:1)

Todos los endpoints replican exactamente la firma de TuRuc:

| Método | Path local                              | Upstream TuRuc                              | Descripción                    |
|--------|-----------------------------------------|----------------------------------------------|-------------------------------|
| GET    | `/api/contribuyente`                    | `/api/contribuyente?ruc=`                    | Buscar por RUC (query param)  |
| GET    | `/api/contribuyente/{ruc}`              | `/api/contribuyente/{ruc}`                   | Buscar por RUC (path param)   |
| GET    | `/api/contribuyente/search`             | `/api/contribuyente/search`                  | Búsqueda por nombre/texto     |
| GET    | `/api/contribuyente/table`              | `/api/contribuyente/table`                   | Búsqueda formato DataTable    |
| GET    | `/api/contribuyente/persona-juridica`   | `/api/contribuyente/persona-juridica`        | Datos persona jurídica        |
| GET    | `/api/contribuyente/entidad-publica`    | `/api/contribuyente/entidad-publica`         | Datos entidad pública         |

Endpoint adicional propio:

| Método | Path      | Descripción                                    |
|--------|-----------|------------------------------------------------|
| GET    | `/health` | Estado del middleware y conectividad con TuRuc |

---

## 6. Estructura del proyecto

```
turuc-middleware/
├── main.py            ← punto de entrada único (python main.py)
├── requirements.txt   ← fastapi httpx uvicorn
└── .env.example       ← TURUC_BASE_URL, PORT, HOST
```

Un solo archivo ejecutable. Sin base de datos, sin Docker obligatorio, sin build steps.

---

## 7. Comportamiento del proxy

```
Cliente → localhost:8000/api/contribuyente?ruc=123456
              ↓
         main.py (FastAPI)
              ↓
         https://turuc.com.py/api/contribuyente?ruc=123456
              ↓
         Respuesta upstream → devuelta tal cual al cliente
```

- Transparencia total: headers, status codes y body se propagan sin modificar.
- En caso de error upstream (timeout, 5xx), se devuelve un error estructurado local.

---

## 8. Configuración

Variables de entorno (con defaults razonables):

```env
TURUC_BASE_URL=https://turuc.com.py
HOST=0.0.0.0
PORT=8000
TIMEOUT=10
```

Sin `.env`, el programa corre con los defaults. Cero configuración requerida para el caso básico.

---

## 9. Documentación Swagger

FastAPI genera automáticamente:

- **Swagger UI**: `http://localhost:8000/docs`
- **OpenAPI JSON**: `http://localhost:8000/openapi.json`
- **ReDoc**: `http://localhost:8000/redoc`

Los schemas respetan exactamente los DTOs de TuRuc (`ContribuyenteDTO`, `PersonaJuridicaDTO`, `EntidadPublicaDTO`).

---

## 10. Instrucciones de uso

**Windows (mínimo absoluto):**
```cmd
pip install fastapi httpx uvicorn
python main.py
```

**Con requirements.txt:**
```cmd
pip install -r requirements.txt
python main.py
```

**Linux / Mac:**
```bash
pip install -r requirements.txt
python main.py
```

---

## 11. Criterios de aceptación

- [ ] `python main.py` arranca sin errores en Windows y Linux con Python 3.9+
- [ ] Todos los 6 endpoints de TuRuc responden correctamente como proxy
- [ ] `/docs` muestra Swagger UI con todos los endpoints documentados
- [ ] `/health` informa si TuRuc está accesible
- [ ] No requiere configuración para el caso básico
- [ ] Dependencias: máximo 3 paquetes pip

---

## 12. Fuera de scope (v1)

- Cache de respuestas
- Rate limiting
- Autenticación propia del middleware
- Docker / containerización
- Deploy en la nube

---

## 13. Fuentes

- API upstream: [https://turuc.com.py/v3/api-docs](https://turuc.com.py/v3/api-docs)
- Swagger UI TuRuc: [https://turuc.com.py/swagger-ui/index.html](https://turuc.com.py/swagger-ui/index.html)
- Docs oficiales: [https://docs.turuc.com.py](https://docs.turuc.com.py)
