 
# Controle de Permissões em Banco de Dados Oracle
## Objetivo
Este projeto implementa um inventário e relatórios de permissões em bancos Oracle já existentes, **sem** necessidade de remodelar schemas ou recriar objetos.  
A solução coleta privilégios concedidos diretamente, via roles ou como permissões de sistema, armazena em uma tabela padronizada e expõe views de consulta.  
O objetivo é facilitar auditorias, revisões periódicas de acessos e compliance.

---
## Estrutura dos Scripts (Oracle)
Os arquivos abaixo ficam na pasta do projeto (os códigos não são repetidos aqui).
- `permissions_schema.sql`  
  Cria a tabela central de inventário de permissões.
- `refresh_permissions.sql`  
  Popula a tabela de inventário a partir do dicionário de dados do Oracle.
- `vw_permissions_report.sql`  
  Cria uma view consolidando permissões por usuário, role, objeto e tipo de privilégio.
- `vw_effective_access.sql`  
  Cria uma view resumida de acessos efetivos, combinando permissões diretas e herdadas de roles.
---
## Funcionamento
1. **Tabela de Inventário**  
   Estrutura central que recebe permissões coletadas do dicionário (`DBA_*`/`ALL_*`).  
   Inclui: `GRANTEE` (usuário/role), `GRANTOR`, `PRIVILEGE`, `OWNER`, `OBJECT_NAME`, `OBJECT_TYPE`, indicador se veio via role, e a **origem** (`DIRECT`, `ROLE`, `SYS`, `COL`).
2. **Refresh de Permissões**  
   Procedimento que limpa e reinsere todos os privilégios a partir de:
   - Privilégios de objeto (TABLE, VIEW, PROCEDURE, FUNCTION, PACKAGE, SEQUENCE, etc.)
   - Privilégios de coluna (quando aplicável)
   - Privilégios de sistema (ex.: `CREATE SESSION`, `ALTER ANY …`)
   - Privilégios herdados por roles (resolvendo cadeias de roles)
3. **Views de Relatório**  
   - `vw_permissions_report`: detalha **quem** tem **qual** permissão em **qual** objeto, direto ou via role.  
   - `vw_effective_access`: consolida acessos efetivos, sem duplicações.
---
## Como Usar (Oracle)
### Passo a passo rápido
1. Executar `permissions_schema.sql` para criar a tabela de inventário.  
2. Executar `refresh_permissions.sql` para coletar permissões do banco.  
3. Executar `vw_permissions_report.sql` e `vw_effective_access.sql` para criar as views.  
4. Consultar os relatórios para análise de acessos.  
5. Reexecutar periodicamente o script de refresh para manter os dados atualizados.
### Teste prático
```sql
-- Atualizar inventário
@refresh_permissions.sql
-- Consultar permissões detalhadas (exemplo por usuário)
SELECT *
FROM vw_permissions_report
WHERE grantee = 'USUARIO_APP';
-- Consultar acessos efetivos (exemplo por usuário)
SELECT *
FROM vw_effective_access
WHERE grantee = 'USUARIO_APP';
 
 
 
 
