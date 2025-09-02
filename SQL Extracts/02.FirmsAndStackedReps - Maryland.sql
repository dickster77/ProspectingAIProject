select c.*,f.* from
[dbo].[firms] f
inner join [dbo].[IA_ADV_Base_A] ff on RIAFirmCRD = [1E1]
inner join [dbo].[IA_Schedule_D_5K3] c on ff.FilingID = c.[Filing ID]
where f.RIAFirmName like '%Bedel fin%'
and ff.YearMthRnk =1


--select * from [dbo].[firms] where MainOffice_State = 'MD'

IF OBJECT_ID('tempdb.dbo.#RIAFirmCRD', 'U') IS NOT NULL
  DROP TABLE #RIAFirmCRD; 
  
IF OBJECT_ID('tempdb.dbo.#RIAFirm_FilteredOnAssets', 'U') IS NOT NULL
  DROP TABLE #RIAFirm_FilteredOnAssets; 
  
; with cte as  -- lets grab Maryland
(
	select c.*,f.* 
	from [dbo].[firms] f
	inner join [dbo].[IA_ADV_Base_A] ff on RIAFirmCRD = [1E1]
	inner join [dbo].[IA_Schedule_D_5K3] c on ff.FilingID = c.[Filing ID]
	where
	--f.RIAFirmName like '%Bedel fin%'--and 
	MainOffice_State = 'MD'
	and ff.YearMthRnk =1
)
, cte2 as -- keep only where CS,Fidelity,Pershing
(
select Distinct RIAFirmCRD  from cte 
where 
	[5K(3)(a)] like '%CHARLES SCHWAB% & CO., INC.'
	OR
	[5K(3)(a)] like '%FIDELITY BROKERAGE%'
	OR
	[5K(3)(a)] like '%Pershing%'
)
,
 cte3 as -- keep only where 
(
	select Distinct RIAFirmCRD  from cte 
	where 
		([5K(3)(a)] like '%LPL F%'
		OR
		[5K(3)(a)] like '%Raymond Ja%')
)
select RIAFirmCRD 
into #RIAFirmCRD 
from cte2
Except 
select RIAFirmCRD from cte3


select * 
into #RIAFirm_FilteredOnAssets
from [dbo].[firms] f
where RIAFirmCRD  in (select * from #RIAFirmCRD)
and TotalAssetsInMillions between 200 and 10000


select * from #RIAFirm_FilteredOnAssets


select f.*, I.firstNm + ' ' + I.lastNm as Rep from #RIAFirm_FilteredOnAssets F
left join [dbo].[individuals] I on [RIAFirmCRD] = orgpk
order by RIAFirmCRD


--To keep 1 row company an stach the  Reps
/*
select f.*, I.firstNm + ' ' + I.lastNm as Rep from #RIAFirm_FilteredOnAssets F
left join [dbo].[individuals] I on [RIAFirmCRD] = orgpk
order by RIAFirmCRD

df = pd.read_clipboard()
df['rnk'] = df[['RIAFirmCRD','Rep']].groupby('RIAFirmCRD').rank(method='first')
df['rnk']= df['rnk'].fillna(1)
df.set_index('RIAFirmCRD').join(df[['RIAFirmCRD','Rep','rnk']].set_index(['RIAFirmCRD','rnk']).unstack(['rnk']).droplevel(0, axis='columns')).sort_values(by ='RIAFirmName').to_clipboard()

*/

