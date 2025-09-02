/* ========================================================================
	Our sample Bedel Query
========================================================================  */
select c.*,f.* from
[dbo].[firms] f
inner join [dbo].[IA_ADV_Base_A] ff on RIAFirmCRD = [1E1]
inner join [dbo].[IA_Schedule_D_5K3] c on ff.FilingID = c.[Filing ID]
where f.RIAFirmName like '%Bedel fin%'
and ff.YearMthRnk =1

/* ========================================================================
	firms in Maryland
========================================================================  */
select * from [dbo].[firms] where MainOffice_State = 'MD'
-- 273 firms in Maryland (unfiltered)


/* ========================================================================
	Drop Temp Tables
========================================================================  */
IF OBJECT_ID('tempdb.dbo.#RIAFirmCRD', 'U') IS NOT NULL
  DROP TABLE #RIAFirmCRD; 
  
IF OBJECT_ID('tempdb.dbo.#RIAFirm_FilteredOnAssets', 'U') IS NOT NULL
  DROP TABLE #RIAFirm_FilteredOnAssets; 


/* ========================================================================
	Build some CTES into a #Temp Table
========================================================================  */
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
, cte2 as --interim table to keep only where CS,Fidelity,Pershing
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
 cte3 as --interim table to throw out LPL Financial and Raymond James 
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


/* ========================================================================
	Keep only the firms in the right Assets Range
========================================================================  */
select * 
into #RIAFirm_FilteredOnAssets
from [dbo].[firms] f
where RIAFirmCRD  in (select * from #RIAFirmCRD)
and TotalAssetsInMillions between 200 and 10000


select * from #RIAFirm_FilteredOnAssets



