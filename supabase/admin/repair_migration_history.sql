-- =======================================================
-- 修复迁移台账：把 0002–0017 全部登记为 applied
-- =======================================================
-- 背景：历史 SQL 都是手工在 Dashboard 跑的（没走 supabase CLI），
-- 导致 supabase_migrations.schema_migrations 里只有 0001 一条。
-- 现在往迁移记录表补齐 0002–0017，让后续 supabase db push / reset
-- 能正确判断已应用状态，不会重跑老迁移（尤其 0012/0013 里有角色重建，
-- 重跑会覆盖手工调过的成员权限）。
--
-- 执行方式：Dashboard → SQL Editor → 粘贴运行
-- 执行后验证：
--   select version, name from supabase_migrations.schema_migrations
--   order by version;  -- 应该看到 0001–0017 全部 17 条
--
-- statements 字段存的是迁移 SQL 文本数组，repair 不需要真实内容，
-- 因为 CLI 只根据 version 是否已存在来决定是否重跑。

begin;

insert into supabase_migrations.schema_migrations (version, name, statements) values
  ('0002', 'orgs_members_customers',       array[]::text[]),
  ('0003', 'seed_customers',               array[]::text[]),
  ('0004', 'rls_org_isolation',            array[]::text[]),
  ('0005', 'org_invites',                  array[]::text[]),
  ('0006', 'org_member_management',        array[]::text[]),
  ('0007', 'customer_avatars',             array[]::text[]),
  ('0008', 'user_avatars',                 array[]::text[]),
  ('0009', 'orders',                       array[]::text[]),
  ('0010', 'seed_orders',                  array[]::text[]),
  ('0011', 'seed_test_org',                array[]::text[]),
  ('0012', 'rbac_roles',                   array[]::text[]),
  ('0013', 'fixed_roles_member_permissions', array[]::text[]),
  ('0014', 'permission_overrides',         array[]::text[]),
  ('0015', 'view_to_browse',               array[]::text[]),
  ('0016', 'ecommerce_permission',         array[]::text[]),
  ('0017', 'customer_segment_permissions', array[]::text[])
on conflict (version) do nothing;

commit;
