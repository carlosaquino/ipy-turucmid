"""
TuRuc Middleware
================
Proxy local de los servicios de https://turuc.com.py

Uso:
    pip install -r requirements.txt
    python main.py

Documentación local:
    http://localhost:8000/docs
"""

import os
import httpx
from contextlib import asynccontextmanager
from fastapi import FastAPI, Query, Path, HTTPException
from fastapi.responses import JSONResponse
from typing import Optional

# ---------------------------------------------------------------------------
# Configuración
# ---------------------------------------------------------------------------

TURUC_BASE_URL = os.environ.get("TURUC_BASE_URL", "https://turuc.com.py")
HOST = os.environ.get("HOST", "0.0.0.0")
PORT = int(os.environ.get("PORT", "8000"))
TIMEOUT = float(os.environ.get("TIMEOUT", "10"))

# ---------------------------------------------------------------------------
# Schemas (para documentación Swagger)
# ---------------------------------------------------------------------------

from pydantic import BaseModel


class ContribuyenteDTO(BaseModel):
    doc: Optional[str] = None
    razonSocial: Optional[str] = None
    dv: Optional[str] = None
    ruc: Optional[str] = None
    estado: Optional[str] = None
    esPersonaJuridica: Optional[bool] = None
    esEntidadPublica: Optional[bool] = None


class ContribuyenteResponse(BaseModel):
    result: Optional[ContribuyenteDTO] = None
    message: Optional[str] = None
    success: Optional[bool] = None


class SearchContribuyentesResponse(BaseModel):
    result: Optional[list] = None
    message: Optional[str] = None
    success: Optional[bool] = None
    totalRecords: Optional[int] = None
    page: Optional[int] = None


class DataTableFormatResponse(BaseModel):
    draw: Optional[int] = None
    recordsTotal: Optional[int] = None
    recordsFiltered: Optional[int] = None
    data: Optional[list] = None


class PersonaJuridicaDTO(BaseModel):
    razonSocial: Optional[str] = None
    ruc: Optional[str] = None
    dv: Optional[str] = None
    estado: Optional[str] = None
    categoria: Optional[str] = None


class PersonaJuridicaResponse(BaseModel):
    result: Optional[PersonaJuridicaDTO] = None
    message: Optional[str] = None
    success: Optional[bool] = None


class EntidadPublicaDTO(BaseModel):
    razonSocial: Optional[str] = None
    ruc: Optional[str] = None
    dv: Optional[str] = None
    nivel: Optional[str] = None
    estado: Optional[str] = None
    descripcionNivel: Optional[str] = None
    codigoEntidad: Optional[str] = None
    paginaWeb: Optional[str] = None
    correo: Optional[str] = None
    direccion: Optional[str] = None
    telefono: Optional[str] = None
    sigla: Optional[str] = None
    anho: Optional[str] = None


class EntidadPublicaResponse(BaseModel):
    result: Optional[EntidadPublicaDTO] = None
    message: Optional[str] = None
    success: Optional[bool] = None


class HealthResponse(BaseModel):
    status: str
    turuc_reachable: bool
    turuc_base_url: str
    middleware_version: str


# ---------------------------------------------------------------------------
# App
# ---------------------------------------------------------------------------

@asynccontextmanager
async def lifespan(app: FastAPI):
    yield
    global _client
    if _client and not _client.is_closed:
        await _client.aclose()


app = FastAPI(
    title="TuRuc Middleware",
    lifespan=lifespan,
    description=(
        "Proxy local de los servicios de [turuc.com.py](https://turuc.com.py).\n\n"
        "Todos los endpoints replican 1:1 la API upstream. "
        "Configuración via variables de entorno: `TURUC_BASE_URL`, `HOST`, `PORT`, `TIMEOUT`."
    ),
    version="1.0.0",
    contact={"name": "TuRuc", "url": "https://turuc.com.py"},
    license_info={"name": "MIT"},
)

# ---------------------------------------------------------------------------
# Cliente HTTP compartido (reutiliza conexiones)
# ---------------------------------------------------------------------------

_client: Optional[httpx.AsyncClient] = None


async def get_client() -> httpx.AsyncClient:
    global _client
    if _client is None or _client.is_closed:
        _client = httpx.AsyncClient(
            base_url=TURUC_BASE_URL,
            timeout=TIMEOUT,
            follow_redirects=True,
        )
    return _client



# ---------------------------------------------------------------------------
# Helper: proxy genérico
# ---------------------------------------------------------------------------

async def proxy_get(path: str, params: dict) -> JSONResponse:
    """Reenvía la petición GET al upstream y devuelve la respuesta."""
    # Eliminar parámetros None para no enviar claves vacías
    clean_params = {k: v for k, v in params.items() if v is not None}
    client = await get_client()
    try:
        response = await client.get(path, params=clean_params)
        return JSONResponse(content=response.json(), status_code=response.status_code)
    except httpx.TimeoutException:
        raise HTTPException(status_code=504, detail="Timeout al conectar con turuc.com.py")
    except httpx.ConnectError:
        raise HTTPException(status_code=502, detail="No se puede conectar con turuc.com.py")
    except Exception as exc:
        raise HTTPException(status_code=500, detail=f"Error inesperado: {str(exc)}")


