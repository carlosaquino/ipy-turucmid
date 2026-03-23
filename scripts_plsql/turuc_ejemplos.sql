-- ===============================================================================================================
-- Autor             : Carlos Aquino.
-- Fecha de Creacion : 23/03/2026 00:00:00
-- Proposito         : Ejemplos de uso de pkg_turuc para consultar contribuyentes
--                     a traves del proxy local de TuRuc.
-- ===============================================================================================================

-- ===========================================================================
-- Ejemplo 1: Buscar contribuyente por RUC exacto
-- ===========================================================================
declare
   l_c pkg_turuc.ty_contribuyente;
begin
   l_c := pkg_turuc.fn_buscar_por_ruc(pi_ruc => '80000406');

   dbms_output.put_line('RUC              : '||l_c.ruc);
   dbms_output.put_line('Razon Social     : '||l_c.razon_social);
   dbms_output.put_line('Estado           : '||l_c.estado);
   dbms_output.put_line('Persona Juridica : '||l_c.es_persona_juridica);
   dbms_output.put_line('Entidad Publica  : '||l_c.es_entidad_publica);
end;
/


-- ===========================================================================
-- Ejemplo 2: Buscar contribuyentes por nombre / razon social
-- ===========================================================================
declare
   l_tab pkg_turuc.ty_array_contribuyente;
begin
   l_tab := pkg_turuc.fn_buscar_por_nombre(pi_nombre => 'carne con marca');

   if l_tab.count = 0 then
      dbms_output.put_line('Sin resultados.');
   else
      for i in 1 .. l_tab.count
      loop
         dbms_output.put_line(i||'. '||l_tab(i).ruc||' | '||l_tab(i).razon_social||' | '||l_tab(i).estado);
      end loop;
   end if;
end;
/


-- ===========================================================================
-- Ejemplo 3: Buscar por nombre con paginacion
-- ===========================================================================
declare
   l_tab pkg_turuc.ty_array_contribuyente;
begin
   l_tab := pkg_turuc.fn_buscar_por_nombre(pi_nombre  => 'municipalidad'
                                          ,pi_pagina  => 2);

   for i in 1 .. l_tab.count
   loop
      dbms_output.put_line(l_tab(i).ruc||' - '||l_tab(i).razon_social);
   end loop;
end;
/


-- ===========================================================================
-- Ejemplo 4: Usar proxy en un host distinto (ej: otro servidor de la red)
-- ===========================================================================
declare
   l_c pkg_turuc.ty_contribuyente;
begin
   l_c := pkg_turuc.fn_buscar_por_ruc(pi_ruc      => '80000406'
                                     ,pi_base_url => 'http://192.168.1.50:8000');

   dbms_output.put_line(l_c.razon_social);
end;
/


-- ===========================================================================
-- Ejemplo 5: Insertar resultados en tabla de trabajo
-- ===========================================================================
declare
   l_tab pkg_turuc.ty_array_contribuyente;
begin
   l_tab := pkg_turuc.fn_buscar_por_nombre(pi_nombre => 'itaipu');

   for i in 1 .. l_tab.count
   loop
      insert into tmp_contribuyentes (ruc, razon_social, estado, fecha_consulta)
      values (l_tab(i).ruc, l_tab(i).razon_social, l_tab(i).estado, sysdate);
   end loop;

   commit;
end;
/
