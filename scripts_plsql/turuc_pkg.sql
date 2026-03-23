create or replace package pkg_turuc is
  -- ===============================================================================================================
  -- Autor             : Carlos Aquino.
  -- Fecha de Creacion : 23/03/2026 00:00:00
  -- Proposito         : Consume el proxy local de TuRuc (turuc.com.py) mediante apex_web_service.
  --                     Expone funciones para buscar contribuyentes por RUC exacto y por nombre/razon social.
  --                     Prerequisito: ejecutar turuc_acl.sql como DBA para habilitar el acceso de red.
  -- ===============================================================================================================

  -- ===========================================================================
  -- SECCION 1: Definicion de Tipos RECORD
  -- ===========================================================================
  type ty_contribuyente is record
  (
       doc                  varchar2(30)
      ,ruc                  varchar2(30)
      ,dv                   varchar2(5)
      ,razon_social         varchar2(500)
      ,estado               varchar2(50)
      ,es_persona_juridica  varchar2(5)
      ,es_entidad_publica   varchar2(5)
  );

  type ty_array_contribuyente is table of ty_contribuyente index by pls_integer;

  -- ===========================================================================
  -- SECCION 2: Constantes Publicas
  -- ===========================================================================

  -- URL base por defecto del proxy TuRuc local.
  g_url_base_default   constant varchar2(255) := 'http://localhost:8000';

  -- ===========================================================================
  -- SECCION 3: Declaracion de Funciones Publicas
  -- ===========================================================================

  -- Busca un contribuyente por RUC exacto. Retorna el registro o un record vacio si no se encuentra.
  function fn_buscar_por_ruc (pi_ruc      in varchar2
                             ,pi_base_url in varchar2 default g_url_base_default)
  return ty_contribuyente;
  -- ===============================================================================================================

  -- Busca contribuyentes por nombre o razon social (minimo 3 caracteres). Retorna todos los resultados de la pagina.
  function fn_buscar_por_nombre (pi_nombre   in varchar2
                                ,pi_pagina   in number   default 1
                                ,pi_base_url in varchar2 default g_url_base_default)
  return ty_array_contribuyente;
  -- ===============================================================================================================

end pkg_turuc;
/


