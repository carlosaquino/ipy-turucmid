-- ===============================================================================================================
-- Autor             : Carlos Aquino.
-- Fecha de Creacion : 23/03/2026 00:00:00
-- Proposito         : Configura la ACL (Access Control List) de Oracle Network para permitir que el schema
--                     de la aplicacion realice llamadas HTTP al proxy local de TuRuc mediante apex_web_service.
--                     Debe ejecutarse como DBA (SYS o SYSTEM) una unica vez por ambiente.
-- ===============================================================================================================
-- Ajustar los siguientes valores segun el ambiente:
--   p_host       : host donde corre el proxy ('localhost' si esta en el mismo servidor que la BD)
--   lower_port   : puerto del proxy (por defecto 8000)
--   upper_port   : igual que lower_port
--   principal    : schema Oracle que ejecuta pkg_turuc (ej: 'APEX_PUBLIC_USER', 'MI_SCHEMA')
-- ===============================================================================================================

begin
   -- Crear la ACL.
   dbms_network_acl_admin.create_acl(acl         => 'turuc_proxy.xml'
                                    ,description => 'Acceso al proxy local de TuRuc'
                                    ,principal   => 'APEX_PUBLIC_USER'
                                    ,is_grant    => true
                                    ,privilege   => 'connect');

   -- Asignar host y rango de puertos permitidos.
   dbms_network_acl_admin.assign_acl(acl        => 'turuc_proxy.xml'
                                    ,host       => 'localhost'
                                    ,lower_port => 8000
                                    ,upper_port => 8000);

   commit;
end;
/

-- Verificar que la ACL quedo registrada correctamente:
-- select host, lower_port, upper_port, acl
--   from dba_network_acls
--  where acl like '%turuc%';
