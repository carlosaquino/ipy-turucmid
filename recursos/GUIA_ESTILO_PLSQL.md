# Guía de Estilo y Directrices de Escritura PL/SQL

## Información del Documento

| Campo | Valor |
|-------|-------|
| **Versión** | 1.2 |
| **Basado en** | Análisis de `pkg_exacto.pck` |
| **Fecha de Creación** | Enero 2026 |
| **Última Actualización** | Enero 2026 |
| **Autor del Análisis** | Claude (Asistente IA) |

---

## Tabla de Contenidos

1. [Convenciones de Nomenclatura](#1-convenciones-de-nomenclatura)
2. [Estructura de Paquetes](#2-estructura-de-paquetes)
3. [Estructura de Procedimientos y Funciones](#3-estructura-de-procedimientos-y-funciones)
4. [Manejo de Errores y Excepciones](#4-manejo-de-errores-y-excepciones)
5. [Documentación y Comentarios](#5-documentación-y-comentarios)
6. [Declaración de Variables y Constantes](#6-declaración-de-variables-y-constantes)
7. [Definición de Tipos Personalizados](#7-definición-de-tipos-personalizados)
8. [Uso de Cursores](#8-uso-de-cursores)
9. [Validaciones con Assert](#9-validaciones-con-assert)
10. [Integración con Servicios REST](#10-integración-con-servicios-rest)
11. [Formato y Estilo de Código](#11-formato-y-estilo-de-código)
    - [11.8 Formato de Sentencias SQL](#118-formato-de-sentencias-sql)
12. [Patrones de Diseño Aplicados](#12-patrones-de-diseño-aplicados)
13. [Triggers](#13-triggers)
14. [Funciones Standalone](#14-funciones-standalone)
15. [Procedimientos Standalone](#15-procedimientos-standalone)
16. [Buenas Prácticas Adicionales](#16-buenas-prácticas-adicionales)

---

## 1. Convenciones de Nomenclatura

### 1.1 Prefijos Obligatorios

El uso de prefijos es **obligatorio** para todas las variables, constantes y parámetros. Esto permite identificar inmediatamente el alcance y propósito de cada elemento.

| Prefijo | Tipo | Descripción | Ejemplo |
|---------|------|-------------|---------|
| `vg_` | Variable Global | Variables a nivel de paquete (body) | `vg_token`, `vg_expiration_time` |
| `l_` | Variable Local | Variables dentro de un procedimiento/función | `l_url`, `l_response`, `l_success` |
| `vlr_` | Variable Rowtype Local | Variables que almacenan un rowtype | `vlr_doc`, `vlr_cliente` |
| `g_` | Constante Global | Constantes a nivel de paquete | `g_url_base`, `g_get`, `g_post` |
| `k_` | Constante Local | Constantes dentro de un procedimiento/función | `k_url_consulta`, `k_lote_no_gen` |
| `pi_` | Parámetro de Entrada (IN) | Parámetros que reciben valores | `pi_empresa`, `pi_clave`, `pi_modo` |
| `po_` | Parámetro de Salida (OUT) | Parámetros que devuelven valores | `po_success`, `po_message`, `po_json` |
| `pio_` | Parámetro Entrada/Salida (IN OUT) | Parámetros bidireccionales | `pio_contador`, `pio_estado` |
| `ty_` | Tipo | Tipos personalizados (RECORD, TABLE) | `ty_contribuyente`, `ty_credencial_empresa` |
| `ta_` | Table Array | Variables de tipo tabla/colección | `ta_doc`, `ta_items` |
| `cur_` | Cursor | Cursores explícitos | `cur_documentos`, `cur_documento_det` |

### 1.2 Nomenclatura de Programas

```sql
-- Paquetes
pkg_<nombre_descriptivo>
-- Ejemplo: pkg_exacto, pkg_facturacion, pkg_reportes

-- Procedimientos (dentro o fuera de paquetes)
pa_<accion_descriptiva>
-- Ejemplo: pa_enviar_documento, pa_generar_json, pa_set_auth

-- Funciones (dentro o fuera de paquetes)
fn_<accion_descriptiva>
-- Ejemplo: fn_calcular_dv, fn_get_token, fn_consultar_contribuyente

-- Triggers
trg_<tabla>_<evento>
-- Ejemplo: trg_facturas_biu, trg_clientes_ad
-- Donde: b=before, a=after, i=insert, u=update, d=delete
```

### 1.3 Nomenclatura de Tablas y Vistas

```sql
-- Tablas regulares
<prefijo_sistema>_<nombre_entidad>
-- Ejemplo: fex_documentos_enviados, fex_empresas

-- Vistas
<prefijo_sistema>_vw_<nombre_descriptivo>
-- Ejemplo: fex_vw_sifen_documentos, fex_vw_cuotas

-- Tablas temporales
<prefijo_sistema>_tmp_<nombre_descriptivo>
-- Ejemplo: fex_tmp_procesamiento
```

---

## 2. Estructura de Paquetes

### 2.1 Estructura de la Especificación (Package Specification)

```sql
create or replace package pkg_nombre_paquete is
  -- ===============================================================================================================
  -- Autor             : Nombre del Autor.
  -- Fecha de Creacion : DD/MM/YYYY HH24:MI:SS
  -- Proposito         : Descripcion clara y concisa del proposito del paquete. 
  -- ===============================================================================================================  
  
  -- ===========================================================================
  -- SECCION 1: Definicion de Tipos RECORD
  -- ===========================================================================
  type ty_nombre_tipo is record 
  (
       campo1    tipo_dato1
      ,campo2    tipo_dato2
      ,campo3    tipo_dato3
  );
  
  type ty_array_nombre is table of ty_nombre_tipo index by pls_integer;
  
  -- ===========================================================================
  -- SECCION 2: Constantes Publicas
  -- ===========================================================================
  g_constante_uno   constant varchar2(20)  := 'VALOR_UNO';
  g_constante_dos   constant varchar2(20)  := 'VALOR_DOS';
  
  -- ===========================================================================
  -- SECCION 3: Declaracion de Funciones Publicas
  -- ===========================================================================
  function fn_nombre_funcion (pi_param1 in tipo1
                             ,pi_param2 in tipo2 default valor_defecto)
  return tipo_retorno;
  -- ===============================================================================================================
  
  -- ===========================================================================
  -- SECCION 4: Declaracion de Procedimientos Publicos
  -- ===========================================================================
  procedure pa_nombre_procedimiento (pi_param1   in  tipo1
                                    ,pi_param2   in  tipo2
                                     --
                                    ,po_success  out boolean 
                                    ,po_message  out varchar2);
  -- ===============================================================================================================
  
end pkg_nombre_paquete;
/
```

### 2.2 Estructura del Cuerpo (Package Body)

```sql
create or replace package body pkg_nombre_paquete is
  /*
  -- ===============================================================================================================
  -- Historia de Cambios
  -- ===============================================================================================================
  -- Autor               - Fecha       - Proposito    
  -- ===============================================================================================================
  -- Nombre Autor        - DDMMYYYY    - Creacion del Paquete.
  -- Nombre Autor        - DDMMYYYY    - Descripcion del cambio realizado.
  -- ===============================================================================================================
  */
  
  -- ===========================================================================
  -- SECCION 1: Variables y Constantes Globales (Privadas)
  -- ===========================================================================
  vg_variable_global1   tipo_dato;
  vg_variable_global2   tipo_dato;
  
  g_constante_privada1 constant tipo_dato := 'valor';
  g_constante_privada2 constant tipo_dato := 'valor';
  
  -- ===========================================================================
  -- SECCION 2: Funciones y Procedimientos Privados
  -- ===========================================================================
  procedure pa_procedimiento_privado (pi_param in tipo)
  is
  begin
     -- Implementacion
     null;
  end;
  -- ===============================================================================================================
  
  -- ===========================================================================
  -- SECCION 3: Implementacion de Funciones Publicas
  -- ===========================================================================
  function fn_nombre_funcion (pi_param1 in tipo1
                             ,pi_param2 in tipo2 default valor_defecto)
  return tipo_retorno 
  is
     l_resultado tipo_retorno;
  begin
     -- Implementacion
     return l_resultado;
  exception 
     when others then 
          raise_application_error(-20100, 'Mensaje de error. Causa: '||utl_call_stack.error_msg(1));
  end;
  -- ===============================================================================================================
  
  -- ===========================================================================
  -- SECCION 4: Implementacion de Procedimientos Publicos
  -- ===========================================================================
  procedure pa_nombre_procedimiento (pi_param1   in  tipo1
                                    ,pi_param2   in  tipo2
                                     --
                                    ,po_success  out boolean 
                                    ,po_message  out varchar2)
  is
     -- Variables locales
     l_variable1 tipo_dato;
  begin
     -- Validaciones
     assert(pi_param1 is not null, 'El parametro 1 no puede ser nulo.');
     
     -- Logica del procedimiento
     
     po_success := true;
     po_message := 'Operacion completada correctamente.';
  exception 
     when others then 
          po_success := false;
          po_message := 'No fue posible completar la operacion. Causa: '||utl_call_stack.error_msg(1);
  end;
  -- ===============================================================================================================

-- ===========================================================================
-- SECCION 5: Bloque de Inicializacion del Paquete
-- ===========================================================================
begin 
  -- Inicializacion de variables globales, cargar configuraciones, etc.
  null;
end pkg_nombre_paquete;
/
```

---

## 3. Estructura de Procedimientos y Funciones

### 3.1 Patrón Estándar para Procedimientos

```sql
procedure pa_nombre_procedimiento (pi_param1       in  tipo1
                                  ,pi_param2       in  tipo2
                                  ,pi_param3       in  tipo3 default valor_defecto
                                   --
                                  ,po_resultado    out tipo_resultado
                                  ,po_success      out boolean 
                                  ,po_message      out varchar2)
is
   -- Constantes locales (si las hay)
   k_constante_local constant varchar2(50) := 'VALOR';
   
   -- Cursores (si los hay)
   cursor cur_datos
   is 
   select columna1, columna2
   from   tabla
   where  condicion = pi_param1
   ;
   
   -- Variables locales
   l_variable1 tipo_dato1;
   l_variable2 tipo_dato2;
begin
   -- 1. Validaciones de entrada
   assert(pi_param1 is not null, 'El parametro 1 no puede ser nulo.');
   assert(pi_param2 is not null, 'El parametro 2 no puede ser nulo.');
   
   -- 2. Logica principal del procedimiento
   -- ...codigo...
   
   -- 3. Asignacion de resultados
   po_resultado := l_variable1;
   po_success   := true;
   po_message   := 'Operacion completada exitosamente.';
exception 
   when others then 
        po_resultado := null;
        po_success   := false;
        po_message   := 'No fue posible completar la operacion. Causa: '||utl_call_stack.error_msg(1);
end;
```

### 3.2 Patrón Estándar para Funciones

```sql
function fn_nombre_funcion (pi_param1 in tipo1
                           ,pi_param2 in tipo2 default valor_defecto)
return tipo_retorno 
is
   -- Constantes locales
   k_constante constant tipo := valor;
   
   -- Variables locales
   l_resultado tipo_retorno;
   l_auxiliar  tipo_auxiliar;
begin
   -- 1. Validaciones de entrada
   assert(pi_param1 is not null, 'El parametro 1 no puede ser nulo.');
   
   -- 2. Logica de la funcion
   -- ...codigo...
   
   -- 3. Retorno del resultado
   return l_resultado;
exception 
   when others then 
        raise_application_error(-20100, 'No fue posible ejecutar la funcion. Causa: '||utl_call_stack.error_msg(1));
end;
```

### 3.3 Separación de Parámetros IN y OUT

Los parámetros de entrada y salida deben separarse visualmente con un comentario `--`:

```sql
procedure pa_ejemplo (pi_entrada1     in  tipo1
                     ,pi_entrada2     in  tipo2
                      --
                     ,po_salida1      out tipo3
                     ,po_success      out boolean 
                     ,po_message      out varchar2)
```

---

## 4. Manejo de Errores y Excepciones

### 4.1 Códigos de Error Estándar

| Código | Uso |
|--------|-----|
| `-20100` | Error general de negocio/operación |
| `-20101` | Error de validación de parámetros o configuración |
| `-20102` | Error de validación de datos internos |

### 4.2 Estructura del Bloque Exception

```sql
exception 
   when others then 
        po_success := false;
        po_message := 'Mensaje descriptivo de la operacion fallida. Causa: '||utl_call_stack.error_msg(1);
```

### 4.3 Uso de utl_call_stack

Siempre utilizar `utl_call_stack.error_msg(1)` para capturar el mensaje de error real:

```sql
-- Correcto
raise_application_error(-20100, 'No fue posible procesar la solicitud. Causa: '||utl_call_stack.error_msg(1));

-- Evitar (menos informativo)
raise_application_error(-20100, 'No fue posible procesar la solicitud. Causa: '||sqlerrm);
```

### 4.4 Retorno Temprano en Caso de Error

Para errores recuperables donde no se debe continuar la ejecución:

```sql
begin
   -- Intento de operacion
   l_resultado := fn_operacion_riesgosa();
exception 
   when others then 
        po_success := false;
        po_message := 'Error en operacion. Causa: '||utl_call_stack.error_msg(1);
        return;  -- Salir del procedimiento
end;
```

### 4.5 Bloques Try-Catch Internos

Para operaciones que pueden fallar pero no deben detener el proceso:

```sql
begin
   l_credenciales := fn_get_credenciales_empresa(pi_empresa);
   l_usuario      := l_credenciales.username;
   l_clave        := l_credenciales.password;       
exception 
   when others then 
        l_usuario := null;
        l_clave   := null;
end;
```

---

## 5. Documentación y Comentarios

### 5.1 Cabecera del Paquete/Programa

```sql
-- ===============================================================================================================
-- Autor             : Nombre Completo del Autor.
-- Fecha de Creacion : DD/MM/YYYY HH24:MI:SS
-- Proposito         : Descripcion clara del proposito del programa.
--                     Puede extenderse a multiples lineas si es necesario.
-- ===============================================================================================================
```

### 5.2 Historial de Cambios

```sql
/*
-- ===============================================================================================================
-- Historia de Cambios
-- ===============================================================================================================
-- Autor               - Fecha       - Proposito    
-- ===============================================================================================================
-- Carlos Aquino       - 06082024    - Creacion del Paquete.
-- Carlos Aquino       - 07082024    - Creacion del procedimiento <<pa_set_token>> que integra el servicio de 
                                       obtencion del token para los demas servicios.
-- Carlos Aquino       - 08082024    - Creacion del procedimiento <<pa_set_headers>> que acorta la construccion 
                                       de las cabeceras en las peticiones.
                                     - Se agrega el procedimiento <<pa_reset_auth_data>> que anula los valores 
                                       de las variables de autenticacion.
-- ===============================================================================================================
*/
```

### 5.3 Separadores de Secciones

Usar líneas de `=` para separar claramente las secciones:

```sql
-- ===============================================================================================================
function fn_nombre_funcion (...)
-- ===============================================================================================================
```

### 5.4 Comentarios de Código

```sql
-- Comentario de una sola linea explicando la siguiente operacion.

/*
CA - 03092024 - Se comenta esta linea porque es probable que mientras no se maneje 
                correctamente los casos de diferencia por zonas horarias distintas, 
                la diferencia en segundos no siempre arroje el valor real.
*/
```

### 5.5 Comentarios para Constantes y Variables

```sql
-- Estados finales de documentos.
g_estado_pendiente   constant varchar2(20) := 'Pendiente';
g_estado_cancelado   constant varchar2(20) := 'Cancelado';

-- Tipos de Documentos Electronicos.
g_tde_f              constant number        := 1; -- Tipo de DE: 1 = Factura Electronica.
g_tde_af             constant number        := 4; -- Tipo de DE: 4 = Autofactura Electronica.
```

---

## 6. Declaración de Variables y Constantes

### 6.1 Constantes Globales

```sql
-- Constantes de configuracion
g_url_base           constant varchar2(255) := 'http://servidor:puerto/api';

-- Constantes de formato
g_fmt_timezone       constant varchar2(50)  := 'YYYY-MM-DD"T"HH24:MI:SS."000+00:00"';
g_fmt_fechacorta     constant varchar2(50)  := 'dd/mm/rrrr';

-- Constantes de HTTP
g_content_type       constant varchar2(20)  := 'Content-Type';
g_application_json   constant varchar2(20)  := 'application/json';
g_get                constant varchar2(3)   := 'GET';
g_post               constant varchar2(4)   := 'POST';

-- Constantes de estado
g_estado_pendiente   constant varchar2(20) := 'Pendiente';
g_estado_aprobado    constant varchar2(20) := 'Aprobado';
```

### 6.2 Constantes Locales

```sql
procedure pa_ejemplo
is
   k_url_consulta constant varchar2(255) := '/api/consultar/%0';
   k_lote_no_gen  constant varchar2(50)  := 'Nro. Lote no generado.';
begin
   -- ...
end;
```

### 6.3 Variables por Alcance

```sql
-- Variables globales (a nivel de package body)
vg_token              varchar2(32767);
vg_token_type         varchar2(50);
vg_expiration_time    number;
vg_token_request_date date;

-- Variables locales (dentro de procedimientos/funciones)
l_url                varchar2(32767);
l_response           clob;
l_parsed_response    apex_json.t_values;
l_token              varchar2(32767);
```

### 6.4 Uso de %TYPE y %ROWTYPE

```sql
-- Referencia a tipo de columna
l_cdc fex_documentos_enviados.cdc%type;

-- Referencia a tipo de fila completa
vlr_doc fex_vw_sifen_documentos%rowtype;

-- En parámetros
procedure pa_registrar_envio (pi_clave   in fex_vw_sifen_documentos.clave_movimiento%type 
                             ,pi_empresa in fex_vw_sifen_documentos.codigo_empresa%type)
```

---

## 7. Definición de Tipos Personalizados

### 7.1 Tipos RECORD

```sql
type ty_contribuyente is record 
(
     ruc_sin_dv    varchar2(20)
    ,dv            number
    ,razon_social  varchar2(255)
    ,estado        varchar2(100)
    ,ind_fact_elec varchar2(1)
);

type ty_respuesta_envio_doc is record 
(
    codigo_estado     varchar2(10)
   ,respuesta_bruta   varchar2(32767)
   ,codigo_respuesta  varchar2(10)
   ,mensaje_respuesta varchar2(255)
   ,id_lote           varchar2(100)
   ,cdc               varchar2(100)
   ,link_qr           varchar2(32767)
);
```

### 7.2 Tipos TABLE (Colecciones)

```sql
-- Tabla indexada por número
type ty_array_credenciales is table of ty_credencial_empresa index by pls_integer;

-- Definición local para cursor
type ty_cur_documentos is table of cur_documentos%rowtype index by pls_integer;
```

### 7.3 Formato de Campos en RECORD

- Comas al inicio de cada línea (excepto la primera)
- Alineación vertical de nombres de campos
- Alineación vertical de tipos de datos

```sql
type ty_ejemplo is record 
(
     campo_corto       varchar2(10)
    ,campo_mas_largo   varchar2(255)
    ,numero            number
    ,fecha             date
);
```

---

## 8. Uso de Cursores

### 8.1 Declaración de Cursores

```sql
-- Cursor con parámetros implícitos (usando variables del scope)
cursor cur_documento
is 
select sd.*
from   fex_vw_sifen_documentos sd 
where  sd.clave_movimiento = pi_clave 
and    sd.codigo_empresa   = pi_empresa
; 

-- Cursor con selección específica de columnas
cursor cur_documentos
is
select de.cdc
,      de.fecha_emision
,      de.id_documento_erp
from   fex_documentos_enviados de 
where  de.id_empresa       = pi_empresa 
and   (de.id_documento_erp = pi_clave_movimiento or pi_clave_movimiento is null)
order by de.fecha_emision
;
```

### 8.2 Procesamiento de Cursores

#### Opción 1: Cursor FOR Loop (para procesamiento simple)

```sql
for dd in cur_documento_det 
loop
    apex_json.open_object;
    apex_json.write('cantidad', dd.cantidad);
    apex_json.write('descripcion', dd.descripcion);
    apex_json.close_object;   
end loop;
```

#### Opción 2: BULK COLLECT (para procesamiento masivo)

```sql
open  cur_documentos;
fetch cur_documentos bulk collect into ta_doc;
close cur_documentos;

if ta_doc.count > 0 then         
   for i in ta_doc.first .. ta_doc.last 
   loop
       -- Procesamiento
   end loop;
end if;
```

#### Opción 3: OPEN/FETCH/CLOSE Manual (para control granular)

```sql
open  cur_documento; 
fetch cur_documento into d;

if cur_documento%found then 
   l_existe_doc := true;
   -- Procesamiento
else 
   l_existe_doc := false;
end if;

close cur_documento;
```

### 8.3 Variables para Cursores

```sql
-- Variable de rowtype
d cur_documento%rowtype;

-- Variable de tipo tabla local
type ty_cur_documentos is table of cur_documentos%rowtype index by pls_integer;
ta_doc ty_cur_documentos;
```

---

## 9. Validaciones con Assert

### 9.1 Implementación del Procedimiento Assert

```sql
procedure assert (pi_condicion in boolean
                 ,pi_mensaje   in varchar2)
is
begin
   if pi_condicion is null then 
      raise_application_error(-20101, 'La condicion no puede ser nula.');
   end if;
   
   if pi_mensaje is null then 
      raise_application_error(-20102, 'El mensaje no puede ser nulo.');
   end if; 
   
   if not pi_condicion then 
      raise_application_error(-20100, pi_mensaje);
   end if;
end;
```

### 9.2 Uso de Assert para Validación de Parámetros

```sql
-- Al inicio de cada procedimiento/función
assert(pi_empresa is not null, 'El codigo de la empresa no puede ser nulo.');
assert(pi_clave   is not null, 'La clave del documento no puede ser nula.');
assert(pi_modo    is not null, 'El modo no puede ser nulo.');
assert(pi_modo    in ('A','S'), 'Los posibles valores para el indicador de modo son: A = ASINCRONO | S = SINCRONO.');
```

### 9.3 Mensajes de Assert Descriptivos

Los mensajes deben ser:
- Específicos sobre qué parámetro falló
- Indicar los valores válidos cuando aplique
- Estar en español (consistente con el proyecto)

```sql
-- Correcto
assert(pi_ind_commit in ('S','N'), 'Los posibles valores para el indicador de confirmacion son: S = SI | N = NO.');

-- Evitar
assert(pi_ind_commit in ('S','N'), 'Valor invalido.');
```

---

## 10. Integración con Servicios REST

### 10.1 Estructura de URLs

```sql
-- URL base como constante global
g_url_base constant varchar2(255) := 'http://servidor:puerto/api';

-- Endpoints como constantes locales con placeholders
k_url_consulta    constant varchar2(255) := '/fe/consultar-ruc/%0';
k_url_envio_sinc  constant varchar2(255) := '/fe/procesar-documento-sinc';

-- Construcción de URL final
l_url := g_url_base || k_url_consulta;
l_url := apex_string.format(l_url, pi_ruc_sin_dv);
```

### 10.2 Configuración de Headers

```sql
procedure pa_set_headers (pi_bearer_token in varchar2 default null
                         ,pi_content_type in varchar2 default null)
is
begin
    apex_web_service.g_request_headers.delete();
    
    if pi_bearer_token is not null then 
      apex_web_service.g_request_headers(1).name  := 'Authorization';        
      apex_web_service.g_request_headers(1).value := apex_string.format('Bearer %s', pi_bearer_token);      
    end if;
    
    if pi_content_type is not null then 
      apex_web_service.g_request_headers(2).name  := pkg_exacto.g_content_type;
      apex_web_service.g_request_headers(2).value := pkg_exacto.g_application_json;        
    end if;
end;
```

### 10.3 Llamadas REST con APEX_WEB_SERVICE

```sql
-- GET Request
l_response := apex_web_service.make_rest_request(p_url         => l_url
                                                 ,p_http_method => g_get);

-- POST Request con body
l_response := apex_web_service.make_rest_request(p_url         => l_url
                                                 ,p_http_method => g_post
                                                 ,p_body        => l_request_body);

-- POST Request con autenticación básica
l_response := apex_web_service.make_rest_request(p_url         => l_url
                                                 ,p_http_method => g_post
                                                 ,p_username    => g_auth_username
                                                 ,p_password    => g_auth_password);
```

### 10.4 Parseo de Respuestas JSON

```sql
-- Declaración de variable para respuesta parseada
l_parsed_response apex_json.t_values;

-- Validación de código de estado y parseo
if apex_web_service.g_status_code = 200 then 
   apex_json.parse(l_parsed_response, l_response);
   
   -- Obtener valores específicos
   l_token    := apex_json.get_varchar2('access_token', p_values => l_parsed_response);
   l_cantidad := apex_json.get_number('total'        , p_values => l_parsed_response);
   
   -- Acceso a valores anidados
   l_razon_social := apex_json.get_varchar2('xContRUC.dRazCons', p_values => l_parsed_response);
   
   -- Acceso a elementos de arrays
   l_cdc := apex_json.get_varchar2('documentosEnviados[%d].cdc', p0 => 1, p_values => l_parsed_response);
end if;
```

### 10.5 Construcción de JSON para Requests

```sql
-- Usando APEX_JSON
apex_json.initialize_clob_output(p_preserve => true);
apex_json.open_object; 
apex_json.write('campo1', valor1);
apex_json.write('campo2', valor2);
apex_json.close_object;
l_json := apex_json.get_clob_output;
apex_json.free_output;

-- Usando plantilla con APEX_STRING.FORMAT
l_body := apex_string.format(
'{
   "cdc": "%0"
  ,"motivoCancelacion" : "%1"
 }'
,pi_cdc 
,pi_motivo
);
```

---

## 11. Formato y Estilo de Código

### 11.1 Indentación

- Usar **3 espacios** para cada nivel de indentación
- **NO usar tabuladores**

```sql
procedure pa_ejemplo
is
   l_variable varchar2(100);
begin
   if condicion then 
      for i in 1..10
      loop
          -- Codigo
      end loop;
   end if;
end;
```

### 11.2 Mayúsculas y Minúsculas

- **Palabras reservadas**: minúsculas (`begin`, `end`, `if`, `then`, `loop`, etc.)
- **Tipos de datos**: minúsculas (`varchar2`, `number`, `date`, `boolean`)
- **Identificadores**: minúsculas con guiones bajos (`l_mi_variable`)
- **Constantes de texto**: MAYÚSCULAS (`'VALOR_CONSTANTE'`)

### 11.3 Posición de Comas

Las comas van al **inicio de la línea** (excepto en la primera), con espacios para mantener alineación:

```sql
-- En definición de tipos
type ty_ejemplo is record 
(
     campo1    tipo1
    ,campo2    tipo2
    ,campo3    tipo3
);

-- En listas de parámetros
procedure pa_ejemplo (pi_param1   in  tipo1
                     ,pi_param2   in  tipo2
                     ,pi_param3   in  tipo3
                      --
                     ,po_success  out boolean)
```

### 11.4 Alineación Vertical

```sql
-- En asignaciones
l_variable1           := valor1;
l_variable_mas_larga  := valor2;
l_var                 := valor3;

-- En declaraciones
l_url               varchar2(32767);
l_response          clob;
l_parsed_response   apex_json.t_values;
l_token             varchar2(32767);

-- En constantes
g_estado_pendiente   constant varchar2(20) := 'Pendiente';
g_estado_cancelado   constant varchar2(20) := 'Cancelado';
g_estado_aprobado    constant varchar2(20) := 'Aprobado';
```

### 11.5 Espacios Alrededor de Operadores

```sql
-- Correcto
if l_valor = 10 then
l_total := l_cantidad * l_precio;
where columna = :parametro

-- Evitar
if l_valor=10 then
l_total:=l_cantidad*l_precio;
```

### 11.6 Estructura de Sentencias Condicionales

```sql
-- IF simple
if condicion then 
   -- codigo
end if;

-- IF con ELSE
if condicion then 
   -- codigo verdadero
else 
   -- codigo falso
end if;

-- IF con ELSIF
if condicion1 then 
   -- codigo 1
elsif condicion2 then 
   -- codigo 2
else 
   -- codigo default
end if;
```

### 11.7 Estructura de CASE

```sql
-- CASE como expresión
case pi_valor
when 1 then 'UNO'
when 2 then 'DOS'
else 'OTRO'
end

-- CASE como statement
case d.tipo_transaccion
when 1 then 
     apex_json.write('tipoTransaccion', g_tip_tra_vta_merc);
when 2 then 
     apex_json.write('tipoTransaccion', g_tip_tra_pres_serv);          
else 
     apex_json.write('tipoTransaccion', g_tip_tra_vta_merc);          
end case;

-- CASE con condiciones (searched CASE)
case 
when dd.afecta_iva != 4 and dd.tasa_impuesto = 0 then 
     apex_json.write('tipoIVA', g_ti_afec_iva_exe);
when dd.afecta_iva != 4 and dd.tasa_impuesto != 0 then 
     apex_json.write('tipoIVA', g_ti_afec_iva_gra);
else 
     apex_json.write('tipoIVA', g_ti_afec_iva_gra);
end case;
```

### 11.8 Formato de Sentencias SQL

#### 11.8.1 Alineación de Palabras Clave SQL

Las palabras clave SQL se alinean agregando espacios después de ellas para mantener las columnas y condiciones en la misma posición vertical:

| Palabra Clave | Formato | Espacios Después |
|---------------|---------|------------------|
| `select` | `select ` | 1 espacio |
| `from` | `from   ` | 3 espacios |
| `where` | `where  ` | 2 espacios |
| `and` | `and    ` | 4 espacios |
| `or` | `or     ` | 5 espacios |
| `set` | `set    ` | 4 espacios |
| `into` | `into   ` | 3 espacios |
| `order by` | `order by ` | 1 espacio |
| `merge` | `merge  ` | 2 espacios |
| `using` | `using  ` | 2 espacios |
| `on` | `on     ` | 5 espacios |
| `when` | `when    ` | 4 espacios |

#### 11.8.2 Sentencia SELECT

```sql
-- SELECT con todas las columnas
select sd.*
from   fex_vw_sifen_documentos sd 
where  sd.clave_movimiento = pi_clave 
and    sd.codigo_empresa   = pi_empresa
; 

-- SELECT con columnas específicas
select de.cdc
,      de.fecha_emision
,      de.id_documento_erp
from   fex_documentos_enviados de 
where  de.id_empresa       = pi_empresa 
and   (de.id_documento_erp = pi_clave_movimiento or pi_clave_movimiento is null)
order by de.fecha_emision
;

-- SELECT con alias (alineación vertical del 'as')
select c.clave_movimiento
,      c.nro_cuota
,      c.monto_cuota
,      to_date(c.vencimiento_cuota,'rrrr-mm-dd') as vencimiento_cuota
,      c.codigo_empresa
from   fex_vw_cuotas c 
where  c.clave_movimiento = pi_clave 
and    c.codigo_empresa   = pi_empresa 
;

-- SELECT con alias extensos (alineación de 'as' a la derecha)
select vlr_doc.clave_movimiento           as id_documento_erp
,      vlr_doc.codigo_empresa             as id_empresa
,      vlr_doc.tipo_documento_electronico as id_tipo_documento
,      vlr_doc.timbrado                   as timbrado
,      null                               as serie
,      vlr_doc.establecimiento            as establecimiento 
,      vlr_doc.punto_expedicion           as punto_expedicion
from   dual
;

-- SELECT INTO
select sd.*
into   vlr_doc
from   fex_vw_sifen_documentos sd 
where  to_number(sd.clave_movimiento) = to_number(pi_clave)
and    sd.codigo_empresa              = pi_empresa
;
```

**Reglas para SELECT:**
- Primera columna en la misma línea que `select`
- Siguientes columnas con `,      ` (coma + 6 espacios) para alinear con la primera columna
- Operadores `=` alineados verticalmente en cláusulas `where`/`and`
- Punto y coma `;` en línea separada
- Si se usan alias con `as`, alinear todos los `as` verticalmente

#### 11.8.3 Sentencia UPDATE

```sql
update fex_documentos_enviados de
set    de.id_documento_mfe = l_id_documento
,      de.cdc              = nvl(l_cdc         , de.cdc)
,      de.estado           = nvl(l_estado      , de.estado)
,      de.observacion      = nvl(l_observacion , de.observacion)
,      de.link_qr          = nvl(l_link_qr     , de.link_qr)
,      de.cdc_ref          = l_cdc_ref
where  de.id_empresa       = pi_empresa 
and    de.id_documento_erp = ta_doc(i).id_documento_erp
;
```

**Reglas para UPDATE:**
- Alias de tabla en la misma línea que `update`
- `set    ` con 4 espacios después para alinear con `update`
- Primera asignación en la misma línea que `set`
- Siguientes asignaciones con `,      ` (coma + 6 espacios)
- Operadores `=` alineados verticalmente
- En funciones como `nvl()`, alinear las comas internas si es posible
- Punto y coma `;` en línea separada

#### 11.8.4 Sentencia MERGE

```sql
merge  into fex_documentos_enviados de 
using  (select vlr_doc.clave_movimiento           as id_documento_erp
        ,      vlr_doc.codigo_empresa             as id_empresa
        ,      vlr_doc.tipo_documento_electronico as id_tipo_documento
        ,      vlr_doc.timbrado                   as timbrado
        ,      null                               as serie
        ,      vlr_doc.establecimiento            as establecimiento 
        ,      vlr_doc.punto_expedicion           as punto_expedicion
        ,      vlr_doc.comprobante                as comprobante
        ,      vlr_doc.nro_comprobante            as nro_comprobante 
        ,      vlr_doc.fecha_hora_emision         as fecha_emision
        ,      pi_resp_envio_doc.cdc              as cdc 
        ,      pi_resp_envio_doc.link_qr          as link_qr
        ,      g_estado_pendiente                as estado 
        --
        ,      case 
               when pi_resp_envio_doc.id_lote = k_lote_no_gen 
               and  pi_resp_envio_doc.mensaje_respuesta is null 
               then 
                    k_lote_no_gen 
               else 
                    pi_resp_envio_doc.mensaje_respuesta
               end                                as observacion
        --
        from   dual) x
on     (de.id_documento_erp  = x.id_documento_erp
and     de.id_empresa        = x.id_empresa 
and     de.id_tipo_documento = x.id_tipo_documento 
and     de.timbrado          = x.timbrado 
and     de.establecimiento   = x.establecimiento 
and     de.punto_expedicion  = x.punto_expedicion 
and     de.comprobante       = x.comprobante)
when    matched then 
        update 
        set   de.cdc               = x.cdc
        ,     de.estado            = nvl(x.estado, g_estado_pendiente)
        ,     de.observacion       = x.observacion
        ,     de.link_qr           = x.link_qr
        where de.id_documento_erp  = x.id_documento_erp
        and   de.id_empresa        = x.id_empresa 
        and   de.id_tipo_documento = x.id_tipo_documento 
        and   de.timbrado          = x.timbrado 
        and   de.establecimiento   = x.establecimiento 
        and   de.punto_expedicion  = x.punto_expedicion 
        and   de.comprobante       = x.comprobante
when    not matched then 
        insert (id_empresa
               ,id_tipo_documento
               ,timbrado
               ,serie
               ,establecimiento
               ,punto_expedicion
               ,comprobante
               ,nro_comprobante
               ,fecha_emision
               ,cdc
               ,estado
               ,observacion
               ,link_qr
               ,id_documento_erp
               ,cdc_ref
               ,id_documento_mfe)
        values (x.id_empresa 
               ,x.id_tipo_documento
               ,x.timbrado
               ,x.serie
               ,x.establecimiento
               ,x.punto_expedicion
               ,x.comprobante
               ,x.nro_comprobante
               ,x.fecha_emision
               ,x.cdc 
               ,x.estado
               ,x.observacion
               ,x.link_qr 
               ,x.id_documento_erp
               ,null
               ,null)
;
```

**Reglas para MERGE:**
- `merge  into` con 2 espacios después de `merge`
- `using  (` con 2 espacios después de `using`
- SELECT dentro de USING: indentado, con comas alineadas `,      `
- Alias `as` alineados verticalmente
- `on     (` con 5 espacios después de `on`
- Condiciones dentro de ON: `and     ` con 5 espacios
- `when    matched then` y `when    not matched then` con 4 espacios después de `when`
- Contenido de `update` y `insert` indentado dentro de `when`
- INSERT: primera columna después de `(`, siguientes con `,` al inicio alineadas
- VALUES: mismo patrón que INSERT
- Punto y coma `;` en línea separada

#### 11.8.5 Sentencia INSERT (Standalone)

```sql
insert into nombre_tabla 
       (columna1
       ,columna2
       ,columna3
       ,columna4)
values (valor1
       ,valor2
       ,valor3
       ,valor4)
;
```

**Reglas para INSERT:**
- `insert into` seguido de nombre de tabla
- Paréntesis de apertura en la siguiente línea o después de tabla
- Primera columna después del paréntesis
- Siguientes columnas con coma al inicio, alineadas con la primera
- `values` en nueva línea
- Valores con mismo patrón que columnas
- Punto y coma `;` en línea separada

#### 11.8.6 Punto y Coma Final

El punto y coma que termina la sentencia SQL **siempre va en una línea separada**:

```sql
-- Correcto
select *
from   tabla
where  condicion = valor
;

-- Evitar
select *
from   tabla
where  condicion = valor;
```

#### 11.8.7 Comentarios de Separación en SQL

Usar `--` para separar secciones lógicas dentro de un SELECT complejo:

```sql
select campo1           as alias1
,      campo2           as alias2
--
,      case 
       when condicion then valor1
       else valor2
       end              as campo_calculado
--
from   dual
;
```

---

## 12. Patrones de Diseño Aplicados

### 12.1 Patrón de Respuesta Estándar

Todos los procedimientos que pueden fallar deben retornar:

```sql
po_success out boolean 
po_message out varchar2
```

### 12.2 Patrón de Autenticación Lazy

El token se obtiene solo cuando es necesario:

```sql
function fn_get_token (pi_empresa in number default 1)
return varchar2
is
    l_success boolean;
    l_message varchar2(32767); 
begin
    if vg_token is null then 
       pkg_exacto.pa_set_auth(pi_empresa, l_success, l_message);
       
       if l_success = false then 
          raise_application_error(-20101, l_message);  
       end if;
    end if; 
    
    return vg_token;
end;
```

### 12.3 Patrón de Credenciales por Entidad

```sql
type ty_credencial_empresa is record
(
     id_empresa number
    ,username   varchar2(50)
    ,password   varchar2(50)
);

type ty_array_credenciales is table of ty_credencial_empresa index by pls_integer;

-- Inicialización en el bloque de inicialización del paquete
begin 
  add_credential(1, 1003, 'usuario1', 'clave1');
  add_credential(2, 1004, 'usuario2', 'clave2');
end pkg_exacto;
```

### 12.4 Patrón MERGE para Upsert

```sql
merge  into fex_documentos_enviados de 
using  (select :id_documento      as id_documento
        ,      :empresa           as id_empresa
        ,      :estado            as estado
        ,      :observacion       as observacion
        from   dual) x
on     (de.id_documento = x.id_documento
and     de.id_empresa   = x.id_empresa)
when    matched then 
        update 
        set   de.estado      = x.estado
        ,     de.observacion = x.observacion
        where de.id_documento = x.id_documento
        and   de.id_empresa   = x.id_empresa
when    not matched then 
        insert (id_documento
               ,id_empresa
               ,estado
               ,observacion)
        values (x.id_documento
               ,x.id_empresa
               ,x.estado
               ,x.observacion)
;
```

### 12.5 Patrón de Construcción de URL Dinámica

```sql
l_url := g_url_base || case pi_modo 
                         when 'A' then 
                              case pi_modo_online
                              when pkg_exacto.g_online_mode then 
                                   k_url_envio_asinc_on  
                              else 
                                   k_url_envio_asinc_off 
                              end
                         when 'S' then k_url_envio_sinc
                         end;
```

---

## 13. Triggers

### 13.1 Nomenclatura de Triggers

```sql
-- Patrón: trg_<tabla>_<timing><evento>
-- Timing: b=before, a=after
-- Evento: i=insert, u=update, d=delete

trg_facturas_biu    -- Before Insert or Update en facturas
trg_clientes_ad     -- After Delete en clientes
trg_pedidos_aiud    -- After Insert, Update or Delete en pedidos
```

### 13.2 Estructura de un Trigger

```sql
create or replace trigger trg_tabla_biu
-- ===============================================================================================================
-- Autor             : Nombre del Autor.
-- Fecha de Creacion : DD/MM/YYYY
-- Proposito         : Descripcion del proposito del trigger.
-- ===============================================================================================================
before insert or update on nombre_tabla
for each row
declare
   l_variable tipo_dato;
begin
   -- Logica del trigger
   
   if inserting then 
      :new.fecha_creacion := sysdate;
      :new.usuario_creacion := nvl(v('APP_USER'), user);
   end if;
   
   if updating then 
      :new.fecha_modificacion := sysdate;
      :new.usuario_modificacion := nvl(v('APP_USER'), user);
   end if;
exception 
   when others then 
        raise_application_error(-20100, 'Error en trigger trg_tabla_biu. Causa: '||utl_call_stack.error_msg(1));
end;
/
```

### 13.3 Buenas Prácticas para Triggers

- Mantener la lógica simple y rápida
- Evitar llamadas a procedimientos complejos
- No realizar commits dentro de triggers
- Documentar el propósito claramente
- Usar `:old` y `:new` para acceder a valores

---

## 14. Funciones Standalone

### 14.1 Estructura de Función Standalone

```sql
create or replace function fn_nombre_funcion (pi_param1 in tipo1
                                             ,pi_param2 in tipo2 default null)
return tipo_retorno
-- ===============================================================================================================
-- Autor             : Nombre del Autor.
-- Fecha de Creacion : DD/MM/YYYY
-- Proposito         : Descripcion clara del proposito de la funcion.
-- Parametros        : pi_param1 - Descripcion del parametro 1.
--                     pi_param2 - Descripcion del parametro 2.
-- Retorna           : Descripcion de lo que retorna la funcion.
-- ===============================================================================================================
is
   l_resultado tipo_retorno;
begin
   -- Validaciones
   if pi_param1 is null then 
      raise_application_error(-20100, 'El parametro 1 no puede ser nulo.');
   end if;
   
   -- Logica de la funcion
   l_resultado := /* calculo */;
   
   return l_resultado;
exception 
   when others then 
        raise_application_error(-20100, 'Error en fn_nombre_funcion. Causa: '||utl_call_stack.error_msg(1));
end fn_nombre_funcion;
/
```

---

## 15. Procedimientos Standalone

### 15.1 Estructura de Procedimiento Standalone

```sql
create or replace procedure pa_nombre_procedimiento (pi_param1   in  tipo1
                                                    ,pi_param2   in  tipo2
                                                     --
                                                    ,po_success  out boolean 
                                                    ,po_message  out varchar2)
-- ===============================================================================================================
-- Autor             : Nombre del Autor.
-- Fecha de Creacion : DD/MM/YYYY
-- Proposito         : Descripcion clara del proposito del procedimiento.
-- Parametros IN     : pi_param1 - Descripcion del parametro 1.
--                     pi_param2 - Descripcion del parametro 2.
-- Parametros OUT    : po_success - Indica si la operacion fue exitosa.
--                     po_message - Mensaje descriptivo del resultado.
-- ===============================================================================================================
is
   l_variable tipo_dato;
begin
   -- Validaciones
   if pi_param1 is null then 
      po_success := false;
      po_message := 'El parametro 1 no puede ser nulo.';
      return;
   end if;
   
   -- Logica del procedimiento
   
   po_success := true;
   po_message := 'Operacion completada exitosamente.';
exception 
   when others then 
        po_success := false;
        po_message := 'Error en pa_nombre_procedimiento. Causa: '||utl_call_stack.error_msg(1);
end pa_nombre_procedimiento;
/
```

---

## 16. Buenas Prácticas Adicionales

### 16.1 Uso de NVL y COALESCE

```sql
-- Para valores por defecto simples
apex_json.write('tipoCambio', nvl(d.cotizacion_moneda, 1));

-- En UPDATE para preservar valores existentes
update tabla
set    columna = nvl(:nuevo_valor, columna)
where  id = :id;
```

### 16.2 Uso de apex_string.format

```sql
-- Para mensajes con placeholders
po_message := apex_string.format('No fue posible procesar el documento con clave: %0. Causa: %1.'
                                ,pi_clave_movimiento 
                                ,utl_call_stack.error_msg(1));

-- Para construcción de URLs
l_url := apex_string.format(l_url_consulta
                            ,pi_empresa 
                            ,ta_doc(i).cdc);
```

### 16.3 Manejo de JSON con Q-Quote

Para strings JSON multilínea:

```sql
l_body := q'[
   {
     "cdc": "%0"
    ,"idEmpresa": %1
   }     
]';

l_body := apex_string.format(l_body, pi_cdc, pi_empresa);
```

### 16.4 Control de Transacciones

```sql
-- Commit condicional basado en parámetro
if pi_ind_commit = 'S' then
   commit;
end if;

-- Commit dentro de loops de procesamiento masivo
if l_contador > 1000 then 
   commit;
   l_contador := 0;
end if;
```

### 16.5 Uso de INSTR para Parseo de Strings

```sql
-- Verificar si existe un carácter
if instr(d.documento_cliente, '-') > 0 then 
   -- Extraer partes
   l_ruc := substr(d.documento_cliente, 1, instr(d.documento_cliente, '-') - 1);
   l_dv  := substr(d.documento_cliente, instr(d.documento_cliente, '-') + 1, 1);
else 
   l_ruc := d.documento_cliente;
end if;
```

### 16.6 Uso de REGEXP_LIKE para Validaciones

```sql
if regexp_like(d.documento_cliente, '444444') then 
   apex_json.write('tipoNaturalezaReceptor', g_no_contrib);
end if;
```

### 16.7 Formateo de Fechas

```sql
-- Constantes de formato
g_fmt_timezone   constant varchar2(50) := 'YYYY-MM-DD"T"HH24:MI:SS."000+00:00"';
g_fmt_fechacorta constant varchar2(50) := 'dd/mm/rrrr';

-- Uso
apex_json.write('fechaEmision', to_char(d.fecha_hora_emision, g_fmt_timezone));
to_date(rr.fecha_documento, g_fmt_fechacorta)
```

### 16.8 Valores por Defecto en Parámetros

```sql
function fn_calcular_dv (p_numero  in varchar2
                        ,p_basemax in number default 11)
return number;

procedure pa_enviar_documento (pi_clave       in  tipo
                              ,pi_empresa     in  tipo
                              ,pi_modo        in  varchar2 default 'A'
                              ,pi_modo_online in  varchar2 default pkg_exacto.g_online_mode
                              ,pi_ind_commit  in  varchar2 default 'N'
                               --
                              ,po_success     out boolean 
                              ,po_message     out varchar2);
```

---

## Resumen de Prefijos Rápido

| Prefijo | Significado |
|---------|-------------|
| `g_` | Constante Global |
| `k_` | Constante Local |
| `vg_` | Variable Global |
| `l_` | Variable Local |
| `vlr_` | Variable Local Rowtype |
| `pi_` | Parámetro IN |
| `po_` | Parámetro OUT |
| `pio_` | Parámetro IN OUT |
| `ty_` | Tipo (RECORD, TABLE) |
| `ta_` | Table Array |
| `cur_` | Cursor |
| `pkg_` | Paquete |
| `pa_` | Procedimiento |
| `fn_` | Función |
| `trg_` | Trigger |

---

## Checklist de Revisión de Código

- [ ] ¿Todos los identificadores usan los prefijos correctos?
- [ ] ¿Existe cabecera con autor, fecha y propósito?
- [ ] ¿Se validan todos los parámetros de entrada con assert?
- [ ] ¿El bloque exception captura `when others`?
- [ ] ¿Se usa `utl_call_stack.error_msg(1)` para los mensajes de error?
- [ ] ¿Los procedimientos retornan `po_success` y `po_message`?
- [ ] ¿Las comas están al inicio de línea?
- [ ] ¿Hay alineación vertical en declaraciones?
- [ ] ¿Se usan constantes en lugar de valores hardcodeados?
- [ ] ¿Los cursores están cerrados correctamente?
- [ ] ¿Se documentaron los cambios en el historial?
- [ ] ¿El código usa minúsculas para palabras reservadas?

---

*Documento generado a partir del análisis del paquete `pkg_exacto.pck`*