# ---------------------------------------------------------------------------
# Endpoints
# ---------------------------------------------------------------------------

@app.get(
    "/health",
    response_model=HealthResponse,
    tags=["Sistema"],
    summary="Estado del middleware",
)
async def health():
    """Verifica que el middleware está activo y comprueba conectividad con TuRuc."""
    reachable = False
    try:
        client = await get_client()
        r = await client.get("/api/contribuyente", params={"ruc": "test"}, timeout=5)
        reachable = r.status_code < 500
    except Exception:
        reachable = False

    return HealthResponse(
        status="ok",
        turuc_reachable=reachable,
        turuc_base_url=TURUC_BASE_URL,
        middleware_version="1.0.0",
    )


@app.get(
    "/api/contribuyente",
    response_model=ContribuyenteResponse,
    tags=["Contribuyente"],
    summary="Obtener contribuyente por RUC (query param)",
)
async def get_contribuyente_query(
    ruc: str = Query(..., description="RUC o número de documento del contribuyente"),
):
    """Retorna los datos de un contribuyente dado su RUC como parámetro de query."""
    return await proxy_get("/api/contribuyente", {"ruc": ruc})


@app.get(
    "/api/contribuyente/search",
    response_model=SearchContribuyentesResponse,
    tags=["Contribuyente"],
    summary="Buscar contribuyentes por texto",
)
async def search_contribuyentes(
    search: str = Query(..., min_length=3, max_length=50, description="Texto a buscar (mínimo 3 caracteres)"),
    page: Optional[int] = Query(None, description="Número de página"),
):
    """Busca contribuyentes por nombre o razón social."""
    return await proxy_get("/api/contribuyente/search", {"search": search, "page": page})


@app.get(
    "/api/contribuyente/table",
    response_model=DataTableFormatResponse,
    tags=["Contribuyente"],
    summary="Buscar contribuyentes en formato DataTable",
)
async def get_contribuyente_table(
    draw: Optional[int] = Query(None, description="Contador de llamadas DataTable"),
    start: Optional[int] = Query(None, description="Índice de inicio"),
    length: Optional[int] = Query(None, description="Cantidad de registros"),
    search: Optional[str] = Query(None, min_length=3, max_length=50, description="Texto a buscar"),
):
    """Retorna contribuyentes en formato compatible con DataTables (jQuery)."""
    return await proxy_get(
        "/api/contribuyente/table",
        {"draw": draw, "start": start, "length": length, "search": search},
    )


@app.get(
    "/api/contribuyente/persona-juridica",
    response_model=PersonaJuridicaResponse,
    tags=["Contribuyente"],
    summary="Obtener datos de persona jurídica",
)
async def get_persona_juridica(
    ruc: str = Query(..., min_length=3, max_length=50, description="RUC de la persona jurídica"),
):
    """Retorna información detallada de una persona jurídica dado su RUC."""
    return await proxy_get("/api/contribuyente/persona-juridica", {"ruc": ruc})


@app.get(
    "/api/contribuyente/entidad-publica",
    response_model=EntidadPublicaResponse,
    tags=["Contribuyente"],
    summary="Obtener datos de entidad pública",
)
async def get_entidad_publica(
    ruc: str = Query(..., min_length=3, max_length=50, description="RUC de la entidad pública"),
):
    """Retorna información detallada de una entidad pública dado su RUC."""
    return await proxy_get("/api/contribuyente/entidad-publica", {"ruc": ruc})


@app.get(
    "/api/contribuyente/{ruc}",
    response_model=ContribuyenteResponse,
    tags=["Contribuyente"],
    summary="Obtener contribuyente por RUC (path param)",
)
async def get_contribuyente_path(
    ruc: str = Path(..., description="RUC o número de documento del contribuyente"),
):
    """Retorna los datos de un contribuyente dado su RUC como parámetro de ruta."""
    return await proxy_get(f"/api/contribuyente/{ruc}", {})


# ---------------------------------------------------------------------------
# Punto de entrada
# ---------------------------------------------------------------------------

if __name__ == "__main__":
    import uvicorn

    print(f"""
╔══════════════════════════════════════════════╗
║           TuRuc Middleware v1.0.0            ║
╠══════════════════════════════════════════════╣
║  Upstream : {TURUC_BASE_URL:<33}║
║  Local    : http://{HOST}:{PORT:<24}║
║  Docs     : http://localhost:{PORT}/docs{" " * 13}║
╚══════════════════════════════════════════════╝
""")

    uvicorn.run(app, host=HOST, port=PORT, reload=False)
