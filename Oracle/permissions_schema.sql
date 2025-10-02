CREATE TABLE perm_inventory (
  collected_at    TIMESTAMP(6) DEFAULT SYSTIMESTAMP NOT NULL,
  origin          VARCHAR2(20)  NOT NULL,         -- DIRECT | ROLE | SYS | COL
  grantee         VARCHAR2(128) NOT NULL,         -- usuário final ou role
  grantor         VARCHAR2(128) NOT NULL,
  privilege       VARCHAR2(40)  NOT NULL,         -- SELECT, INSERT, EXECUTE, etc.
  owner           VARCHAR2(128) NOT NULL,         -- dono do objeto
  object_name     VARCHAR2(128) NOT NULL,
  object_type     VARCHAR2(30)  NOT NULL,         -- TABLE, VIEW, PROCEDURE, etc.
  column_name     VARCHAR2(128),                  -- se for privilégio de coluna
  is_grantable    VARCHAR2(3),                    -- YES/NO
  via_role        VARCHAR2(128),                  -- role que concedeu, quando aplicável
  principal_type  VARCHAR2(10)  NOT NULL,         -- USER | ROLE
  CONSTRAINT pk_perm_inventory PRIMARY KEY (collected_at, origin, grantee, privilege, owner, object_name, NVL(column_name,'-'))
);
