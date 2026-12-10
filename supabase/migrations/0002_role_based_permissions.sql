-- AURELIS role-based tenant permissions.
-- Replaces broad member-wide write policies from 0001.
-- Invitation and membership administration remain server-controlled.

create or replace function private.has_org_role(
  target_org uuid,
  allowed_roles public.member_role[]
) returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.memberships m
    where m.organisation_id = target_org
      and m.user_id = (select auth.uid())
      and m.accepted_at is not null
      and m.role = any(allowed_roles)
  );
$$;

revoke all on function private.has_org_role(uuid, public.member_role[]) from public, anon;
grant execute on function private.has_org_role(uuid, public.member_role[]) to authenticated;

-- Entities and ownership structures.
drop policy if exists entities_member_all on public.entities;
create policy entities_read_member on public.entities
  for select to authenticated using (private.is_org_member(organisation_id));
create policy entities_insert_managers on public.entities
  for insert to authenticated
  with check (private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager']::public.member_role[]));
create policy entities_update_managers on public.entities
  for update to authenticated
  using (private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager']::public.member_role[]))
  with check (private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager']::public.member_role[]));
create policy entities_delete_admins on public.entities
  for delete to authenticated
  using (private.has_org_role(organisation_id, array['principal','office_admin']::public.member_role[]));

drop policy if exists ownership_member_all on public.ownership_interests;
create policy ownership_read_member on public.ownership_interests
  for select to authenticated using (private.is_org_member(organisation_id));
create policy ownership_insert_managers on public.ownership_interests
  for insert to authenticated
  with check (private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager']::public.member_role[]));
create policy ownership_update_managers on public.ownership_interests
  for update to authenticated
  using (private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager']::public.member_role[]))
  with check (private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager']::public.member_role[]));
create policy ownership_delete_admins on public.ownership_interests
  for delete to authenticated
  using (private.has_org_role(organisation_id, array['principal','office_admin']::public.member_role[]));

-- Asset and liability records.
drop policy if exists assets_member_all on public.assets;
create policy assets_read_member on public.assets
  for select to authenticated using (private.is_org_member(organisation_id));
create policy assets_insert_managers on public.assets
  for insert to authenticated
  with check (private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager']::public.member_role[]));
create policy assets_update_managers on public.assets
  for update to authenticated
  using (private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager']::public.member_role[]))
  with check (private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager']::public.member_role[]));
create policy assets_delete_admins on public.assets
  for delete to authenticated
  using (private.has_org_role(organisation_id, array['principal','office_admin']::public.member_role[]));

drop policy if exists valuations_member_all on public.asset_valuations;
create policy valuations_read_member on public.asset_valuations
  for select to authenticated using (private.is_org_member(organisation_id));
create policy valuations_insert_finance on public.asset_valuations
  for insert to authenticated
  with check (
    created_by = (select auth.uid())
    and private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager','accountant']::public.member_role[])
  );
create policy valuations_update_finance on public.asset_valuations
  for update to authenticated
  using (private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager','accountant']::public.member_role[]))
  with check (private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager','accountant']::public.member_role[]));
create policy valuations_delete_admins on public.asset_valuations
  for delete to authenticated
  using (private.has_org_role(organisation_id, array['principal','office_admin']::public.member_role[]));

drop policy if exists liabilities_member_all on public.liabilities;
create policy liabilities_read_member on public.liabilities
  for select to authenticated using (private.is_org_member(organisation_id));
create policy liabilities_insert_finance on public.liabilities
  for insert to authenticated
  with check (private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager','accountant']::public.member_role[]));
create policy liabilities_update_finance on public.liabilities
  for update to authenticated
  using (private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager','accountant']::public.member_role[]))
  with check (private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager','accountant']::public.member_role[]));
create policy liabilities_delete_admins on public.liabilities
  for delete to authenticated
  using (private.has_org_role(organisation_id, array['principal','office_admin']::public.member_role[]));

-- Documents: all members may read metadata; uploads and changes are restricted.
drop policy if exists documents_member_all on public.documents;
create policy documents_read_member on public.documents
  for select to authenticated using (private.is_org_member(organisation_id));
create policy documents_insert_authorised on public.documents
  for insert to authenticated
  with check (
    uploaded_by = (select auth.uid())
    and private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager','accountant','legal_advisor','executive']::public.member_role[])
  );
create policy documents_update_managers on public.documents
  for update to authenticated
  using (private.has_org_role(organisation_id, array['principal','office_admin']::public.member_role[]))
  with check (private.has_org_role(organisation_id, array['principal','office_admin']::public.member_role[]));
create policy documents_delete_managers on public.documents
  for delete to authenticated
  using (private.has_org_role(organisation_id, array['principal','office_admin']::public.member_role[]));

-- Obligations and delegated work.
drop policy if exists obligations_member_all on public.obligations;
create policy obligations_read_member on public.obligations
  for select to authenticated using (private.is_org_member(organisation_id));
create policy obligations_insert_authorised on public.obligations
  for insert to authenticated
  with check (
    created_by = (select auth.uid())
    and private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager','accountant','legal_advisor','executive']::public.member_role[])
  );
create policy obligations_update_authorised on public.obligations
  for update to authenticated
  using (private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager','accountant','legal_advisor','executive']::public.member_role[]))
  with check (private.has_org_role(organisation_id, array['principal','office_admin','wealth_manager','accountant','legal_advisor','executive']::public.member_role[]));
create policy obligations_delete_admins on public.obligations
  for delete to authenticated
  using (private.has_org_role(organisation_id, array['principal','office_admin']::public.member_role[]));

-- Governance: decision creation is limited to office leadership.
drop policy if exists decisions_member_all on public.decisions;
create policy decisions_read_member on public.decisions
  for select to authenticated using (private.is_org_member(organisation_id));
create policy decisions_insert_leadership on public.decisions
  for insert to authenticated
  with check (
    requested_by = (select auth.uid())
    and private.has_org_role(organisation_id, array['principal','office_admin','executive']::public.member_role[])
  );
create policy decisions_update_leadership on public.decisions
  for update to authenticated
  using (private.has_org_role(organisation_id, array['principal','office_admin']::public.member_role[]))
  with check (private.has_org_role(organisation_id, array['principal','office_admin']::public.member_role[]));
create policy decisions_delete_leadership on public.decisions
  for delete to authenticated
  using (private.has_org_role(organisation_id, array['principal','office_admin']::public.member_role[]));

-- An approval can be created for an approver and acted on only by that approver.
drop policy if exists approvals_member_all on public.approvals;
create policy approvals_read_member on public.approvals
  for select to authenticated using (private.is_org_member(organisation_id));
create policy approvals_insert_leadership on public.approvals
  for insert to authenticated
  with check (
    private.has_org_role(organisation_id, array['principal','office_admin','executive']::public.member_role[])
    and exists (
      select 1 from public.memberships m
      where m.organisation_id = approvals.organisation_id
        and m.user_id = approvals.approver_id
        and m.accepted_at is not null
    )
  );
create policy approvals_update_own on public.approvals
  for update to authenticated
  using (
    approver_id = (select auth.uid())
    and private.is_org_member(organisation_id)
  )
  with check (
    approver_id = (select auth.uid())
    and private.is_org_member(organisation_id)
  );
create policy approvals_delete_admins on public.approvals
  for delete to authenticated
  using (private.has_org_role(organisation_id, array['principal','office_admin']::public.member_role[]));

-- Audit log remains read-only to clients. Trusted server code owns all writes.
