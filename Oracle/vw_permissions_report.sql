CREATE OR REPLACE VIEW vw_permissions_report AS
SELECT
  collected_at,
  grantee,
  principal_type,
  privilege,
  owner || '.' || object_name AS object_fullname,
  object_type,
  column_name,
  origin,
  NVL(via_role,'-') AS via_role,
  is_grantable
FROM perm_inventory
ORDER BY collected_at DESC, grantee, object_fullname, privilege;