create or replace package body pkg_turuc is
  /*
  -- ===============================================================================================================
  -- Historia de Cambios
  -- ===============================================================================================================
  -- Autor               - Fecha       - Proposito
  -- ===============================================================================================================
  -- Carlos Aquino       - 23032026    - Creacion del paquete.
  -- ===============================================================================================================
  */

  -- ===========================================================================
  -- SECCION 1: Constantes Globales Privadas
  -- ===========================================================================

  -- Metodos HTTP.
  g_get                constant varchar2(3)   := 'GET';

  -- Headers HTTP.
  g_accept             constant varchar2(10)  := 'Accept';
  g_application_json   constant varchar2(20)  := 'application/json';

  -- Endpoints del proxy TuRuc.
  g_ep_contribuyente   constant varchar2(50)  := '/api/contribuyente';
  g_ep_search          constant varchar2(50)  := '/api/contribuyente/search';

  -- ===========================================================================
  -- SECCION 2: Procedimientos y Funciones Privados
  -- ===========================================================================

  -- ===============================================================================================================
  procedure assert (pi_condicion in boolean
                   ,pi_mensaje   in varchar2)
  -- ===============================================================================================================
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
  -- ===============================================================================================================

  -- ===============================================================================================================
  procedure pa_set_headers
  -- ===============================================================================================================
  is
  begin
     apex_web_service.g_request_headers.delete();
     apex_web_service.g_request_headers(1).name  := g_accept;
     apex_web_service.g_request_headers(1).value := g_application_json;
  end;
  -- ===============================================================================================================

  -- ===============================================================================================================
  function fn_do_get (pi_url    in varchar2
                     ,pi_params in varchar2 default null)
  return clob
  -- ===============================================================================================================
  is
     l_url      varchar2(4000);
     l_response clob;
  begin
     l_url := pi_url;

     if pi_params is not null then
        l_url := l_url || '?' || pi_params;
     end if;

     pa_set_headers();

     l_response := apex_web_service.make_rest_request(p_url         => l_url
                                                     ,p_http_method => g_get);
     return l_response;
  exception
     when others then
          raise_application_error(-20100, 'No fue posible realizar la peticion GET al proxy. Causa: '||utl_call_stack.error_msg(1));
  end;
  -- ===============================================================================================================

  -- ===============================================================================================================
  function fn_parse_contribuyente (pi_prefix in varchar2)
  return ty_contribuyente
  -- ===============================================================================================================
  is
     l_rec ty_contribuyente;
  begin
     l_rec.doc               := apex_json.get_varchar2(p_path => pi_prefix||'doc');
     l_rec.ruc               := apex_json.get_varchar2(p_path => pi_prefix||'ruc');
     l_rec.dv                := apex_json.get_varchar2(p_path => pi_prefix||'dv');
     l_rec.razon_social      := apex_json.get_varchar2(p_path => pi_prefix||'razonSocial');
     l_rec.estado            := apex_json.get_varchar2(p_path => pi_prefix||'estado');

     l_rec.es_persona_juridica := case
        when apex_json.get_boolean(p_path => pi_prefix||'esPersonaJuridica') then 'true'
        else 'false'
     end;

     l_rec.es_entidad_publica := case
        when apex_json.get_boolean(p_path => pi_prefix||'esEntidadPublica') then 'true'
        else 'false'
     end;

     return l_rec;
  exception
     when others then
          raise_application_error(-20100, 'No fue posible parsear el contribuyente desde el JSON. Causa: '||utl_call_stack.error_msg(1));
  end;
  -- ===============================================================================================================

  -- ===========================================================================
  -- SECCION 3: Implementacion de Funciones Publicas
  -- ===========================================================================

  -- ===============================================================================================================
  -- fn_buscar_por_ruc
  -- Endpoint: GET /api/contribuyente?ruc={pi_ruc}
  -- Respuesta upstream: { "data": { ... }, "message": "OK" }
  -- ===============================================================================================================
  function fn_buscar_por_ruc (pi_ruc      in varchar2
                             ,pi_base_url in varchar2 default g_url_base_default)
  return ty_contribuyente
  is
     k_url      constant varchar2(255) := pi_base_url||g_ep_contribuyente;
     --
     l_params           varchar2(500);
     l_response         clob;
     l_parsed_response  apex_json.t_values;
     l_rec              ty_contribuyente;
  begin
     assert(pi_ruc is not null, 'El RUC del contribuyente no puede ser nulo.');

     l_params   := 'ruc='||apex_util.url_encode(pi_ruc);
     l_response := fn_do_get(k_url, l_params);

     apex_json.parse(l_parsed_response, l_response);

     -- Si no hay datos, retornar registro vacio.
     if apex_json.get_varchar2('data.ruc', p_values => l_parsed_response) is null then
        return l_rec;
     end if;

     l_rec.doc               := apex_json.get_varchar2('data.doc'              , p_values => l_parsed_response);
     l_rec.ruc               := apex_json.get_varchar2('data.ruc'              , p_values => l_parsed_response);
     l_rec.dv                := apex_json.get_varchar2('data.dv'               , p_values => l_parsed_response);
     l_rec.razon_social      := apex_json.get_varchar2('data.razonSocial'      , p_values => l_parsed_response);
     l_rec.estado            := apex_json.get_varchar2('data.estado'           , p_values => l_parsed_response);

     l_rec.es_persona_juridica := case
        when apex_json.get_boolean('data.esPersonaJuridica', p_values => l_parsed_response) then 'true'
        else 'false'
     end;

     l_rec.es_entidad_publica := case
        when apex_json.get_boolean('data.esEntidadPublica', p_values => l_parsed_response) then 'true'
        else 'false'
     end;

     return l_rec;
  exception
     when others then
          raise_application_error(-20100, 'No fue posible consultar el contribuyente por RUC ['||pi_ruc||']. Causa: '||utl_call_stack.error_msg(1));
  end;
  -- ===============================================================================================================

  -- ===============================================================================================================
  -- fn_buscar_por_nombre
  -- Endpoint: GET /api/contribuyente/search?search={pi_nombre}&page={pi_pagina}
  -- Respuesta upstream: { "result": [ {...}, {...} ], "totalRecords": N, "page": N }
  -- ===============================================================================================================
  function fn_buscar_por_nombre (pi_nombre   in varchar2
                                ,pi_pagina   in number   default 1
                                ,pi_base_url in varchar2 default g_url_base_default)
  return ty_array_contribuyente
  is
     k_url      constant varchar2(255) := pi_base_url||g_ep_search;
     k_min_long constant number        := 3;
     --
     l_params           varchar2(500);
     l_response         clob;
     l_parsed_response  apex_json.t_values;
     l_cantidad         number;
     l_tab              ty_array_contribuyente;
  begin
     assert(pi_nombre is not null                    , 'El texto de busqueda no puede ser nulo.');
     assert(length(trim(pi_nombre)) >= k_min_long    , 'El texto de busqueda debe tener al menos 3 caracteres.');

     l_params   := 'search='||apex_util.url_encode(trim(pi_nombre))
                ||'&page='  ||to_char(pi_pagina);

     l_response := fn_do_get(k_url, l_params);

     apex_json.parse(l_parsed_response, l_response);

     l_cantidad := apex_json.get_count('result', p_values => l_parsed_response);

     for i in 1 .. nvl(l_cantidad, 0)
     loop
        l_tab(i).doc               := apex_json.get_varchar2('result[%d].doc'              , p0 => i, p_values => l_parsed_response);
        l_tab(i).ruc               := apex_json.get_varchar2('result[%d].ruc'              , p0 => i, p_values => l_parsed_response);
        l_tab(i).dv                := apex_json.get_varchar2('result[%d].dv'               , p0 => i, p_values => l_parsed_response);
        l_tab(i).razon_social      := apex_json.get_varchar2('result[%d].razonSocial'      , p0 => i, p_values => l_parsed_response);
        l_tab(i).estado            := apex_json.get_varchar2('result[%d].estado'           , p0 => i, p_values => l_parsed_response);

        l_tab(i).es_persona_juridica := case
           when apex_json.get_boolean('result[%d].esPersonaJuridica', p0 => i, p_values => l_parsed_response) then 'true'
           else 'false'
        end;

        l_tab(i).es_entidad_publica := case
           when apex_json.get_boolean('result[%d].esEntidadPublica', p0 => i, p_values => l_parsed_response) then 'true'
           else 'false'
        end;
     end loop;

     return l_tab;
  exception
     when others then
          raise_application_error(-20100, 'No fue posible buscar contribuyentes por nombre ['||pi_nombre||']. Causa: '||utl_call_stack.error_msg(1));
  end;
  -- ===============================================================================================================

-- ===========================================================================
-- SECCION 4: Bloque de Inicializacion del Paquete
-- ===========================================================================
begin
   null;
end pkg_turuc;
/
