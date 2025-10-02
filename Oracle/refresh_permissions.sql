TRUNCATE TABLE perm_inventory;

INSERT INTO perm_inventory (origin, grantee, grantor, privilege, owner, object_name, object_type, column_name, is_grantable, via_role, principal_type)
SELECT 'DIRECT', tp.grantee, tp.grantor, tp.privilege, tp.owner, tp.table_name, o.object_type, NULL, tp.grantable, NULL,
       CASE WHEN EXISTS (SELECT 1 FROM dba_roles r WHERE r.role = tp.grantee) THEN 'ROLE' ELSE 'USER' END
FROM dba_tab_privs tp
JOIN dba_objects o ON o.owner = tp.owner AND o.object_name = tp.table_name
WHERE tp.privilege IS NOT NULL;

INSERT INTO perm_inventory (origin, grantee, grantor, privilege, owner, object_name, object_type, column_name, is_grantable, via_role, principal_type)
SELECT 'COL', cp.grantee, cp.grantor, cp.privilege, cp.owner, cp.table_name, 'TABLE', cp.column_name, cp.grantable, NULL,
       CASE WHEN EXISTS (SELECT 1 FROM dba_roles r WHERE r.role = cp.grantee) THEN 'ROLE' ELSE 'USER' END
FROM dba_col_privs cp;

INSERT INTO perm_inventory (origin, grantee, grantor, privilege, owner, object_name, object_type, column_name, is_grantable, via_role, principal_type)
SELECT 'SYS', sp.grantee, sp.grantor, sp.privilege, 'SYS', sp.privilege, 'SYSTEM PRIVILEGE', NULL, sp.admin_option, NULL,
       CASE WHEN EXISTS (SELECT 1 FROM dba_roles r WHERE r.role = sp.grantee) THEN 'ROLE' ELSE 'USER' END
FROM dba_sys_privs sp;

INSERT INTO perm_inventory (origin, grantee, grantor, privilege, owner, object_name, object_type, column_name, is_grantable, via_role, principal_type)
WITH role_tree (role, grantee) AS (
  SELECT drp.granted_role, drp.grantee FROM dba_role_privs drp
  UNION ALL
  SELECT drp.granted_role, drp.grantee FROM dba_role_privs drp
  JOIN role_tree rt ON drp.grantee = rt.role
)
SELECT 'ROLE', u.username, tp.grantor, tp.privilege, tp.owner, tp.table_name, o.object_type, NULL, tp.grantable, rt.role, 'USER'
FROM dba_tab_privs tp
JOIN dba_objects o ON o.owner = tp.owner AND o.object_name = tp.table_name
JOIN role_tree rt ON rt.role = tp.grantee
JOIN dba_users u ON u.username = rt.grantee
WHERE tp.privilege IS NOT NULL;

COMMIT;
