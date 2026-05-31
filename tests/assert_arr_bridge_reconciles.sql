-- Fails (returns rows) if the bridge does not reconcile.
-- ending must equal beginning + all movements exactly.
-- recon_check > 0.01 = a bug exists upstream.

select month_label, recon_check
from {{ ref('rpt_arr_bridge_monthly') }}
where abs(recon_check) > 0.01