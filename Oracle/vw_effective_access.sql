CREATE OR REPLACE VIEW vw_effective_access AS
SELECT DISTINCT
  grantee,
  principal_type,
  privilege,
  owner || '.' || object_name AS object_fullname,
  object_type
FROM perm_inventory
WHERE (origin IN ('DIRECT','COL') AND NVL(via_role,'-')='-')
   OR origin = 'ROLE';
